# Attach the build and submit version 1.1.0 for review.
#
# Also usable as a PREFLIGHT: run it before everything is ready and the
# reviewSubmissionItem POST answers 409 with one error per outstanding blocker,
# naming each by code. That is the cheapest complete list of what is left —
# far better than submitting through the console and reading them one at a time.
#
#   GEM_HOME=/opt/homebrew/Cellar/fastlane/2.237.0/libexec \
#   GEM_PATH=$GEM_HOME /opt/homebrew/opt/ruby/bin/ruby tools/publish/asc_submit.rb
#
# Set DRY_RUN=1 to stop after the preflight without flipping `submitted: true`.
require_relative "asc"

APP_ID = "6757801661"
VERSION = "1.1.0"
BUILD_VERSION = "7"
DRY_RUN = !ENV["DRY_RUN"].to_s.empty?

def h1(text) = puts("\n== #{text} ==")

h1 "version #{VERSION}"
code, body = ASC.get("/v1/apps/#{APP_ID}/appStoreVersions?filter[versionString]=#{VERSION}&limit=10")
ASC.expect!(code, body, 200, context: "finding version #{VERSION}")
version = (body["data"] || []).first
abort "no version #{VERSION}" unless version
VERSION_ID = version["id"]
puts "  #{VERSION_ID} state=#{version.dig('attributes', 'appStoreState') || version.dig('attributes', 'appVersionState')}"

h1 "build #{BUILD_VERSION}"
# `/v1/apps/<id>/builds` can lag or answer empty; the top-level filter is the
# reliable read.
code, body = ASC.get("/v1/builds?filter[app]=#{APP_ID}&limit=50")
ASC.expect!(code, body, 200, context: "listing builds")
build = (body["data"] || []).find { |b| b.dig("attributes", "version") == BUILD_VERSION }

if build.nil?
  puts "  NOT ON APP STORE CONNECT YET."
  puts "  altool reported UPLOAD SUCCEEDED, so this is processing lag or a"
  puts "  rejected binary. Builds present: #{(body['data'] || []).map { |b| b.dig('attributes', 'version') }.inspect}"
elsif build.dig("attributes", "processingState") != "VALID"
  puts "  #{build['id']} state=#{build.dig('attributes', 'processingState')} — not attachable yet"
else
  code, current = ASC.get("/v1/appStoreVersions/#{VERSION_ID}/build")
  if current && current.dig("data", "id") == build["id"]
    puts "  already attached (#{build['id']})"
  else
    code, res = ASC.patch("/v1/appStoreVersions/#{VERSION_ID}/relationships/build", {
      data: { type: "builds", id: build["id"] }
    })
    ASC.expect!(code, res, 204, context: "attaching build #{BUILD_VERSION}")
    puts "  attached #{build['id']}"
  end
end

h1 "review submission"
# deliver may already have opened one. Reuse it rather than creating a second —
# ASC allows only one open submission per app.
code, body = ASC.get("/v1/reviewSubmissions?filter[app]=#{APP_ID}&filter[state]=READY_FOR_REVIEW,WAITING_FOR_REVIEW,IN_REVIEW,UNRESOLVED_ISSUES&limit=10")
submission = code == 200 ? (body["data"] || []).first : nil

if submission
  puts "  reusing #{submission['id']} state=#{submission.dig('attributes', 'state')}"
else
  code, res = ASC.post("/v1/reviewSubmissions", {
    data: {
      type: "reviewSubmissions",
      attributes: { platform: "IOS" },
      relationships: { app: { data: { type: "apps", id: APP_ID } } }
    }
  })
  ASC.expect!(code, res, 201, context: "creating a review submission")
  submission = res["data"]
  puts "  created #{submission['id']}"
end
SUBMISSION_ID = submission["id"]

h1 "submission items (this is the preflight)"
code, body = ASC.get("/v1/reviewSubmissions/#{SUBMISSION_ID}/items?limit=20")
items = code == 200 ? (body["data"] || []) : []
puts "  existing items: #{items.size}"

# A version that is already in a submission reads READY_FOR_REVIEW;
# PREPARE_FOR_SUBMISSION means it is not in one yet. Use that rather than trying
# to read the item's `appStoreVersion` relationship — `?include=appStoreVersion`
# answers 400 on this endpoint, and adding a version twice fails with
# ENTITY_ERROR.RELATIONSHIP.INVALID.NOT_ALLOWED rather than anything naming
# DUPLICATE, which is indistinguishable from a real blocker at the error level.
version_state = version.dig("attributes", "appStoreState") ||
                version.dig("attributes", "appVersionState")
already_added = items.any? && version_state == "READY_FOR_REVIEW"

if already_added
  puts "  version is already in this submission (state #{version_state}) — not re-adding"
  code, res = [200, nil]
else
  code, res = ASC.post("/v1/reviewSubmissionItems", {
  data: {
    type: "reviewSubmissionItems",
    relationships: {
      reviewSubmission: { data: { type: "reviewSubmissions", id: SUBMISSION_ID } },
      appStoreVersion: { data: { type: "appStoreVersions", id: VERSION_ID } }
      }
    }
  })
end

if [200, 201].include?(code)
  puts "  version added to the submission"
elsif code == 409 && res.is_a?(Hash) && res["errors"]
  codes = res["errors"].map { |e| e["code"] }
  if codes.all? { |c| c.to_s.include?("DUPLICATE") }
    puts "  version already in the submission"
  else
    puts "  BLOCKED — App Store Connect lists #{res['errors'].size} outstanding item(s):"
    res["errors"].each { |e| puts "    * #{e['code']}\n      #{e['detail']}" }
    puts "\n  Nothing was submitted. Clear these, then re-run."
    exit 1
  end
else
  ASC.expect!(code, res, 200, 201, context: "adding the version to the submission")
end

if DRY_RUN
  puts "\nDRY_RUN set — stopping before submit."
  exit 0
end

h1 "submit"
code, res = ASC.patch("/v1/reviewSubmissions/#{SUBMISSION_ID}", {
  data: { type: "reviewSubmissions", id: SUBMISSION_ID, attributes: { submitted: true } }
})
ASC.expect!(code, res, 200, context: "submitting for review")
puts "  submitted=#{res.dig('data', 'attributes', 'submitted')} state=#{res.dig('data', 'attributes', 'state')}"

code, body = ASC.get("/v1/apps/#{APP_ID}/appStoreVersions?filter[versionString]=#{VERSION}&limit=1")
v = (body["data"] || []).first
puts "  version state now: #{v.dig('attributes', 'appStoreState') || v.dig('attributes', 'appVersionState')}"
