# Homegrown Apps Automated Publication POC

Date: 2026-12-04
Status: accepted as an investigation; production publication infrastructure is not complete.

## Scope and evidence

The proof of concept used disposable, signed and notarized applications: a simple universal AppKit app and a nested-code app containing a framework, helper, and XPC service. Both source artifacts and their retained Builds copies passed the central Public verification policy, including strict signature verification, notarization-ticket validation, Gatekeeper assessment, and Apple's distribution assessment.

A temporary foreground AppKit publisher used one-time, user-selected folder access and persistent security-scoped bookmarks. It demonstrated marker create/rename/remove, coordinated same-folder replacement, copying to the external Builds volume, stable-name Homegrown Apps replacement, and preservation of the prior app under a rollback name. A sandbox-inheriting helper could write in selected locations and was denied in an unselected sibling. No Full Disk Access, administrator permission, SIP/Gatekeeper change, or signature bypass was used.

| Case | Result | Evidence |
| --- | --- | --- |
| Simple app delivered to Homegrown Apps | Accepted with the approved delivery metadata warning; the original's full strict check still reported outer-bundle `com.apple.FinderInfo`. Recursive signature/resource checks, strict symlinks, identity, architectures, entitlements, Hardened Runtime, timestamp, stapling, Gatekeeper, and Apple distribution assessment passed. Finder launched it directly from Homegrown Apps. | Settled central-verifier result: `accepted_with_delivery_metadata_warning`, exit 0. |
| Nested-code app delivered to Homegrown Apps | Rejected. Metadata inspection found FinderInfo on a nested framework; strict verification also identified it in the nested XPC service. The approved exception was not expanded. | Settled central-verifier result: `failed`, exit 1. |
| Local command initiation | A one-shot `open -n` invocation launched the foreground publisher with saved bookmarks and no new folder prompt. | Transfer/replacement completed locally. |
| Remote-agent initiation | Not qualified. The SSH attempt stopped before login because the destination host key was not trusted. Host-key checks remained enabled and no host key was added. | Cernan-local initiation succeeded; remote initiation did not. |
| Backup coverage | A successful Restic run recorded the centralized Tools source after the verifier and its policy documentation changed. No file-level restore/hash check was performed. The external Builds volume is absent from the current backup source set. | Source-manifest coverage only; external Builds backup gap remains open. |

The publisher copied with coordinated `FileManager` operations, not Finder. The iCloud-managed destination acquired FinderInfo, but the test did not isolate whether File Provider writes, replacement, or later synchronization introduced it. Finder copying was not tested. The nested fixture's final settled copy was rejected; no false acceptance was observed.

The transfer marker `PUBLISH_JOB_SUCCEEDED` meant only that copy/replacement completed. Verification ran separately, the publisher did not integrate the central verifier, and its report was not a durable per-request queue. The POC therefore proves selected filesystem operations and local command initiation, not unattended end-to-end publication.

## Recommendation

Retain Homegrown Apps as the convenient direct-launch location. Use a small, fixed-purpose foreground GUI publisher with scoped folder bookmarks and a trusted remote trigger on Cernan. Keep requests and results durable per job, report progress and actionable failures, and publish success only after the actual delivered copy passes the approved policy after synchronization settles. Verify and retain the qualified source artifact on the external Builds volume before replacement; preserve the existing app for rollback and restore or retain it if delivery verification fails.

The metadata exception remains limited to the specifically demonstrated outer-bundle FinderInfo case. Full strict verification remains mandatory for source artifacts, staging copies, permanent archives, signing/notarization, and official distribution. Nested FinderInfo, resource forks, modified signed contents, or any other required-check failure must reject the replacement. Do not suppress resource verification or broaden the exception.

Do not add a permanent background service, broad filesystem permissions, or a local-installation architecture as part of this POC. Keep installation from synchronized distribution artifacts as a contingency if future qualification shows that direct launch from Homegrown Apps cannot meet the approved policy.

## Stage 7 mandatory acceptance requirement

Permanent automated application publication is returned to Stage 7 as a **mandatory acceptance requirement**. The POC does not complete or waive that objective. Stage 7 acceptance must demonstrate, using disposable simple and nested-code apps:

1. A remote development agent can initiate a request through Cernan with trusted host identity and no routine owner interaction after initial setup.
2. A qualified artifact is retained on the external Builds volume and fully strictly verified before delivery.
3. The existing Homegrown Apps app is preserved for rollback; replacement uses the stable filename.
4. The settled delivered copy is checked with the approved private-delivery policy. The exact outer-bundle warning is reported explicitly; nested metadata and all other failures reject publication.
5. Per-request progress, success, and failure are durable and clear. Success is reported only after final delivery verification; failure retains or restores the previous app.
6. The implementation uses least-privilege scoped access and leaves SIP, Gatekeeper, and signature verification enabled.

## Carried into Stage 9

- Cross-Mac iCloud synchronization and direct-launch behavior remain unqualified for the publisher. Recheck on Jemison and after macOS updates.
- External Builds backup coverage remains a gap; the current Restic source set does not include that volume, and the POC did not perform a file-level restore.
- Future macOS versions may enforce FinderInfo restrictions differently. Requalify the narrow exception after macOS updates; do not assume the current behavior remains valid.
