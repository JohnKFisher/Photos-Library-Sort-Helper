# iOS Development Signing and Device Qualification

Date: 2026-12-04
Build category: Internal, for owner-only physical-device qualification.
Status: signing is blocked at Keychain use; no qualified iOS artifact was produced.

## Target and identity review

The existing `PhotosSort` target uses automatic development signing, bundle identifier `com.sidelarklabs.photoslibrarysorthelper.ios`, and development team `5Y9T5WZ4J3` in both Debug and Release. Its Info.plist derives the version and build from the repository's existing `VERSION` and `BUILD_NUMBER` source. The iOS target has no separate custom entitlements file. No bundle identifier, team setting, entitlement, privacy string, or app-data location was changed.

The installed Apple Development identity's displayed common name contains `PV5DE4PFQD`, but its X.509 subject `OU` is `5Y9T5WZ4J3`, matching the project. Apple's [TN3161](https://developer.apple.com/documentation/technotes/tn3161-inside-code-signing-certificates/) specifies that the Team ID is in the certificate subject's `OU`; the common-name suffix was not evidence of a different signing team. The valid identity is present on Cernan and expires in July 2027.

The current Xcode profile store contains an unexpired `iOS Team Provisioning Profile: *` for team `5Y9T5WZ4J3` and application identifier prefix `5Y9T5WZ4J3.*`. It includes the installed Apple Development certificate and six registered device identifiers and expires in December 2027. The earlier “no profile” finding came from inspecting only the legacy provisioning-profile directory; it did not cover Xcode's current `UserData/Provisioning Profiles` directory. The wildcard profile is a development profile, not an App Store or TestFlight profile.

The target's team is therefore the best-supported intended team and should remain unchanged. No certificate was created, revoked, or replaced. No profile or device registration was created, edited, or replaced. The profile's device list could not be matched to the owner's iPhone because no physical iPhone was available to Cernan during this qualification.

## Build-number reconciliation

The repository was at marketing version `2.5.5`, `BUILD_NUMBER` 93, and iOS `CURRENT_PROJECT_VERSION` 93. The `v2.5.5-build.95` release tag pointed to that source state, but its GitHub release contains a macOS universal DMG only; it is not evidence of an iOS build 95.

The successful macOS release workflow explains the discrepancy. On its runner, `scripts/run_swift_tests.sh` incremented the shared counter 93 to 94, then `scripts/build_app.sh` incremented it 94 to 95. The runner used 95 for the macOS package and release tag but did not commit its working-counter changes. Thus 94 and 95 are consumed shared allocations, and the repository floor was reconciled to 95 before this iOS attempt. `scripts/build_ios.sh` then allocated build 96. That attempt failed during CodeSign; build 96 remains consumed. `VERSION` remains `2.5.5`; the next script-driven attempt will allocate 97 unless another counter-consuming workflow runs first. See the [successful release workflow run](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/actions/runs/46931312327) and [Build 95 release](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/releases/tag/v2.5.5-build.95).

## Signing attempt and remaining gate

The build used the installed target team, Apple Development identity, and existing wildcard profile without Xcode provisioning-update or device-registration flags. CodeSign failed with `errSecInternalComponent`. A read-only login-keychain query returned “User interaction is not allowed” in the command-line context. This supports a Keychain interaction/access problem, but does not establish whether the key is locked, its access control is insufficient, or another Keychain issue is responsible.

No keychain ACL, certificate, team, provisioning profile, or device registration was changed to force a successful result. The archive is incomplete and no IPA or installable iOS artifact is available. The remaining Cernan gate is to resolve access to the existing Apple Development private key through an owner-approved, narrowly scoped interactive/key-access path, then retry with the next unused build number. Do not use a broad keychain grant or automatic provisioning-update flags as a workaround.

## Owner device installation and test steps

After a signed device build is available:

1. Connect and unlock the registered iPhone on Cernan and accept the normal trust prompt. Confirm it runs iOS 27 or later, appears in `xcrun devicectl list devices`, and is included in the already-installed development profile. Stop if the profile does not cover it; device registration or profile changes require owner approval.
2. Install the app bundle from the qualified device archive:

   ```sh
   xcrun devicectl device install app --device <device-identifier> \
     "<archive>.xcarchive/Products/Applications/PhotosSort.app"
   ```

   Xcode's [physical-device signing guidance](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) describes development profiles and registered-device setup.

3. Launch Photos Sort from the iPhone. Grant the Photos access level selected for the test, then verify the app opens, loads a small non-sensitive test set, and preserves review state through close/relaunch.
4. Do not delete an existing installation to work around an identity/signature error; that can remove its app-container data. If installation refuses an update, stop and record the exact message for review.

This is an iOS development-signed build. macOS Developer ID signing, notarization, and stapling do not apply. The owner must still complete the physical install and runtime acceptance; the Cernan attempt did not reach that gate.
