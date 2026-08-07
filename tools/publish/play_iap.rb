# Create (or update) the Play one-time product for ByeByeJob Pro and make it
# purchasable. Idempotent: re-running upserts the same product.
#
# Order matters. This must run AFTER the AAB has been uploaded to a track —
# the API rejects product creation with
#   "Can't create product. To fix, request billing permission."
# until an artifact declaring com.android.vending.BILLING exists. The message
# names a permission, but it is about the app's artifact, not the service
# account. The live 1.0.0+4 binary has no billing permission; 1.1.0+5 does.
#
# Four API details that are easy to get wrong:
#   * The legacy `inappproducts` API is retired and 403s ("migrate to the new
#     publishing API"), so this uses `monetization.onetimeproducts`.
#   * Path casing is inconsistent: PATCH uses lowercase `onetimeproducts`,
#     while the batch state methods use camelCase `oneTimeProducts`. The wrong
#     one 404s silently.
#   * `convertRegionPrices` takes a TAX-EXCLUSIVE price and returns
#     TAX-INCLUSIVE ones, so hitting a £4.99 shelf price means feeding it
#     £4.99 / 1.2. Feeding it 4.99 directly yields £5.99.
#   * The US row is OVERRIDDEN to exactly $4.99 rather than taking whatever the
#     conversion produces. That is a recorded founder decision (PIPELINE.md
#     stage 7, docs/MONETIZATION.md §4) and a deliberate departure from the
#     sleepy_clock auto-conversion precedent: this app's two markets are UK and
#     US, and the US price is a shelf price in its own right, not a derivative
#     of the UK one.
require_relative "play"

PRODUCT_ID = "com.froggyeye.byebyejob.pro"
OPTION_ID = "buy"
REGIONS_VERSION = "2025/03"

# £4.99 inclusive of UK VAT. See the note above about why this is divided.
BASE_UNITS = 4
BASE_NANOS = 158_333_333
TARGET_GB = { "currencyCode" => "GBP", "units" => "4", "nanos" => 990_000_000 }
TARGET_US = { "currencyCode" => "USD", "units" => "4", "nanos" => 990_000_000 }

TITLE = "ByeByeJob Pro"
# Play allows 200 characters here. Apple's IAP description caps at 55, so the
# App Store gets its own shorter line — do not try to share one string.
DESCRIPTION = "Export your calculation as a PDF, compare an offer against " \
              "statutory, use the letter templates and the plain-English " \
              "clause explainer. One payment, no subscription."

def money(p)
  return "-" unless p
  "#{p['currencyCode']} #{p['units']}.#{format('%02d', p['nanos'].to_i / 10_000_000)}"
end

def same_money?(a, b)
  a && b && a["currencyCode"] == b["currencyCode"] &&
    a["units"].to_s == b["units"].to_s && a["nanos"].to_i == b["nanos"].to_i
end

puts "== converting regional prices from a GBP base =="
code, conv = Play.raw("POST", "/pricing:convertRegionPrices", {
  price: { currencyCode: "GBP", units: BASE_UNITS.to_s, nanos: BASE_NANOS }
})
Play.expect!(code, conv, 200, context: "convertRegionPrices")

converted = conv["convertedRegionPrices"] || {}
abort "convertRegionPrices returned no regions" if converted.empty?
puts "  regions: #{converted.size}"
puts "  GB: #{money(converted.dig('GB', 'price'))}   US (converted): #{money(converted.dig('US', 'price'))}"

# Assert the base region before writing anything — this is the figure the
# founder agreed, and a silent VAT slip here ships the wrong shelf price.
gb = converted.dig("GB", "price")
unless same_money?(gb, TARGET_GB)
  abort "GB price is #{money(gb)}, expected #{money(TARGET_GB)} — refusing to write"
end

regional = converted.map do |region_code, entry|
  price = region_code == "US" ? TARGET_US : entry["price"]
  { regionCode: region_code, price: price, availability: "AVAILABLE" }
end
puts "  US overridden to #{money(TARGET_US)} (founder decision)"

puts
puts "== upserting #{PRODUCT_ID} =="
body = {
  packageName: Play::PACKAGE,
  productId: PRODUCT_ID,
  regionsVersion: { version: REGIONS_VERSION },
  listings: [
    { languageCode: "en-GB", title: TITLE, description: DESCRIPTION },
    { languageCode: "en-US", title: TITLE, description: DESCRIPTION }
  ],
  purchaseOptions: [
    {
      purchaseOptionId: OPTION_ID,
      # legacyCompatible is required for the classic Play Billing flow the
      # Flutter in_app_purchase plugin uses; without it the plugin never
      # resolves the product and the paywall shows a bare "Unlock Pro".
      buyOption: { legacyCompatible: true },
      regionalPricingAndAvailabilityConfigs: regional,
      newRegionsConfig: {
        availability: "AVAILABLE",
        usdPrice: conv.dig("convertedOtherRegionsPrice", "usdPrice"),
        eurPrice: conv.dig("convertedOtherRegionsPrice", "eurPrice")
      }
    }
  ]
}

code, res = Play.raw("PATCH", "/onetimeproducts/#{PRODUCT_ID}", body, {
  "allowMissing" => "true",
  "updateMask" => "listings,purchaseOptions",
  "regionsVersion.version" => REGIONS_VERSION
})
Play.expect!(code, res, 200, context: "upserting #{PRODUCT_ID}")
puts "  upserted"

state = res.dig("purchaseOptions", 0, "state")
puts "  purchase option state: #{state}"

# A freshly upserted purchase option is DRAFT. An inactive option cannot be
# bought or even tested, so activate it explicitly.
if state != "ACTIVE"
  puts
  puts "== activating the purchase option =="
  # Each entry in `requests` is a one-of wrapper: the identifying fields belong
  # on the inner activate request, not alongside it. Putting packageName /
  # productId at the wrapper level fails with "Cannot find field".
  code, act = Play.raw("POST", "/oneTimeProducts/#{PRODUCT_ID}/purchaseOptions:batchUpdateStates", {
    requests: [
      {
        activatePurchaseOptionRequest: {
          packageName: Play::PACKAGE,
          productId: PRODUCT_ID,
          purchaseOptionId: OPTION_ID
        }
      }
    ]
  })
  Play.expect!(code, act, 200, context: "activating #{OPTION_ID}")
  puts "  activated"
end

puts
puts "== read-back =="
code, final = Play.raw("GET", "/oneTimeProducts/#{PRODUCT_ID}")
Play.expect!(code, final, 200, context: "reading back #{PRODUCT_ID}")
opt = final["purchaseOptions"].first
puts "  productId:        #{final['productId']}"
(final["listings"] || []).each { |l| puts "  listing[#{l['languageCode']}]: #{l['title']}" }
puts "  option:           #{opt['purchaseOptionId']} state=#{opt['state']} legacyCompatible=#{opt.dig('buyOption', 'legacyCompatible')}"
regions = opt["regionalPricingAndAvailabilityConfigs"] || []
puts "  regions priced:   #{regions.size}"
%w[GB US AU CA].each do |cc|
  r = regions.find { |x| x["regionCode"] == cc }
  puts "    #{cc}: #{money(r && r['price'])} #{r && r['availability']}"
end

final_gb = regions.find { |x| x["regionCode"] == "GB" }&.dig("price")
final_us = regions.find { |x| x["regionCode"] == "US" }&.dig("price")

problems = []
problems << "GB is #{money(final_gb)}, expected #{money(TARGET_GB)}" unless same_money?(final_gb, TARGET_GB)
problems << "US is #{money(final_us)}, expected #{money(TARGET_US)}" unless same_money?(final_us, TARGET_US)
problems << "state is #{opt['state']}, expected ACTIVE" unless opt["state"] == "ACTIVE"
problems << "legacyCompatible is not true" unless opt.dig("buyOption", "legacyCompatible")

if problems.empty?
  puts
  puts "OK — #{PRODUCT_ID} is ACTIVE at #{money(final_gb)} in GB and #{money(final_us)} in US."
else
  abort "MISMATCH:\n  #{problems.join("\n  ")}"
end
