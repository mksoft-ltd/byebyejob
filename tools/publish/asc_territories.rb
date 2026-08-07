# Prune App Store territory availability to GBR + USA.
#
# Founder decision, taken 2026-08-07 (PIPELINE.md stage 7, docs/ASO.md §8):
# ByeByeJob models UK and US employment law only, the en-GB localisation is the
# fallback for several other English storefronts, and the en-GB name ends in
# "UK" — so an Australian or Irish user currently sees a listing titled for a
# country whose rules the app does not implement. Availability is reversible
# both ways, unlike the paid->free flip.
#
# The API shape took two wrong turns worth recording:
#
#   * `PATCH /v2/territoryAvailabilities/<id>` does not exist (404, "The path
#     provided does not match a defined resource type") even though those
#     resources are readable and have their own ids. There is no per-territory
#     write.
#   * `POST /v2/appAvailabilities` with only the wanted territories is rejected
#     twice over: "an appAvailabilities ... already exists", and one error per
#     currently-available territory saying its included resource is missing.
#
# The second message is the instruction: this endpoint is a whole-set REPLACE,
# not a delta. Every territory the app is currently listed in has to appear in
# the payload, explicitly turned off. That also explains the "already exists"
# line — it is describing what is being replaced, not refusing the write.
require_relative "asc"

APP_ID = "6757801661"
KEEP = %w[GBR USA].freeze

code, avail = ASC.get("/v1/apps/#{APP_ID}/appAvailabilityV2")
ASC.expect!(code, avail, 200, context: "reading app availability")
availability_id = avail.dig("data", "id")

# Page through every territory the availability resource knows about.
territories = []
# `include=territory` is not optional: JSON:API omits a relationship's `data`
# member unless the related resource is included, so without it every territory
# code reads back as nil and the KEEP check "fails" claiming Apple does not
# offer GBR or USA.
url = "/v2/appAvailabilities/#{availability_id}/territoryAvailabilities?limit=200&include=territory"
while url
  code, page = ASC.get(url)
  ASC.expect!(code, page, 200, context: "listing territory availabilities")
  (page["data"] || []).each do |t|
    territories << {
      code: t.dig("relationships", "territory", "data", "id"),
      available: t.dig("attributes", "available")
    }
  end
  url = page.dig("links", "next")
end

on_now = territories.count { |t| t[:available] }
puts "current: #{territories.size} territories known, #{on_now} available"
missing = KEEP - territories.map { |t| t[:code] }
abort "wanted territories not offered by Apple: #{missing.join(', ')}" unless missing.empty?

refs = []
included = []
territories.each_with_index do |t, i|
  ref = "${t#{i}}"
  refs << { type: "territoryAvailabilities", id: ref }
  included << {
    type: "territoryAvailabilities",
    id: ref,
    attributes: { available: KEEP.include?(t[:code]) },
    relationships: { territory: { data: { type: "territories", id: t[:code] } } }
  }
end

puts "writing: #{KEEP.join(', ')} on, #{territories.size - KEEP.size} off"
code, res = ASC.post("/v2/appAvailabilities", {
  data: {
    type: "appAvailabilities",
    attributes: { availableInNewTerritories: false },
    relationships: {
      app: { data: { type: "apps", id: APP_ID } },
      territoryAvailabilities: { data: refs }
    }
  },
  included: included
})
ASC.expect!(code, res, 200, 201, context: "replacing territory availability")
puts "written."

# Read back through a fresh request — the create response echoes the payload.
after = []
code, avail = ASC.get("/v1/apps/#{APP_ID}/appAvailabilityV2")
ASC.expect!(code, avail, 200, context: "re-reading app availability")
url = "/v2/appAvailabilities/#{avail.dig('data', 'id')}/territoryAvailabilities?limit=200&include=territory"
while url
  code, page = ASC.get(url)
  ASC.expect!(code, page, 200, context: "re-listing territory availabilities")
  (page["data"] || []).each do |t|
    after << t.dig("relationships", "territory", "data", "id") if t.dig("attributes", "available")
  end
  url = page.dig("links", "next")
end

puts "now available in: #{after.sort.join(', ')} (#{after.size})"
puts "newTerritories: #{avail.dig('data', 'attributes', 'availableInNewTerritories')}"
abort "MISMATCH — expected exactly #{KEEP.join(', ')}" unless after.sort == KEEP.sort
puts "OK"
