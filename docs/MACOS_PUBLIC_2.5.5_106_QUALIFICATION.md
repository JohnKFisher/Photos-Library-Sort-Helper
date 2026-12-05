# Photos Library Sort Helper 2.5.5 build 106

Build category: Public

Status: app and DMG technical checks passed; Homegrown Apps publication was blocked by the nested FinderInfo rule. Build 106 remains consumed and retained. Build 107 supersedes this delivery attempt.

## Approved identity

- Publisher registry ID: `photos-sort`
- Homegrown Apps name: `Photos Library Sort Helper.app`
- Bundle ID: `com.sidelarklabs.photoslibrarysorthelper`
- Marketing version: `2.5.5`
- Universal architectures: `arm64`, `x86_64`
- Shared build allocation: `106`, after reconciling hosted builds 104 and 105
- Photos entitlement: `com.apple.security.personal-information.photos-library`
- Existing version-numbered Homegrown Apps copy: retained
- Missing bundle metadata reports `Unknown` rather than the stale About labels (`2.5.0` / build `2`); normal builds use generated version metadata.

## Qualification record

- Implementation commit: `59e2f1e002d5ff082c6a683950964ea7f057c2fe`; the dedicated build allocation commit is `3212e701a3566caae21dcb4c44c5f0ebb83e527d`.
- Source tree: `f413dd8deba09f94b63ab92cf35ccf24d8192ee3`; committed source archive SHA-256: `62eb43dea3a0d9f4d520e2a9f69e3565137897ce44d856eb20f3ce0a4c685f47`.
- Allocation ID: `0a9eab56-c4c1-4e18-ac7d-46646629016e`.
- Four isolated versioning tests and 95 Swift tests passed. GitHub `CI Tests` runs 47549104740, 47549127080, and 47549160367 passed. No GitHub Release workflow ran.
- The built app was version 2.5.5 (106), bundle `com.sidelarklabs.photoslibrarysorthelper`, universal `arm64`/`x86_64`, with the approved Photos entitlement. It contained the SwiftPM resource bundle `Contents/Resources/PhotosLibrarySortHelper_PhotosLibrarySortHelper.bundle`, generated from an icon-only asset catalog.
- Central signing requests `0ee3195c-b1d8-452c-80a3-74cfff3313d8` (app) and `326e6065-0b9f-4b8e-a0d3-45294f82ab23` (DMG) succeeded. Apple accepted notarization requests `91e80bd9-00a7-4782-a9af-86194c76b07a` / `f50249c6-6d0f-4742-9e9b-fb584fa9ceba` with submission IDs `79fae7ca-f132-4144-a6dc-7d4814c14521` / `ceae47a5-e64d-41c1-a14c-a4ba40ad747f`; both logs had zero issues. App and DMG Public verification, stapling, Gatekeeper, architecture, entitlement, attestation, and UDIF checksum checks passed.
- The publisher retained the verified artifacts at `/Volumes/5TB External/Development/Builds/PhotosSortHelper-Public-v2.5.5-build106` but failed the Homegrown stage with request `de071eda-dde6-49b4-b650-7d4d603b1bbc`: iCloud added FinderInfo inside the nested SwiftPM resource bundle. The existing policy correctly rejected it. `homegrown_state` remained `unchanged`; the version-numbered build 90 remained in place; no stable-name Photos app was published. The publisher's documented retained-DMG sandbox compensation was used; no policy exception was changed.
- Investigation confirmed that `Assets.xcassets` contains only app-icon artwork, no macOS code uses `Bundle.module`, the build script separately creates `Contents/Resources/AppIcon.icns`, and the iOS Xcode target has its own asset-catalog entry. Build 107 removes this redundant macOS SwiftPM bundle while keeping the icon and all iOS packaging unchanged. See [build 107 qualification](MACOS_PUBLIC_2.5.5_107_QUALIFICATION.md).
- Build, tests, and verification did not modify actual Photos library assets. No GitHub release was published.

## Owner runtime acceptance

Owner runtime acceptance applies to the replacement at build 107. The version-numbered application remains available for rollback until acceptance. Do not run both versions at the same time because they share the same application identity and local data.
