# Create (or reuse) the App Store provisioning profile for this bundle ID and
# install it where xcodebuild's manual signing will find it.
#
# Why this exists: `flutter build ipa` with automatic signing fails at the
# export step with "No Accounts / No profiles for '<bundle>' were found" unless
# an Apple ID is signed in to Xcode, and xcodebuild cloud signing
# (-allowProvisioningUpdates with the ASC key) is refused — the key's App
# Manager role cannot mint certificates or profiles. Creating the profile
# through POST /v1/profiles *is* permitted with the same key.
require_relative "asc"
require "base64"
require "fileutils"

BUNDLE_ID = "com.froggyeye.byebyejob"
PROFILE_NAME = "ByeByeJob App Store"

code, body = ASC.get("/v1/bundleIds?filter[identifier]=#{BUNDLE_ID}&limit=200")
ASC.expect!(code, body, 200, context: "listing bundle IDs")
bundle = body["data"].find { |b| b.dig("attributes", "identifier") == BUNDLE_ID }
abort "Bundle ID #{BUNDLE_ID} is not registered — register it first" unless bundle
puts "bundleId: #{bundle['id']} (#{bundle.dig('attributes', 'name')})"

code, body = ASC.get("/v1/certificates?filter[certificateType]=DISTRIBUTION&limit=200")
ASC.expect!(code, body, 200, context: "listing certificates")
cert = body["data"].min_by { |c| c.dig("attributes", "expirationDate") || "" }
if body["data"].empty?
  abort "No DISTRIBUTION certificate on the account — cannot build an App Store IPA"
end
# Prefer the one that lives longest, so the profile is not the thing that expires.
cert = body["data"].max_by { |c| c.dig("attributes", "expirationDate") || "" }
puts "certificate: #{cert.dig('attributes', 'name')} exp #{cert.dig('attributes', 'expirationDate')}"

code, body = ASC.get("/v1/profiles?filter[name]=#{URI.encode_www_form_component(PROFILE_NAME)}&limit=200")
ASC.expect!(code, body, 200, context: "listing profiles")
profile = body["data"].find { |p| p.dig("attributes", "name") == PROFILE_NAME }

if profile && profile.dig("attributes", "profileState") == "ACTIVE"
  puts "profile: reusing existing #{profile['id']}"
else
  if profile
    puts "profile: existing one is #{profile.dig('attributes', 'profileState')}, replacing"
    ASC.delete("/v1/profiles/#{profile['id']}")
  end
  code, body = ASC.post("/v1/profiles", {
    data: {
      type: "profiles",
      attributes: { name: PROFILE_NAME, profileType: "IOS_APP_STORE" },
      relationships: {
        bundleId: { data: { type: "bundleIds", id: bundle["id"] } },
        certificates: { data: [{ type: "certificates", id: cert["id"] }] }
      }
    }
  })
  ASC.expect!(code, body, 201, context: "creating profile #{PROFILE_NAME}")
  profile = body["data"]
  puts "profile: created #{profile['id']}"
end

# Fetch the content fresh either way — the list response omits profileContent.
code, body = ASC.get("/v1/profiles/#{profile['id']}")
ASC.expect!(code, body, 200, context: "reading profile content")
attrs = body["data"]["attributes"]
content = Base64.decode64(attrs.fetch("profileContent"))

dir = File.expand_path("~/Library/MobileDevice/Provisioning Profiles")
FileUtils.mkdir_p(dir)
dest = File.join(dir, "#{attrs['uuid']}.mobileprovision")
File.binwrite(dest, content)

puts "installed: #{dest} (#{content.bytesize} bytes)"
puts "uuid:      #{attrs['uuid']}"
puts "expires:   #{attrs['expirationDate']}"
puts "state:     #{attrs['profileState']}"
