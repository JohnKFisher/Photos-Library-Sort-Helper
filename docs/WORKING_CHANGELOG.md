# Working Changelog

Internal source material for public release notes; keep entries understandable to non-technical users.

## Unreleased

### Added
- 

### Changed
- 

### Fixed
- Group position counts keep their place during an active review pass on iPhone, iPad, and Mac, instead of restarting at 1 as staged or committed groups leave the remaining list.
- Group previews stay steadier while loading: iPhone and iPad avoid rebuilding review groups for unrelated Photos updates, and Mac previews no longer fade out when a sharper image arrives. Skipping an iOS group now loads the next photo correctly.
- 

### Reliability / Data Safety
- Folder commits now finish cleanly when they move the last reviewable files, instead of restoring stale review choices after the source becomes empty.

### Internal / Maintenance
- 
