# macOS Public Distribution

The macOS Public workflow builds the committed `main` source, qualifies the app and DMG with centralized signing and verification tools, retains the qualified artifacts, then submits the app to Sidelark Publisher for Homegrown Apps delivery. It does not create a GitHub release. GitHub release packaging remains available for an explicitly allocated marketing-version release.

## Build allocation

`VERSION` and `BUILD_NUMBER` at the repository root are authoritative for both macOS and iOS. Tests do not allocate a build. A normal macOS package or iOS archive allocates one number through `scripts/bump_build_number.sh`. The version bump used for a GitHub release updates both values once and records `RELEASE_ALLOCATION.json`; the Release workflow requires that committed allocation and a matching manual allocation ID when manually dispatched. The Public macOS builder requires its own committed `PUBLIC_BUILD_ALLOCATION.json` and refuses a reused output folder.

Both apps use the generated bundle metadata for their About version label. If bundle version metadata is missing, the label now reports `Unknown` instead of the obsolete hard-coded `2.5.0` and build `2` fallbacks.

Run `scripts/run_swift_tests.sh` before allocation. After the allocation is committed, the Public builder must run from a clean `main` checkout whose last commit contains only `BUILD_NUMBER`, `iOSApp/BuildVersion.xcconfig`, and `PUBLIC_BUILD_ALLOCATION.json`. Do not rebuild an allocated number after a failed or interrupted qualification; the number remains consumed. Allocate another build instead.

The Stage 6F.2 reconciliation counted both hosted workflows' builds 104 and 105 as consumed. Photos Library Sort Helper Public build 106 is the first app build from that reconciled floor. The iOS archive lane remains qualified and uses the shared counter; its next archive receives a later build number.

## Public app qualification

On Cernan:

1. Run the versioning and Swift test suites with `scripts/run_swift_tests.sh`. Tests must leave `BUILD_NUMBER` unchanged.
2. Commit and push implementation and documentation. Reconcile the shared counter to the highest previously consumed number, including hosted workflow builds, and commit that floor.
3. Run `scripts/allocate_public_build.sh`; inspect and commit the dedicated allocation commit.
4. Run `scripts/build_public.py`. It snapshots the exact committed source with `git archive`, records commit/tree/archive provenance, builds a universal Release app from that snapshot, and checks the bundle identity, version/build, architectures, Photos entitlement, the generated `AppIcon.icns`, and absence of the redundant macOS SwiftPM resource bundle. It rejects unexpected nested code.
5. Sign with the centralized Developer ID signing service using `Manifests/macos-signing-plan.json`; notarize and staple the app; package a DMG that places the app at its root; notarize and staple the DMG; then run the central verifier against both final artifacts and their Public manifests. Keep the generated candidate manifests and machine-readable evidence together.
6. Retain the final app and DMG with the qualified retention workflow. Submit the app, app manifest, DMG, DMG manifest and required evidence to the registered `photos-sort` publisher entry. Publication may start only after app, DMG, notarization, stapling and full-strict verification pass.
7. Confirm the service's published result and staged-copy evidence. Use its printed `remote-script` command to verify delivery on Jemison. Keep the previous version-numbered Homegrown Apps copy until owner runtime acceptance.

The Homegrown Apps delivery verifier permits its documented FinderInfo behavior only on the outer `.app` bundle. Do not modify the exception or weaken verification if a staged copy fails. The macOS package excludes `Assets.xcassets` from SwiftPM resource processing because it contains only app-icon artwork, which the existing build script compiles into `Contents/Resources/AppIcon.icns`; no macOS source reads `Bundle.module`. The iOS Xcode target keeps its own asset-catalog entry. This avoids shipping an unused nested `.bundle` that iCloud decorates with prohibited FinderInfo.

## GitHub releases

The `CI Tests` workflow runs tests only and never packages or increments a build. The `Release` workflow retains the version-bump trigger and `workflow_dispatch`, but requires a matching committed `RELEASE_ALLOCATION.json`. It reserves the unique `v<version>-build.<number>` tag before packaging, then creates a GitHub release only after the signed, notarized DMG passes its workflow steps. A Public build-number change alone does not trigger this workflow. Do not dispatch it for a Public allocation.

## Stage 6F.2 qualification

See [build 106's retained qualification and delivery failure](MACOS_PUBLIC_2.5.5_106_QUALIFICATION.md) and [Photos Library Sort Helper 2.5.5 build 107](MACOS_PUBLIC_2.5.5_107_QUALIFICATION.md) for the final delivery qualification.
