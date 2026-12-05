# iOS Development Signing and Device Qualification

Date: 2026-12-04 (Cernan local time)
Build category: Internal, for owner-only physical-device qualification.
Status: Stage 6E signing, service, and physical-device qualifications are complete. Build 99 physical-device acceptance is accepted on the owner's iPhone 18 Pro. The permanent GUI-session archive operation produced and verified build 101 while Cernan's screen was locked; the hardened live service then produced builds 102 and 103. T3 initiation and ordinary SSH initiation from Jemison are qualified. Wireless device installation and physical restart/sleep-wake recovery remain Stage 9 items.

## Target and signing identity

The existing `PhotosSort` target uses automatic development signing, bundle identifier `com.sidelarklabs.photoslibrarysorthelper.ios`, and development team `5Y9T5WZ4J3` in both Debug and Release. Its Info.plist derives version and build from the repository's existing `VERSION` and `BUILD_NUMBER`. The iOS target has no separate custom entitlements file. No bundle identifier, team setting, entitlement, privacy string, or app-data location changed for Stage 6E.

The Apple Development identity's displayed common name contains `PV5DE4PFQD`, but its X.509 subject `OU` is `5Y9T5WZ4J3`, matching the configured project team. Apple's [TN3161](https://developer.apple.com/documentation/technotes/tn3161-inside-code-signing-certificates/) specifies that the Team ID is in the certificate subject's `OU`; the common-name suffix did not indicate another signing team. The certificate SHA-1 is `9274951717B111F438F18F8ADA028F2BF4670D70`; it expires 2027-07-12.

The current Xcode profile store contains the unexpired wildcard `iOS Team Provisioning Profile: *`, UUID `a055964a-6928-4042-b6d8-438f30b5feec`, for team `5Y9T5WZ4J3` and application identifier prefix `5Y9T5WZ4J3.*`. It includes the Apple Development certificate and six registered device identifiers and expires 2027-12-02. The earlier “no profile” finding came from inspecting only the legacy provisioning-profile directory, not Xcode's current `UserData/Provisioning Profiles` directory. The profile is for development device installs, not App Store or TestFlight distribution. The owner confirmed the profile covers the iPhone 18 Pro during build 99 acceptance.

No certificate was created, revoked, or replaced. No profile or device registration was created, edited, or replaced. No Keychain item, ACL, search list, or persistent access setting changed. The dedicated Developer ID signing Keychain is not used for iOS builds.

## Build-number reconciliation

The repository was at version `2.5.5`, `BUILD_NUMBER` 93, and iOS `CURRENT_PROJECT_VERSION` 93. The `v2.5.5-build.95` tag pointed to that source state, but its GitHub release contains a macOS universal DMG only; it is not evidence of an iOS build 95.

The successful macOS release workflow explains the discrepancy. On its runner, `scripts/run_swift_tests.sh` incremented the shared counter 93 to 94, then `scripts/build_app.sh` incremented it 94 to 95. The runner used 95 for the macOS package and release tag but did not commit its working-counter changes. Therefore 94 and 95 are consumed shared allocations, and the repository floor was reconciled to 95 before the iOS attempt. See the [successful release workflow run](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/actions/runs/46931312327) and [Build 95 release](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/releases/tag/v2.5.5-build.95).

## Stage 6F.2 shared counter reconciliation

The Stage 6E record above ended at build 103 and described 104 as the next allocation. Subsequent GitHub Actions history showed two more consumed numbers. On each of the independent hosted runs, the test script incremented its checkout from 103 to 104 and the macOS packaging script incremented it again to 105. Both runs therefore used 104 and 105; neither runner committed those temporary changes. The Release run created `v2.5.5-build.105`. See [Build workflow run 47477521197](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/actions/runs/47477521197), [Release workflow run 47477521202](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/actions/runs/47477521202), and [the v2.5.5 build 105 release](https://github.com/JohnKFisher/Photos-Library-Sort-Helper/releases/tag/v2.5.5-build.105).

Builds 104 and 105 are treated as consumed even though duplicate hosted runs used the same two values. The repository floor was reconciled to 105; Public macOS build 106 was then consumed by the first delivery attempt. Its notarized app and DMG passed Public verification, but the Homegrown policy correctly rejected nested FinderInfo added to its SwiftPM resource bundle. Build 106 remains retained as evidence. The packaging correction passed with Public build 107; a later iOS archive will allocate 108 or higher. No iOS archive was required for this macOS-only packaging correction.

To prevent another duplicate allocation, `scripts/run_swift_tests.sh` no longer increments; local and hosted tests leave the authoritative counter unchanged. The `CI Tests` workflow runs tests only. App packaging and the iOS archive each allocate once, under a common same-checkout lock. The GitHub Release workflow only responds to `VERSION` changes and requires a matching committed `RELEASE_ALLOCATION.json`, so a Public build number push cannot trigger a release. See [macOS Public distribution](MACOS_PUBLIC_DISTRIBUTION.md) for the allocation procedure.

## Historical signing attempts

- Build 96: the first script-driven iOS signing attempt failed during CodeSign with `errSecInternalComponent`; it remains consumed.
- Build 97: the owner ran the generic iOS archive command from Cernan Graphical Terminal. It produced `PhotosSort-iOS-Internal-v2.5.5-build97.xcarchive`, signed by the expected identity and profile.
- Build 98: the same command from a non-GUI agent shell listed the Apple Development identity but failed at CodeSign with `errSecInternalComponent`. `security show-keychain-info` in that shell returned “User interaction is not allowed.” Build 98 remains consumed. This indicates that ordinary non-GUI signing cannot use the identity from that security session; it does not by itself distinguish a locked/session-bound Keychain from private-key access-control behavior.
- Build 99: a temporary one-shot Aqua LaunchAgent ran the existing project build script in Debug for a generic iOS destination without Keychain changes. The archive passed recursive strict and strict-symlink verification. The temporary runner was removed after evidence collection.

## Physical-device acceptance

The owner accepted build 99 on the registered iPhone 18 Pro. Device detection, provisioning coverage, installation, app launch, and runtime testing all passed. This is the physical-device runtime acceptance for Stage 6E.

Builds 101, 102, and 103 change only version/build metadata relative to that acceptance. The app source, bundle ID, entitlements, team, profile, signing identity, configuration, and scheme are unchanged. Another physical-device installation is not required unless a later change materially affects the qualified application. Wireless installation remains unqualified and is a Stage 9 item.

## Permanent GUI-session archive operation

The reusable operation extends the existing serial `com.sidelarklabs.signing-service` queue. It does not add another LaunchAgent and does not modify the separate macOS notarization service. The owner-controlled, mode-0600 registry maps project/lane IDs to the checkout, existing build script, Xcode project and scheme, build category/configuration, physical-device destination, archive action, output root, identity/certificate/team/profile, architectures, exact component entitlements, and time/size bounds. Callers provide only project and lane IDs. Unknown fields, unsafe paths, unsupported categories/actions, simulator destinations, and caller-supplied Xcode arguments are rejected. Each queued job is bound to the registry digest.

The worker executes the project's established build script, verifies exactly one build-counter increment, and publishes to a unique archive path using an exclusive rename. It then checks archive metadata, device platform, architectures, bundle/version/build, dSYMs, recursive full-strict signatures, separate strict-symlink verification, sealed resources, signing certificate and Team ID, component entitlements, the owner-pinned embedded provisioning-profile SHA-256, profile CMS signature/system-trust validation, entitlement grants, certificate membership, registered-device coverage, profile expiry, and expected profile UUID. The current approved profile digest is `8304d3385d41d6fe36f992d2ae5015b2b4db176ab139b18bd39f10de44e1d75e`. No unsigned or alternate-identity fallback is attempted. iOS development archives do not use macOS notarization, Gatekeeper, or stapling.

T3 initiated request `dabb6682-3baa-4112-a3a4-96c0cb5953f5` for build 101. It ran from 21:10:34 to 21:10:45 Cernan local time. `IOConsoleUsers` reported `CGSSessionScreenIsLocked=Yes` before and after the job. After verifier hardening, the same retained archive passed all checks again at 2026-12-05 02:31:35 UTC. The retained archive is:

`~/Development/Validation/Stage6E-PhotosSort-20261204/photos-sort-iOS-Internal-v2.5.5-build101.xcarchive`

Evidence reports version `2.5.5`, build `101`, scheme `PhotosSort`, app ID `com.sidelarklabs.photoslibrarysorthelper.ios`, Apple Development identity `Apple Development: John Fisher (PV5DE4PFQD)`, certificate SHA-1 `9274951717B111F438F18F8ADA028F2BF4670D70`, Team ID `5Y9T5WZ4J3`, arm64, and profile `a055964a-6928-4042-b6d8-438f30b5feec`. The exact owner-pinned profile digest and CMS signature/system trust validate; its certificate membership is correct, it lists six devices, and it expires 2027-12-02. Signed `application-identifier`, team entitlement, and `get-task-allow=true` match policy and are authorized by the profile. Recursive full-strict signature, separate strict-symlink, device-platform, resource-seal, and dSYM checks passed. Archive size is 11,449,440 bytes.

After the final hardening was loaded into the existing signing LaunchAgent, T3 request `57a1ec0d-1eb0-4584-9fc0-00fe406d0ee0` built and retained version 2.5.5 build 102. It ran from 02:44:15 to 02:44:26 UTC on 2026-12-05, allocated 102 from 101, and passed the current service verifier. Its archive is:

`~/Development/Validation/Stage6E-PhotosSort-20261204/photos-sort-iOS-Internal-v2.5.5-build102.xcarchive`

Build 102 again confirms the Apple Development identity/certificate, team, profile SHA-256 and CMS/system trust, entitlement grants, registered-device coverage, recursive full-strict signature, strict symlinks, arm64 device platform, sealed resources, and dSYM. The app source, bundle identifier, signing settings, entitlements, scheme, and configuration remain unchanged from accepted build 99, so no device reinstall was needed.

Jemison initiated the next request through ordinary SSH on 2026-12-04 local time using the approved CLI and `photos-sort internal` configuration. Request `517a6ebd-a6ae-4d7d-9621-a1f095b8ca4f` allocated build 103 from 102 and completed successfully. The retained archive is:

`~/Development/Validation/Stage6E-PhotosSort-20261204/photos-sort-iOS-Internal-v2.5.5-build103.xcarchive`

The service record confirms version `2.5.5`, build `103`, bundle ID `com.sidelarklabs.photoslibrarysorthelper.ios`, arm64, Apple Development identity `Apple Development: John Fisher (PV5DE4PFQD)`, certificate SHA-1 `9274951717B111F438F18F8ADA028F2BF4670D70`, and Team ID `5Y9T5WZ4J3`. The approved profile UUID is `a055964a-6928-4042-b6d8-438f30b5feec`; its pinned digest, CMS/system trust, certificate membership, entitlement grants, and six-device coverage passed. Recursive strict signature, strict-symlink, signed-resource, and archive verification passed. The archive's app signature also independently verified on disk, and its embedded entitlements match the expected app identifier and team. No reinstallation was needed because the app and signing configuration are unchanged from build 99.

The first permanent-service request allocated build 100 but omitted Xcode's explicit `archive` action. The script returned success without producing an `.xcarchive`, so the service correctly withheld publication. Build 100 remains consumed. The fixed lane passes the explicit `archive` action; builds 101, 102, and 103 succeeded. The repository counter is `103`; the next script-driven build allocates `104`. Marketing version remains `2.5.5`.

### Remote initiation boundary

T3 submission was qualified by build 101. Cross-Mac ordinary SSH initiation is now qualified by the successful build 103 request from Jemison:

```sh
ssh cernan '$HOME/Development/Tools/sidelark-signing/bin/sidelark-sign archive-ios photos-sort internal'
```

The request used the fixed-purpose project and lane IDs; no arbitrary command or caller-provided `xcodebuild` arguments were accepted. It completed and retained the verified archive without a GUI prompt on Jemison.

### Backup and remaining boundaries

The centralized implementation, tests, registry, and operating documentation live under `~/Development/Tools/sidelark-signing`, which is within the `~/Development/Tools` source included in Cernan's Restic backup; this central Tools directory has no Git remote. The successful snapshot `aeddd597` was created at 2026-12-04 22:39:27 local time (30.699 GiB); the wrapper recorded exit code 0 at 22:40:03 and `backup.log` ended with `BACKUP SUCCESSFUL`. The recorded Restic source list includes both `~/Development/Tools` and `~/Development/Projects`. This confirms source-manifest backup coverage, not a file-level restore/hash check. The snapshot predates build 103 and this documentation closeout. Archives written under `~/Development/Validation` are not in the current Restic source list; archive-artifact backup coverage remains a Stage 9 consideration. Service restart recovery is implemented; physical restart and sleep/wake qualification remain Stage 9 items.

For the latest backup result, inspect `~/Library/Logs/SidelarkBackup/last-result.txt`; detailed Restic output is in `~/Library/Logs/SidelarkBackup/backup.log`, with standard error in `~/Library/Logs/SidelarkBackup/errors.log`.

## Install a signed build on a connected iPhone

The owner already completed this procedure with build 99. For a later owner-approved wired install:

1. Connect and unlock the iPhone to Cernan. Accept **Trust This Computer** if prompted. If requested, enable Developer Mode and restart the iPhone as directed. Use `xcrun devicectl list devices` and copy only the physical iPhone's UDID/`Identifier` value; omit a literal `(UDID)` annotation and do not use its ECID or another CoreDevice identifier.
2. Set `ARCHIVE` to the verified path from `sidelark-sign status REQUEST-ID`, then verify provisioning coverage before installing:

   ```sh
   (
     set -o pipefail
     ARCHIVE="$HOME/Development/Validation/Stage6E-PhotosSort-20261204/photos-sort-iOS-Internal-v2.5.5-build103.xcarchive"
     DEVICE_ID="PASTE_PHYSICAL_IPHONE_UDID_HERE"
     APP="$ARCHIVE/Products/Applications/PhotosSort.app"
     PROFILE="$APP/embedded.mobileprovision"
     /usr/bin/security cms -D -i "$PROFILE" | /usr/bin/python3 -c 'import plistlib,sys; p=plistlib.loads(sys.stdin.buffer.read()); ok=sys.argv[1] in p.get("ProvisionedDevices",[]); print("COVERED" if ok else "NOT COVERED"); sys.exit(0 if ok else 1)' "$DEVICE_ID" || { echo "Device is not covered by the embedded profile; stopping." >&2; exit 1; }
     xcrun devicectl device install app --device "$DEVICE_ID" "$APP" || exit $?
     xcrun devicectl device process launch --device "$DEVICE_ID" com.sidelarklabs.photoslibrarysorthelper.ios
   )
   ```

   The guarded subshell stops before installation unless the profile covers the physical device and leaves the interactive Terminal open. If coverage fails, stop and do not enable automatic registration or change the profile without approval.

3. The guarded snippet installs and launches the app. Confirm the app opens. Repeat full runtime acceptance only after a material app change; build 99's accepted runtime remains valid for metadata-only builds 101 through 103.

4. During a smoke test, avoid **Commit All**. Do not delete an existing installation to work around a signing error because that can remove its app-container data.

For the archive command, onboarding projects, diagnostics, restart recovery, and maintenance, see the [central signing-service guide](../../../Tools/sidelark-signing/README.md). The [Apple physical-device signing guidance](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices) covers development profiles and registered-device setup.
