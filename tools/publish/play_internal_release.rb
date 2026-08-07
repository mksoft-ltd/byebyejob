# Put the already-uploaded versionCode 5 bundle onto the INTERNAL track as a
# completed release, without re-uploading it.
#
# Why this exists, and why it is not a shortcut around review:
#
# Creating the one-time product fails with
#   "Can't create product. To fix, request billing permission."
# even though the 1.1.0+5 bundle declaring com.android.vending.BILLING is
# already uploaded. The reason is that ByeByeJob is an app that is ALREADY LIVE:
# Play evaluates the billing permission against artifacts that are *active in a
# track*, and the only active artifact is production versionCode 4, which has no
# billing permission. The versionCode 5 release sitting in production as a
# `draft` does not count.
#
# The internal testing track is the cheapest way to make a billing-declaring
# artifact active: it is visible only to the internal tester list, needs no
# review, and does not touch the production listing or the paid->free flip that
# the founder still owns. Production stays a draft.
#
# This does a track update rather than a supply run because the bundle is
# already on Play — re-uploading versionCode 5 is rejected as a duplicate.
require_relative "play"

VERSION_CODE = 5
TRACK = "internal"

edit = Play.service.insert_edit(Play::PACKAGE)
puts "edit: #{edit.id}"

track = Google::Apis::AndroidpublisherV3::Track.new(
  track: TRACK,
  releases: [
    Google::Apis::AndroidpublisherV3::TrackRelease.new(
      name: "1.1.0 (#{VERSION_CODE})",
      version_codes: [VERSION_CODE.to_s],
      status: "completed"
    )
  ]
)

updated = Play.service.update_edit_track(Play::PACKAGE, edit.id, TRACK, track)
puts "staged: #{TRACK} -> #{updated.releases.map { |r| "#{r.name} #{r.status} #{r.version_codes.inspect}" }.join(', ')}"

Play.service.commit_edit(Play::PACKAGE, edit.id)
puts "committed."

# Read back through a fresh, discarded edit — the commit response does not
# prove what the track now holds.
Play.inspect_edit do |e|
  t = Play.service.get_edit_track(Play::PACKAGE, e.id, TRACK)
  t.releases.each do |r|
    puts "  #{TRACK}: status=#{r.status} name=#{r.name.inspect} versionCodes=#{r.version_codes.inspect}"
  end
end
