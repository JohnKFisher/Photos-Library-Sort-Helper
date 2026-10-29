# Working Changelog

Internal source material for public release notes; keep entries understandable to non-technical users.

## Unreleased

### Added
- A new shared photo-review icon now appears on Mac, iPhone, and iPad.
- Review previews now show available images while sharper versions load from Photos or iCloud, with a small loading indicator and a retry action if an upgrade fails. Upcoming groups are prefetched within a bounded window, and obsolete requests are cancelled as you navigate.
- iPhone and iPad video thumbnails are labeled VIDEO. The selected preview also shows the duration when available and offers inline playback.
- 

### Changed
- On iPhone and iPad, pinch to zoom the selected preview, pan around while zoomed, and swipe between images in the current group. Swipes stop at the group's first and last images.
- 

### Fixed
- Group position counts keep their place during an active review pass on iPhone, iPad, and Mac, instead of restarting at 1 as staged or committed groups leave the remaining list.
- Group previews stay steadier while loading: iPhone and iPad avoid rebuilding review groups for unrelated Photos updates, and Mac previews no longer fade out when a sharper image arrives. Skipping an iOS group now loads the next photo correctly.
- 

### Reliability / Data Safety
- Folder commits now finish cleanly when they move the last reviewable files, instead of restoring stale review choices after the source becomes empty.

### Internal / Maintenance
- 
