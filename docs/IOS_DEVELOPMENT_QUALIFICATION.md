# iOS Development Signing and Device Qualification

Date: 2026-12-04 (updated after Cernan signing qualification)
Build category: Internal, for owner-only physical-device qualification.
Status: iOS development signing is qualified in Cernan's graphical session. Direct non-GUI signing remains unavailable; a fixed one-shot Aqua LaunchAgent archive succeeded without Keychain changes. Actual remote initiation from Jemison and owner physical-device acceptance remain open.

## Target and identity review

The existing `PhotosSort` target uses automatic development signing, bundle identifier `com.sidelarklabs.photoslibrarysorthelper.ios`, and development team `5Y9T5WZ4J3` in both Debug and Release. Its Info.plist derives the version and build from the repository's existing `VERSION` and `BUILD_NUMBER` source. The iOS target has no separate custom entitlements file. No bundle identifier, team setting, entitlement, privacy string, or app-data location was changed.

The installed Apple Development identity's displayed common name contains `PV5DE4PFQD`, but its X.509 subject `OU` is `5Y9T5WZ4J3`, matching the project. Apple's [TN3161](https://developer.apple.com/documentation/technotes/tn3161-inside-code-signing-certificates/) specifies that the Team ID is in the certificate subject's `OU`; the common-name suffix was not evidence of a different signing team. The valid identity is present on Cernan and expires in July 2027.

The current Xcode profile store contains an unexpired `iOS Team Provisioning Profile: *` for team `5Y9T5WZ4J3` and application identifier prefix `5Y9T5WZ4J3.*`. It includes the installed Apple Development certificate and six registered device identifiers and expires in December 2027. The earlier “no profile” finding came from inspecting only the legacy provisioning-profile directory; it did not cover Xcode's current `UserData/Provisioning Profiles` directory. The wildcard profile is a development profile, not an App Store or TestFlight profile.

The target's team is therefore the best-supported intended team and should remain unchanged. No certificate was created, revoked, or replaced. No profile or device registration was created, edited, or replaced. The profile's device list could not be matched to the owner's iPhone because no physical iPhone was available to Cernan during this qualification.

## Build-number reconciliation

The repository was at marketing version `2.5.5`, `BUILD_NUMBER` 93, and iOS `CURRENT_PROJECT_VERSION` 93. The `v2.5.5-build.95` release tag pointed to that source state, but its GitHub release contains a macOS universal DMG only; it is not evidence of an iOS build 95.

The successful macOS release workflow explains the discrepancy. On its runner, `scripts/run_swift_tests.sh` incremented the shared counter 93 to 94, then `scripts/build_app.sh` incremented it 94 to 95. The runner used 95 for the macOS package and release tag but did not commit its working-counter changes. Thus 94 and 95 are consumed shared allocations, and the repository floor was reconciled to 95 before this iOS attempt. `scripts/build_ios.sh` then allocated build 96. That attempt failed during CodeSign; build 96 remains consumed. `VERSION` remains `2.5.5`; the next script-driven attempt will allocate 97 unless another counter-consuming workflow runs first. See the [successful release workflow run](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/actions/runs/46931312327) and [Build 95 release](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/releases/tag/v2.5.5-build.95).

## Signing attempt and remaining gate

Build 96 failed during CodeSign with `errSecInternalComponent` and remains consumed. The owner then ran the repository's generic iOS archive command from Cernan Graphical Terminal; it completed without a Keychain prompt and produced build 97:

`~/Development/Validation/Stage6E-PhotosSort-20261204/PhotosSort-iOS-Internal-v2.5.5-build97.xcarchive`

The archive contains `PhotosSort.app`, its embedded development profile, and archive metadata. Its app bundle ID, version, build number, arm64 architecture, Apple Development identity, and Team ID agree. Recursive strict code-signature verification and strict symlink verification pass. The signed `application-identifier`, team entitlement, and `get-task-allow` match the profile; the signing certificate is one of the profile's `DeveloperCertificates`. The profile has six registered devices. The owner iPhone is not connected, so its membership is not yet confirmed.

To test ordinary non-GUI signing after build 97 succeeded, the same archive command was run from the non-GUI agent shell as build 98. Xcode listed the Apple Development identity, then CodeSign failed with `errSecInternalComponent`; build 98 remains consumed. In that shell, `security show-keychain-info` returned “User interaction is not allowed.” This isolates the failure to the non-GUI Keychain/private-key access path rather than a missing signing identity or profile. It does not distinguish a locked/session-bound Keychain from private-key access-control behavior.

The existing GUI-session architecture was then tested with build 99 using a temporary one-shot LaunchAgent in `gui/501`. It ran the existing fixed project build script in Debug for a generic iOS destination, completed unattended, and produced:

`~/Development/Validation/Stage6E-PhotosSort-20261204/PhotosSort-iOS-Internal-v2.5.5-build99.xcarchive`

The temporary LaunchAgent and runner were removed after the result was captured. The existing macOS Developer ID signing service remains unchanged. No certificate, profile, device registration, Keychain import, ACL, search-list, or persistent key-access setting was changed. Build 99 passed recursive strict and strict-symlink verification; its signed certificate matches its embedded profile, Team ID is `5Y9T5WZ4J3`, app ID is `com.sidelarklabs.photoslibrarysorthelper.ios`, version is `2.5.5`, build is `99`, architecture is arm64, and the profile has `get-task-allow=true`. The archive contains one dSYM. The certificate expires 2027-07-12 and the profile expires 2027-12-02.

**Remote qualification boundary:** the build-98 non-GUI result shows ordinary agent-shell builds cannot sign unattended from that security session. The successful build-99 Aqua job proves the existing GUI-session pattern can use the current Apple Development identity and profile without importing the identity into the dedicated Developer ID Keychain or changing persistent access settings. It does not prove that an iOS job can be initiated from Jemison: SSH to Jemison was refused from this qualification environment, and the existing macOS signing client does not accept iOS archive requests. If remote initiation is required, the smallest supported direction is a fixed iOS archive operation on the existing GUI-session queue, constrained to this approved project and fixed build settings. Do not accept arbitrary `xcodebuild` arguments or caller-supplied project code. Qualify its remote request path before relying on it.

The repository counter is now `99`; builds 96 and 98 failed but remain consumed, and builds 97 and 99 produced verified archives. The next script-driven build allocates `100`. Marketing version remains `2.5.5`.

## Owner device installation and test steps

For owner physical-device qualification, use build 99:

1. Connect and unlock the iPhone to Cernan. Accept **Trust This Computer** on the iPhone if prompted. On the iPhone, open **Settings → General → About** and confirm iOS 27 or later. Then list connected devices:

   ```sh
   xcrun devicectl list devices
   ```

2. In Graphical Terminal, replace the placeholder with the `Identifier` shown for the physical iPhone and verify the embedded profile covers it:

   ```sh
   ARCHIVE="$HOME/Development/Validation/Stage6E-PhotosSort-20261204/PhotosSort-iOS-Internal-v2.5.5-build99.xcarchive"
   DEVICE_ID="PASTE_DEVICE_IDENTIFIER_HERE"
   PROFILE="$ARCHIVE/Products/Applications/PhotosSort.app/embedded.mobileprovision"
   /usr/bin/security cms -D -i "$PROFILE" | /usr/bin/python3 -c 'import plistlib,sys; p=plistlib.loads(sys.stdin.buffer.read()); print("COVERED" if sys.argv[1] in p.get("ProvisionedDevices",[]) else "NOT COVERED")' "$DEVICE_ID"
   ```

   Continue only if the output is `COVERED`. If it is `NOT COVERED`, stop; do not enable automatic device registration or change the profile without owner approval.

3. Install the qualified app bundle and launch it:

   ```sh
   xcrun devicectl device install app --device "$DEVICE_ID" \
     "$ARCHIVE/Products/Applications/PhotosSort.app"
   xcrun devicectl device process launch --device "$DEVICE_ID" \
     com.sidelarklabs.photoslibrarysorthelper.ios
   ```

4. Confirm the home screen appears without an unexpected Photos prompt. Tap **Continue Sorting** to exercise the Photos path; choose an access level appropriate to the test, using Limited Access with a few non-sensitive items if preferred. Confirm a small set loads and review navigation remains responsive. Leave any staged decisions uncommitted during qualification; do not tap **Commit All** for this smoke test.

5. Do not delete an existing installation to work around an identity or signature error; that can remove its app-container data. If installation refuses an update, stop and record the exact message for review.

This is an iOS development-signed build. macOS Developer ID signing, notarization, Gatekeeper, and stapling do not apply. The owner must still confirm profile coverage for the physical iPhone, install build 99, and perform runtime acceptance. The [Apple physical-device signing guidance](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) covers development profiles and registered-device setup.
