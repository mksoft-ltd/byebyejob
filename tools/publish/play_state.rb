# Read back the live Play state for this app: listing locales, track releases,
# uploaded bundles and images. Read-only — the edit it opens is discarded.
#
# This is the verification step after `fastlane android release`. supply's exit
# code says the edit committed, not that the listing looks the way it should.
require_relative "play"

Play.inspect_edit do |edit|
  puts "edit: #{edit.id} (will be discarded)"
  puts

  puts "== listings =="
  begin
    listings = Play.service.list_edit_listings(Play::PACKAGE, edit.id).listings || []
    if listings.empty?
      puts "  (none)"
    else
      listings.each do |l|
        puts "  #{l.language}"
        puts "    title:  #{l.title.inspect}"
        puts "    short:  #{(l.short_description || '')[0, 60].inspect}#{'…' if (l.short_description || '').length > 60}"
        puts "    full:   #{(l.full_description || '').length} chars"
      end
    end
  rescue Google::Apis::ClientError => e
    puts "  ERROR #{e.message}"
  end
  puts

  puts "== images (per locale) =="
  (Play.service.list_edit_listings(Play::PACKAGE, edit.id).listings || []).each do |l|
    %w[phoneScreenshots sevenInchScreenshots tenInchScreenshots icon featureGraphic].each do |type|
      images = Play.service.list_edit_images(Play::PACKAGE, edit.id, l.language, type).images || []
      puts "  #{l.language}/#{type}: #{images.size}" unless images.empty?
    end
  end
  puts

  puts "== tracks =="
  %w[production beta alpha internal].each do |track|
    begin
      t = Play.service.get_edit_track(Play::PACKAGE, edit.id, track)
      releases = t.releases || []
      if releases.empty?
        puts "  #{track}: (no releases)"
      else
        releases.each do |r|
          puts "  #{track}: status=#{r.status} name=#{r.name.inspect} versionCodes=#{r.version_codes.inspect} userFraction=#{r.user_fraction.inspect}"
          (r.release_notes || []).each do |n|
            puts "    notes[#{n.language}]: #{n.text.to_s.lines.first.to_s.strip[0, 60].inspect}"
          end
        end
      end
    rescue Google::Apis::ClientError => e
      puts "  #{track}: ERROR #{e.message.lines.first.strip}"
    end
  end
  puts

  puts "== bundles =="
  begin
    bundles = Play.service.list_edit_bundles(Play::PACKAGE, edit.id).bundles || []
    bundles.each { |b| puts "  versionCode=#{b.version_code} sha256=#{b.sha256}" }
    puts "  (none)" if bundles.empty?
  rescue Google::Apis::ClientError => e
    puts "  ERROR #{e.message.lines.first.strip}"
  end
end

puts
puts "== one-time products =="
code, body = Play.raw("GET", "/oneTimeProducts", nil, { "pageSize" => 50 })
if code == 200
  products = (body["oneTimeProducts"] || [])
  if products.empty?
    puts "  (none)"
  else
    products.each do |p|
      puts "  #{p['productId']}"
      (p["listings"] || []).each { |l| puts "    listing[#{l['languageCode']}]: #{l['title'].inspect}" }
      (p["purchaseOptions"] || []).each do |o|
        puts "    option #{o['purchaseOptionId']}: state=#{o['state']} legacyCompatible=#{o.dig('buyOption', 'legacyCompatible')}"
        gb = (o["regionalPricingAndAvailabilityConfigs"] || []).find { |r| r["regionCode"] == "GB" }
        us = (o["regionalPricingAndAvailabilityConfigs"] || []).find { |r| r["regionCode"] == "US" }
        [["GB", gb], ["US", us]].each do |cc, r|
          next unless r
          price = r["price"]
          puts "      #{cc}: #{price['currencyCode']} #{price['units']}.#{format('%02d', (price['nanos'].to_i / 10_000_000))} availability=#{r['availability']}"
        end
        puts "      regions priced: #{(o['regionalPricingAndAvailabilityConfigs'] || []).size}"
      end
    end
  end
else
  puts "  HTTP #{code}: #{body.inspect[0, 300]}"
end
