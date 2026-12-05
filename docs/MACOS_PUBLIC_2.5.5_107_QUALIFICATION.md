# Photos Library Sort Helper 2.5.5 build 107

Build category: Public

Status: formally accepted on 2026-12-05 after technical qualification, Cernan Homegrown Apps publication, Jemison cross-Mac verification, and owner runtime acceptance.

## Approved identity

- Publisher registry ID: `photos-sort`
- Stable Homegrown Apps name: `Photos Library Sort Helper.app`
- Bundle ID: `com.sidelarklabs.photoslibrarysorthelper`
- Marketing version: `2.5.5`
- Build number: `107` (shared macOS/iOS counter)
- Architectures: `arm64`, `x86_64`
- Photos entitlement: `com.apple.security.personal-information.photos-library`
- Previous version-numbered app: `Photos Library Sort Helper 2.5.5 (90).app`; it was already absent from Homegrown Apps when retirement to Trash was attempted after acceptance

## Packaging and source provenance

The build 106 publication failure showed that iCloud adds FinderInfo to the icon-only SwiftPM resource bundle. Build 107 excludes `Sources/PhotoSortHelper/Assets.xcassets` from SwiftPM processing because macOS source has no `Bundle.module` lookups. The established packager still compiles the catalog into `Contents/Resources/AppIcon.icns`; the iOS Xcode target retains its independent asset-catalog entry. The resulting macOS app has no nested bundle or nested code.

- Package correction commit: `234f9d91c775ebdfe3e600f0419d5581e332826b`
- Dedicated build allocation and source commit: `4aa58d9ded638940026912b3e74354dd0f1c0f44`
- Allocation ID: `b0345c3c-123f-43e2-8e44-8a872a0b6c9c`
- Source tree: `ce2bb0a5163c79dfb3176c1557cccc15f78537db`
- Committed source archive SHA-256: `15be84c0e90d5a71b8530ceb6e52ff30282fa29b2fffa78a3211c96526d96b2a`
- Built `AppIcon.icns`: present, 2,122,819 bytes; SwiftPM resource bundles: none; unexpected nested code: none.

## Qualification results

- Four isolated build-numbering tests and all 95 Swift tests passed. GitHub `CI Tests` runs 47550881601 and 47550912760 passed. Tests left the shared counter unchanged; both macOS and iOS metadata are 107. The GitHub Release workflow did not run, and no GitHub release was published.
- Central Developer ID signing passed for the app (request `9a2a613a-3cc7-4c6a-afb3-9075f92dd94e`) and DMG (`5d0809b9-b679-48b1-be0f-de6ac0b297d3`). Both Apple notarization submissions were Accepted with zero logged issues: app request `6aee10c2-fb81-4767-a0d7-72b229bd6fcf`, Apple submission `8d44d8b3-1bd8-4231-b91b-b56862451cbf`; DMG request `d6e41eb1-a1c6-4c6a-9d4b-631d64dfb79e`, Apple submission `62b78e8f-0a0b-4bfb-88bf-3b1f45383144`.
- App and DMG passed the Public verifier after stapling. Checks confirmed version/build, bundle identity, both architectures, the exact Photos entitlement, Developer ID identity/team, Hardened Runtime, secure timestamp, disabled development features, stapled tickets, and Gatekeeper. The UDZO DMG checksum and its enclosed app also passed. The final app and DMG are under `~/Development/Validation/PhotosSortHelper-Public-v2.5.5-build107/`; machine-readable evidence is in its `Evidence/` directory.
- Focused Sol review accepted the build-number and release-flow changes and the corrective icon packaging. The app packaging review confirmed that Finder/About icon generation remains intact and the iOS asset catalog is untouched.
- Automated qualification and packaging did not use or modify actual Photos library assets.

## Automated retention and publication

Publisher request `604f6d64-93f8-4e58-bb9b-5d820049fa1c` retained and published build 107. Retention is at `/Volumes/5TB External/Development/Builds/PhotosSortHelper-Public-v2.5.5-build107`. The stable app is `~/Library/Mobile Documents/com~apple~CloudDocs/Homegrown Apps/Photos Library Sort Helper.app`. Cernan confirmed the iCloud upload and verified both the staged and published copies under the existing policy.

The publisher returned `accepted_with_delivery_metadata_warning`: the only warning is the already-qualified FinderInfo on the outer app bundle. The published app has no nested bundles; health inventory reports `nested_bundles: []`. The narrow outer-bundle exception was not changed. The publisher's in-sandbox retained-DMG check could not read the format or mount the image (`Device not configured`); it applied its documented compensation to the previously full-strict-verified, byte-identical DMG and passed the remaining signed-image, staple, and Gatekeeper checks. This did not block retention or publication.

Build 106's failed publication and retained artifacts are documented in the [build 106 record](MACOS_PUBLIC_2.5.5_106_QUALIFICATION.md). The owner confirmed that build 107 passed Jemison cross-Mac verification and runtime acceptance on 2026-12-05. The stable-name app and permanent build-107 retention archive were verified present. The build-90 app was already absent from Homegrown Apps; `/usr/bin/trash` reported that the requested path did not exist, so no app or retained archive was removed by this closeout.

## Jemison delivery confirmation

On Jemison, open Terminal and run the publisher's confirmation script with this request ID:

```sh
ssh cernan '$HOME/Development/Tools/sidelark-publishing/bin/sidelark-publish remote-script' | /bin/sh -s -- 604f6d64-93f8-4e58-bb9b-5d820049fa1c
```

It verifies the synchronized stable-name app on Jemison and records the cross-Mac result against this publication request.

## Owner runtime acceptance

The owner accepted build 107 after the following checks on Cernan and Jemison:

1. Quit any running Photos Library Sort Helper instance. In Finder, open **Homegrown Apps** and launch **Photos Library Sort Helper.app**.
2. Confirm the Finder icon and the icon in About look correct. About should report **Version 2.5.5 (Build 107)**. Open Settings and confirm existing preferences appear intact.
3. If checking Photos access, browse a read-only scan and do not queue album changes or commit actions. For Folder-mode writes, use a disposable copied folder. No Photos assets need to be changed for this smoke test.
4. Repeat the icon, About, launch, and settings checks on Jemison after the cross-Mac confirmation succeeds.

Do not run the old version-numbered app and the stable-name replacement at the same time. Both use the same bundle identity and local data. Acceptance is complete; the stable-name application remains intact and the retained build archives are preserved.
