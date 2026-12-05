# Photos Library Sort Helper 2.5.5 build 107

Build category: Public

Status: implementation and qualification in progress. Build 106 remains consumed and retained; see the [build 106 delivery-failure record](MACOS_PUBLIC_2.5.5_106_QUALIFICATION.md).

## Approved identity

- Publisher registry ID: `photos-sort`
- Homegrown Apps name: `Photos Library Sort Helper.app`
- Bundle ID: `com.sidelarklabs.photoslibrarysorthelper`
- Marketing version: `2.5.5`
- Required architectures: `arm64`, `x86_64`
- Photos entitlement: `com.apple.security.personal-information.photos-library`
- Previous version-numbered app: retained until owner runtime acceptance

## Packaging correction

The macOS SwiftPM executable excludes the icon-only `Assets.xcassets` catalog. The build script still generates and qualifies `Contents/Resources/AppIcon.icns` from the same icon set; the iOS Xcode target keeps its existing independent asset-catalog reference. Qualification must confirm both architectures, the generated icon, no redundant nested SwiftPM bundle, and successful unchanged-policy Homegrown Apps delivery.

## Qualification record

Source provenance, tests, signing/notarization requests, verification evidence, retention, publication, and Jemison delivery status will be recorded after the build completes. No actual Photos library assets are used or modified by automated qualification. No GitHub release will be published.

## Owner runtime acceptance

Pending. After automated publication, launch the stable-name app on Cernan and Jemison; include Finder and About icon checks, confirm version 2.5.5 (107), review existing settings/state, and do not commit or queue Photos changes during the smoke test. Preserve the version-numbered copy until acceptance.
