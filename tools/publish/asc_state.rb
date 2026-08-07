# Read back the live App Store Connect state for the editable version.
#
# This is the verification step after `fastlane ios metadata_only`. deliver's
# "Successfully uploaded all screenshots" line is not evidence: its read-back
# races ASC, and a false "missing" answer makes it re-upload, which APPENDS
# rather than replaces. The symptom is a version carrying 12 screenshots in a
# 6-slot set, under a green run. Count server-side, every time.
require_relative "asc"

APP = "6757801661"
VERSION = ENV.fetch("ASC_VERSION", "1.1.0")

code, b = ASC.get("/v1/apps/#{APP}/appStoreVersions?filter[versionString]=#{VERSION}&limit=10")
ASC.expect!(code, b, 200, context: "finding version #{VERSION}")
version = (b["data"] || []).first
abort "no version #{VERSION} on app #{APP}" unless version
attrs = version["attributes"]
puts "version #{attrs['versionString']}  platform=#{attrs['platform']}  state=#{attrs['appStoreState'] || attrs['appVersionState']}  id=#{version['id']}"

code, b = ASC.get("/v1/appStoreVersions/#{version['id']}/build")
build = b && b["data"]
puts "build attached: #{build ? build['id'] : '(none)'}"

puts
puts "== localizations =="
code, b = ASC.get("/v1/appStoreVersions/#{version['id']}/appStoreVersionLocalizations?limit=50")
ASC.expect!(code, b, 200, context: "listing localizations")
b["data"].each do |loc|
  la = loc["attributes"]
  puts "  #{la['locale']}"
  puts "    description:     #{(la['description'] || '').length} chars"
  puts "    keywords:        #{(la['keywords'] || '').length} chars"
  puts "    promotional:     #{(la['promotionalText'] || '').length} chars"
  puts "    whatsNew:        #{(la['whatsNew'] || '').length} chars"
  puts "    marketingUrl:    #{la['marketingUrl']}"
  puts "    supportUrl:      #{la['supportUrl']}"

  code, s = ASC.get("/v1/appStoreVersionLocalizations/#{loc['id']}/appScreenshotSets?limit=50")
  ASC.expect!(code, s, 200, context: "listing screenshot sets for #{la['locale']}")
  (s["data"] || []).each do |set|
    dt = set.dig("attributes", "screenshotDisplayType")
    code, shots = ASC.get("/v1/appScreenshotSets/#{set['id']}/appScreenshots?limit=50")
    ASC.expect!(code, shots, 200, context: "listing screenshots")
    names = (shots["data"] || []).map { |x| x.dig("attributes", "fileName") }
    states = (shots["data"] || []).map { |x| x.dig("attributes", "assetDeliveryState", "state") }.tally
    puts "    #{dt}: #{names.size} shots  #{states.inspect}"
    puts "      #{names.sort.join(', ')}"
  end
end

puts
puts "== app info / name+subtitle =="
code, b = ASC.get("/v1/apps/#{APP}/appInfos")
ASC.expect!(code, b, 200, context: "appInfos")
info = b["data"].first
puts "  appInfo #{info['id']} state=#{info.dig('attributes', 'appStoreState')}"
code, b = ASC.get("/v1/appInfos/#{info['id']}/appInfoLocalizations?limit=50")
ASC.expect!(code, b, 200, context: "appInfoLocalizations")
b["data"].each do |l|
  a = l["attributes"]
  puts "  #{a['locale']}: name=#{a['name'].inspect} subtitle=#{a['subtitle'].inspect}"
  puts "    privacyPolicyUrl=#{a['privacyPolicyUrl'].inspect}"
end

puts
puts "== price schedule =="
code, b = ASC.get("/v1/apps/#{APP}/appPriceSchedule?include=baseTerritory,manualPrices")
if code == 200
  base = (b["included"] || []).find { |i| i["type"] == "territories" }
  puts "  baseTerritory: #{base && base['id']}"
  (b["included"] || []).select { |i| i["type"] == "appPrices" }.each do |p|
    puts "  price: #{p.dig('attributes', 'startDate') || 'now'} manual=#{p.dig('attributes', 'manual')}"
  end
else
  puts "  HTTP #{code}"
end

puts
puts "== territory availability =="
code, b = ASC.get("/v1/apps/#{APP}/appAvailabilityV2?include=territoryAvailabilities&limit[territoryAvailabilities]=200")
if code == 200
  avail = (b["included"] || []).select { |i| i["type"] == "territoryAvailabilities" }
  on = avail.select { |t| t.dig("attributes", "available") }
  puts "  available in #{on.size} of #{avail.size} territories"
  puts "  #{on.map { |t| t['id'] }.sort.join(', ')}" if on.size <= 12
else
  puts "  HTTP #{code}: #{b.inspect[0, 200]}"
end

puts
puts "== in-app purchases =="
code, b = ASC.get("/v1/apps/#{APP}/inAppPurchasesV2?limit=20")
ASC.expect!(code, b, 200, context: "IAPs")
(b["data"] || []).each do |p|
  a = p["attributes"]
  puts "  #{a['productId']}  #{a['inAppPurchaseType']}  state=#{a['state']}  id=#{p['id']}"
end
puts "  (none)" if (b["data"] || []).empty?
