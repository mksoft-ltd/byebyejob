# Everything on the Apple side that an App Store Connect API key CAN do but
# fastlane cannot, run in one pass. Adapted from sleepy_clock's script; the
# differences are noted where they matter.
#
#   1. Price schedule -> FREE. This app is LIVE AND PAID (GBP 3.99 / USD 3.99),
#      so this is a paid->free conversion, not a first pricing. deliver's
#      price_tier uses a legacy PATCH the current API rejects.
#   2. Age rating declaration, which hangs off the appInfo and not the version.
#   3. The in-app purchase, its localisation, its price, its availability, and
#      the review screenshot that gates it out of MISSING_METADATA.
#   4. Territory availability pruned to GBR + USA.
#
# Safe to re-run: every step checks for the existing resource first, and each
# step is independent so a failure late on does not undo the work before it.
#
#   GEM_HOME=/opt/homebrew/Cellar/fastlane/2.237.0/libexec \
#   GEM_PATH=$GEM_HOME /opt/homebrew/opt/ruby/bin/ruby tools/publish/asc_finish.rb
require_relative "asc"
require "digest"
require "base64"

BUNDLE_ID   = "com.froggyeye.byebyejob"
PRODUCT_ID  = "com.froggyeye.byebyejob.pro"
IAP_NAME    = "ByeByeJob Pro"
# ASC caps the IAP description at 55 characters. The long copy lives on Play.
IAP_DESC    = "PDF export, letters, offer compare, clause explainer."
IAP_PRICE_GBP = "4.99"
# Set EXPLICITLY rather than left to Apple's equalisation from the GBP base.
# Recorded founder decision (PIPELINE.md stage 7, docs/MONETIZATION.md §4):
# the UK and US are this app's two markets and the US price is a shelf price in
# its own right. Play's own conversion of GBP 4.99 came out at USD 5.49, which
# is exactly the drift being avoided.
IAP_PRICE_USD = "4.99"
TERRITORIES = %w[GBR USA].freeze
REVIEW_SHOT = File.expand_path("../../store_assets/screenshots/raw/ios/06_pro.png", __dir__)

def h1(text) = puts("\n== #{text} ==")

problems = []
def note(problems, msg)
  puts "  ! #{msg}"
  problems << msg
end

# ---------------------------------------------------------------- app record
h1 "app record"
code, body = ASC.get("/v1/apps?filter[bundleId]=#{BUNDLE_ID}&limit=10")
ASC.expect!(code, body, 200, context: "listing apps")
app = (body["data"] || []).first
abort "No App Store Connect record for #{BUNDLE_ID}" unless app
APP_ID = app["id"]
puts "  #{APP_ID}  #{app.dig('attributes', 'name').inspect}  sku=#{app.dig('attributes', 'sku')}"

code, body = ASC.get("/v1/apps/#{APP_ID}/appStoreVersions?limit=20")
ASC.expect!(code, body, 200, context: "listing app store versions")
platforms = (body["data"] || []).map { |v| v.dig("attributes", "platform") }.uniq
puts "  appStoreVersion platforms: #{platforms.inspect}"
note(problems, "a non-iOS appStoreVersion exists — see the stray-macOS repair in PIPELINE.md") if platforms.any? { |p| p != "IOS" }

# ------------------------------------------------------------------- price
h1 "price schedule (free)"
# A plain GET of appPriceSchedule answers 200 with a placeholder whose id is the
# app id even when nothing is scheduled, so a bare `data.id` test is always
# true. Ask for the prices themselves.
#
# This app already HAS a schedule (it is live and paid), so unlike a new app the
# check cannot be "does a schedule exist" — it has to be "is the scheduled price
# actually free".
code, body = ASC.get("/v1/appPriceSchedules/#{APP_ID}/manualPrices?include=appPricePoint&limit=200")
current = code == 200 ? (body["included"] || []).select { |i| i["type"] == "appPricePoints" } : []
already_free = current.any? && current.all? { |p| p.dig("attributes", "customerPrice").to_f == 0.0 }
puts "  current manual prices: #{current.map { |p| p.dig('attributes', 'customerPrice') }.uniq.inspect}"

if already_free
  puts "  already free"
else
  code, points = ASC.get("/v1/apps/#{APP_ID}/appPricePoints?filter[territory]=USA&limit=200")
  ASC.expect!(code, points, 200, context: "listing price points")
  free = (points["data"] || []).find { |p| p.dig("attributes", "customerPrice").to_f == 0.0 }
  abort "  no free price point returned" unless free

  code, res = ASC.post("/v1/appPriceSchedules", {
    data: {
      type: "appPriceSchedules",
      relationships: {
        app: { data: { type: "apps", id: APP_ID } },
        baseTerritory: { data: { type: "territories", id: "USA" } },
        manualPrices: { data: [{ type: "appPrices", id: "${price-free}" }] }
      }
    },
    included: [
      {
        type: "appPrices",
        id: "${price-free}",
        relationships: { appPricePoint: { data: { type: "appPricePoints", id: free["id"] } } }
      }
    ]
  })
  ASC.expect!(code, res, 201, context: "creating the free price schedule")
  puts "  set to Free"
end

# -------------------------------------------------------------- age rating
h1 "age rating"
# `include=` is required: JSON:API omits a relationship's `data` member unless
# the related resource is included, so reading the id off a plain GET always
# came back nil and looked like "no declaration exists".
code, infos = ASC.get("/v1/apps/#{APP_ID}/appInfos?include=ageRatingDeclaration")
ASC.expect!(code, infos, 200, context: "listing appInfos")

# A live app has TWO appInfos: the READY_FOR_SALE one describing what is on the
# store right now, and the editable one for the version being prepared. Only
# the editable one accepts a PATCH — the live one answers 409 "This age rating
# declaration is not editable", which is not a problem to fix, it is the wrong
# resource. Filter rather than rescue, so a genuine 409 still fails loudly.
editable = (infos["data"] || []).reject { |i| i.dig("attributes", "appStoreState") == "READY_FOR_SALE" }
puts "  appInfos: #{(infos['data'] || []).size} total, #{editable.size} editable"
decl_ids = editable.map { |i| i.dig("relationships", "ageRatingDeclaration", "data", "id") }.compact.uniq
abort "  no editable appInfo with an ageRatingDeclaration" if decl_ids.empty?

# Every answer is the honest one for this app: a redundancy and severance
# calculator with no ads, no UGC, no web view, no chat and one non-consumable
# unlock. The result is 4+, which matches the live 1.0 rating (docs/ASO.md §1).
#
# No ageRatingOverrideV2. Play's target audience is 18+, but that is a question
# about who the app is FOR; Apple's rating is a question about what is IN it,
# and there is nothing in it. data_safety_answers.md §6 already anticipates the
# two answers differing.
decl_ids.each do |decl_id|
  code, res = ASC.patch("/v1/ageRatingDeclarations/#{decl_id}", {
    data: {
      type: "ageRatingDeclarations",
      id: decl_id,
      attributes: {
        alcoholTobaccoOrDrugUseOrReferences: "NONE",
        contests: "NONE",
        gamblingSimulated: "NONE",
        gunsOrOtherWeapons: "NONE",
        horrorOrFearThemes: "NONE",
        matureOrSuggestiveThemes: "NONE",
        medicalOrTreatmentInformation: "NONE",
        profanityOrCrudeHumor: "NONE",
        sexualContentGraphicAndNudity: "NONE",
        sexualContentOrNudity: "NONE",
        violenceCartoonOrFantasy: "NONE",
        violenceRealistic: "NONE",
        violenceRealisticProlongedGraphicOrSadistic: "NONE",
        advertising: false,
        ageAssurance: false,
        gambling: false,
        # Boolean despite reading like a content category — medicalOrTreatment-
        # Information above is the enum, this one is not.
        healthOrWellnessTopics: false,
        lootBox: false,
        messagingAndChat: false,
        parentalControls: false,
        socialMedia: false,
        socialMediaAgeRestricted: false,
        unrestrictedWebAccess: false,
        userGeneratedContent: false
      }
    }
  })
  ASC.expect!(code, res, 200, context: "setting age rating declaration #{decl_id}")
  puts "  declaration #{decl_id} set (expect 4+)"
end

# --------------------------------------------------------------------- IAP
h1 "in-app purchase #{PRODUCT_ID}"
code, body = ASC.get("/v1/apps/#{APP_ID}/inAppPurchasesV2?limit=200")
ASC.expect!(code, body, 200, context: "listing IAPs")
iap = (body["data"] || []).find { |p| p.dig("attributes", "productId") == PRODUCT_ID }

unless iap
  code, res = ASC.post("/v2/inAppPurchases", {
    data: {
      type: "inAppPurchases",
      attributes: {
        name: IAP_NAME,
        productId: PRODUCT_ID,
        inAppPurchaseType: "NON_CONSUMABLE",
        reviewNote: "Open More -> ByeByeJob Pro, or tap any Pro-only feature " \
                    "(Export as PDF on a calculator result, Letter Templates, " \
                    "Offer Comparison, Clause Explainer) to reach this screen. " \
                    "The redundancy and severance calculator itself is free and " \
                    "is not gated. Restore Purchase is on the same screen and " \
                    "also at More -> Legal & About, reachable without hitting a " \
                    "lock first."
      },
      relationships: { app: { data: { type: "apps", id: APP_ID } } }
    }
  })
  ASC.expect!(code, res, 201, context: "creating the IAP")
  iap = res["data"]
  puts "  created #{iap['id']}"
else
  puts "  exists #{iap['id']}"
end
IAP_ID = iap["id"]

# Territory availability is its own resource, not an attribute on the IAP.
#
# Deliberately ALL territories, not the GBR+USA the app itself is pruned to:
# the app's own availability is what gates who can see the product, and leaving
# the IAP broad means a later country expansion does not silently ship an app
# whose paywall cannot sell.
code, avail = ASC.get("/v2/inAppPurchases/#{IAP_ID}/inAppPurchaseAvailability")
if code == 200 && avail.dig("data", "id")
  puts "  availability exists (newTerritories=#{avail.dig('data', 'attributes', 'availableInNewTerritories')})"
else
  code, terr = ASC.get("/v1/territories?limit=200")
  ASC.expect!(code, terr, 200, context: "listing territories")
  ids = (terr["data"] || []).map { |t| { type: "territories", id: t["id"] } }
  abort "  no territories returned" if ids.empty?

  code, res = ASC.post("/v1/inAppPurchaseAvailabilities", {
    data: {
      type: "inAppPurchaseAvailabilities",
      attributes: { availableInNewTerritories: true },
      relationships: {
        inAppPurchase: { data: { type: "inAppPurchases", id: IAP_ID } },
        availableTerritories: { data: ids }
      }
    }
  })
  ASC.expect!(code, res, 201, context: "setting IAP availability")
  puts "  availability set (#{ids.size} territories)"
end

# localisation
code, body = ASC.get("/v2/inAppPurchases/#{IAP_ID}/inAppPurchaseLocalizations")
locs = code == 200 ? (body["data"] || []) : []
if locs.empty?
  code, res = ASC.post("/v1/inAppPurchaseLocalizations", {
    data: {
      type: "inAppPurchaseLocalizations",
      attributes: { locale: "en-GB", name: IAP_NAME, description: IAP_DESC },
      relationships: { inAppPurchaseV2: { data: { type: "inAppPurchases", id: IAP_ID } } }
    }
  })
  ASC.expect!(code, res, 201, context: "creating the IAP localisation")
  puts "  localisation created (#{IAP_DESC.length}/55 chars)"
else
  puts "  localisation exists (#{locs.map { |l| l.dig('attributes', 'locale') }.join(', ')})"
end

# price — GBR base plus an explicit USA override
#
# The existence check MUST look at manualPrices, not at `data.id`. ASC answers
# this endpoint with a stub schedule whose id is the IAP's own id and whose
# baseTerritory defaults to USA even when no price has ever been set, so a bare
# `data.id` test reports "price schedule exists" for a priceless IAP and leaves
# it stuck in MISSING_METADATA with no error anywhere.
code, body = ASC.get("/v2/inAppPurchases/#{IAP_ID}/iapPriceSchedule?include=manualPrices")
existing = code == 200 ? (body["included"] || []).count { |i| i["type"] == "inAppPurchasePrices" } : 0
if existing >= 2
  puts "  price schedule exists (#{existing} manual prices)"
else
  def price_point(iap_id, territory, want)
    code, points = ASC.get("/v2/inAppPurchases/#{iap_id}/pricePoints?filter[territory]=#{territory}&limit=8000")
    ASC.expect!(code, points, 200, context: "listing IAP price points for #{territory}")
    point = (points["data"] || []).find { |p| p.dig("attributes", "customerPrice") == want }
    abort "  no #{territory} #{want} price point" unless point
    point
  end

  gbp = price_point(IAP_ID, "GBR", IAP_PRICE_GBP)
  usd = price_point(IAP_ID, "USA", IAP_PRICE_USD)

  code, res = ASC.post("/v1/inAppPurchasePriceSchedules", {
    data: {
      type: "inAppPurchasePriceSchedules",
      relationships: {
        inAppPurchase: { data: { type: "inAppPurchases", id: IAP_ID } },
        baseTerritory: { data: { type: "territories", id: "GBR" } },
        manualPrices: { data: [
          { type: "inAppPurchasePrices", id: "${priceGBR}" },
          { type: "inAppPurchasePrices", id: "${priceUSA}" }
        ] }
      }
    },
    included: [
      {
        type: "inAppPurchasePrices",
        id: "${priceGBR}",
        attributes: { startDate: nil, endDate: nil },
        relationships: { inAppPurchasePricePoint: { data: { type: "inAppPurchasePricePoints", id: gbp["id"] } } }
      },
      {
        type: "inAppPurchasePrices",
        id: "${priceUSA}",
        attributes: { startDate: nil, endDate: nil },
        relationships: { inAppPurchasePricePoint: { data: { type: "inAppPurchasePricePoints", id: usd["id"] } } }
      }
    ]
  })
  ASC.expect!(code, res, 201, context: "creating the IAP price schedule")
  puts "  price set to GBP #{IAP_PRICE_GBP} (base) and USD #{IAP_PRICE_USD} (explicit)"
end

# review screenshot — until this is attached the IAP sits in MISSING_METADATA
h1 "IAP review screenshot"
code, body = ASC.get("/v2/inAppPurchases/#{IAP_ID}/appStoreReviewScreenshot")
if code == 200 && body.dig("data", "id") && body.dig("data", "attributes", "assetDeliveryState", "state") == "COMPLETE"
  puts "  already attached"
else
  abort "  missing #{REVIEW_SHOT}" unless File.exist?(REVIEW_SHOT)
  bytes = File.binread(REVIEW_SHOT)
  code, res = ASC.post("/v1/inAppPurchaseAppStoreReviewScreenshots", {
    data: {
      type: "inAppPurchaseAppStoreReviewScreenshots",
      attributes: { fileName: File.basename(REVIEW_SHOT), fileSize: bytes.bytesize },
      relationships: { inAppPurchaseV2: { data: { type: "inAppPurchases", id: IAP_ID } } }
    }
  })
  ASC.expect!(code, res, 201, context: "reserving the review screenshot")
  shot = res["data"]

  shot.dig("attributes", "uploadOperations").each do |op|
    uri = URI(op["url"])
    req = Net::HTTP::Put.new(uri)
    (op["requestHeaders"] || []).each { |h| req[h["name"]] = h["value"] }
    req.body = bytes[op["offset"], op["length"]]
    r = Net::HTTP.start(uri.hostname, uri.port, use_ssl: uri.scheme == "https") { |h| h.request(req) }
    abort "  upload chunk failed: HTTP #{r.code}" unless r.code.to_i.between?(200, 299)
  end

  code, res = ASC.patch("/v1/inAppPurchaseAppStoreReviewScreenshots/#{shot['id']}", {
    data: {
      type: "inAppPurchaseAppStoreReviewScreenshots",
      id: shot["id"],
      attributes: { uploaded: true, sourceFileChecksum: Digest::MD5.hexdigest(bytes) }
    }
  })
  ASC.expect!(code, res, 200, context: "committing the review screenshot")
  puts "  uploaded (#{bytes.bytesize} bytes)"
end

code, body = ASC.get("/v2/inAppPurchases/#{IAP_ID}")
puts "  IAP state: #{body.dig('data', 'attributes', 'state')}"

# ------------------------------------------------------------- territories
#
# Last on purpose: it is the step most likely to be rejected, and everything
# above should still stand if it is.
h1 "territory availability -> #{TERRITORIES.join(', ')}"
code, body = ASC.get("/v1/apps/#{APP_ID}/appAvailabilityV2?include=territoryAvailabilities&limit[territoryAvailabilities]=50")
if code == 200
  total = body.dig("data", "relationships", "territoryAvailabilities", "meta", "paging", "total")
  puts "  currently listed in #{total} territories"
end

refs = TERRITORIES.each_with_index.map { |_, i| { type: "territoryAvailabilities", id: "${t#{i}}" } }
included = TERRITORIES.each_with_index.map do |t, i|
  {
    type: "territoryAvailabilities",
    id: "${t#{i}}",
    attributes: { available: true },
    relationships: { territory: { data: { type: "territories", id: t } } }
  }
end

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
if [200, 201].include?(code)
  puts "  pruned to #{TERRITORIES.join(', ')}"
else
  detail = res.is_a?(Hash) && res["errors"] ? res["errors"].map { |e| e["detail"] }.join("; ") : res.inspect[0, 300]
  note(problems, "territory prune failed (HTTP #{code}): #{detail}")
end

puts
if problems.empty?
  puts "All API-side steps completed."
else
  puts "Completed with #{problems.size} problem(s):"
  problems.each { |p| puts "  - #{p}" }
end
