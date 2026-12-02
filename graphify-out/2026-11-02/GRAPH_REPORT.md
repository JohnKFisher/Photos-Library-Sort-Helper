# Graph Report - Photos Library Sort Helper  (2026-11-02)

## Corpus Check
- 69 files · ~242,527 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1748 nodes · 5105 edges · 108 communities (85 shown, 21 thin omitted)
- Extraction: 85% EXTRACTED · 15% INFERRED · 0% AMBIGUOUS · INFERRED: 780 edges (avg confidence: 0.81)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ae4c11af`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- ReviewGroup
- Sendable
- PhotoLibraryService
- Bool
- FolderLibraryService
- .requestThumbnail
- ReviewSessionFileStore
- ReviewKeyboardAction
- CodingKeys
- multiplatform-phase-1/README.md
- .ensureAuthorizationForQueueing
- SwiftUI
- CodingKeys
- UITheme
- .init
- CodingKeys
- FolderLibraryService.swift
- Foundation
- PhotosSortCore
- SQLiteReviewStore
- build_app.sh
- ReviewViewModel
- .restartSelectedPreview
- .body
- bump_release_version.sh
- notarize_dmg.sh
- PhotosReviewModel
- String
- ReviewPassProgress
- InspectionPane
- .image
- ReviewWorkspaceView
- ReviewMode
- AlignmentTests
- .presentError
- PendingReviewItem
- View
- ReviewGroupView
- cancel
- .thumbnail
- FolderCommitService
- Photos Library Sort Helper application icon
- Photos Library Sort Helper app icon showing a landscape photo, orange menu badge, and green approval checkmark
- Photos Library Sort Helper app icon showing a landscape photo with orange menu badge and green approval checkmark
- PhotoSortHelper app icon 16x16
- PhotoSortHelper app icon 256x256@2x
- PhotoSortHelper app icon 32x32@2x
- PhotoSortHelper app icon 512x512@2x
- Photos Library Sort Helper app icon with a blue rounded-square background, framed mountain landscape, orange menu badge, and green approval checkmark
- Photos Library Sort Helper app icon with a blue rounded-square background, framed mountain landscape, orange menu badge, and green approval checkmark
- Photos Library Sort Helper app icon with a dark blue rounded-square background, white framed mountain landscape, orange menu badge, and green approval checkmark
- ReviewDecision
- AlbumOption
- .highlightedAssetID
- DestinationRole
- .makePhotoScopePosition
- ReviewMediaMetadata
- PhotosScopeSnapshot
- ScanSettings
- PhotosReviewError
- .thumbnail
- AssetCardView
- ReviewError
- HoverZoomPanel
- Current Implementation Audit
- ClassificationIndicator
- ReviewItem
- PhotoDateRange
- BundleIdentifierDataMigration
- .scheduleSessionSave
- Feasibility and Architecture Proposal
- URL
- ReviewItemSource
- .startScan
- SessionSummarySheet
- Design Concepts and Recommendation
- Phase 2 Implementation Roadmap
- ReviewHUDBar
- ScanBatchCheckpoint
- CodingKeys
- .scan
- .testFolderScanDoesNotPublishFilesAfterAncestorIsReplacedDuringMetadataRead
- .incrementedReleaseVersion
- Decision log
- Unreleased
- .body
- ServiceError
- PhotosAppScreen
- PhotosReviewMode
- ScanBatchingTests
- PlayerItemRequestResult
- Verified Apple capabilities and limits
- Multiplatform Expansion — Phase 1
- AppMetadata
- MigrationError
- NSImage
- Equatable
- Q: Hi. I want an option to scan an album/folder like I do now, but have it auto-stop after coming up with a settable (but default 100) number of groups.
- prepare_version_metadata.sh
- MigrationRecord
- ReviewGroupDecisions
- VideoAssetBox
- EffectiveReviewState
- build_ios.sh
- bump_build_number.sh
- run_swift_tests.sh

## God Nodes (most connected - your core abstractions)
1. `ReviewViewModel` - 318 edges
2. `PhotosReviewModel` - 162 edges
3. `ReviewGroup` - 87 edges
4. `SQLiteReviewStore` - 65 edges
5. `PhotoLibraryService` - 57 edges
6. `FolderLibraryService` - 50 edges
7. `PendingReviewItem` - 50 edges
8. `ReviewItem` - 45 edges
9. `DestinationRole` - 41 edges
10. `ReviewDecision` - 40 edges

## Surprising Connections (you probably didn't know these)
- `.currentGroup` --references--> `ReviewGroupSnapshot`  [INFERRED]
  iOSApp/Sources/PhotosReviewModel.swift → Sources/PhotosSortCore/ReviewDomain.swift
- `PhotosReviewModel` --calls--> `ProgressivePreviewState`  [INFERRED]
  iOSApp/Sources/PhotosReviewModel.swift → Sources/PhotosSortCore/PreviewLoading.swift
- `PhotoAssetThumbnail` --calls--> `ProgressivePreviewState`  [INFERRED]
  iOSApp/Sources/ReviewViews.swift → Sources/PhotosSortCore/PreviewLoading.swift
- `.reviewPassGroupNumber` --references--> `ReviewGroupSnapshot`  [INFERRED]
  iOSApp/Sources/PhotosReviewModel.swift → Sources/PhotosSortCore/ReviewDomain.swift
- `.commitEligibleCount` --references--> `PendingReviewItem`  [INFERRED]
  iOSApp/Sources/PhotosReviewModel.swift → Sources/PhotosSortCore/ReviewDomain.swift

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Local-first safety-oriented review flow** — readme_local_first_conservative_manual_workflow, readme_no_automatic_deletion, status_photos_and_folder_source_modes [INFERRED 0.95]
- **Versioned packaged release artifact flow** — docs_decisions_info_plist_version_source_of_truth, github_workflows_build_workflow, github_workflows_release_workflow, status_build_app_dmg_packaging [EXTRACTED 1.00]

## Communities (108 total, 21 thin omitted)

### Community 0 - "ReviewGroup"
Cohesion: 0.12
Nodes (19): .body, .statusBadge, ReviewGroup, Date, UUID, .discardCountTotalReviewed, .explicitDiscardItemIDs, .explicitKeepItemIDs (+11 more)

### Community 1 - "Sendable"
Cohesion: 0.09
Nodes (35): Sendable, FolderCommitDestination, editQueue, .folderName, keep, manualDeleteQueue, .title, FolderCommitDestinationPaths (+27 more)

### Community 2 - "PhotoLibraryService"
Cohesion: 0.17
Nodes (12): PHCollection, PHCollectionList, AlbumQueueBatchResult, PhotoLibraryService, Date, Int, Int64, PHAsset (+4 more)

### Community 3 - "Bool"
Cohesion: 0.30
Nodes (6): NSView, Coordinator, ReviewKeyboardMonitor, Any, Bool, NSEvent

### Community 4 - "FolderLibraryService"
Cohesion: 0.15
Nodes (13): DateFormatter, dev_t, ino_t, NSWindow, FolderLibraryService, OpenDirectoryIdentity, Bool, FileManager (+5 more)

### Community 5 - ".requestThumbnail"
Cohesion: 0.15
Nodes (20): CGImage, PHCachingImageManager, Result, ImageBox, InspectionRequestState, .isCancelled, LivePhotoBox, PhotoRequestCancellationState (+12 more)

### Community 6 - "ReviewSessionFileStore"
Cohesion: 0.10
Nodes (16): Entry, ReviewSessionFileStore, Bool, Data, FileManager, URL, .reviewSessionFileStore, ScanPreferencesStore (+8 more)

### Community 7 - "ReviewKeyboardAction"
Cohesion: 0.15
Nodes (11): ReviewKeyboardAction, nextGroup, nextItem, previousGroup, previousItem, queueForEdit, toggleKeepDiscard, NSEvent (+3 more)

### Community 8 - "CodingKeys"
Cohesion: 0.07
Nodes (38): KeyedDecodingContainer, CodingKeys, autoplayPreviewVideos, currentGroupID, currentGroupIndex, currentHighlightedAssetID, currentHighlightedItemID, folderRecursiveScan (+30 more)

### Community 9 - "multiplatform-phase-1/README.md"
Cohesion: 0.16
Nodes (11): Project rules router, AGENTS.md source-of-truth pointer, Personal workflow contribution policy, Controls to try, Interactive Prototype Lab, Current project status, Local-first conservative manual workflow, No automatic deletion (+3 more)

### Community 10 - ".ensureAuthorizationForQueueing"
Cohesion: 0.17
Nodes (7): PhotoAuthorizationSupport, Bool, PHAuthorizationStatus, String, PHAuthorizationStatus, .isAuthorized, .body

### Community 11 - "SwiftUI"
Cohesion: 0.13
Nodes (12): App, Scene, AboutView, .body, AppWindowID, about, MainWindowScene, PhotosLibrarySortHelperApp (+4 more)

### Community 12 - "CodingKeys"
Cohesion: 0.12
Nodes (17): CodingKeys, autoplayPreviewVideos, folderRecursiveScan, folderSelection, groupLimit, includeVideos, maxAssetsToScan, maxTimeGapSeconds (+9 more)

### Community 13 - "UITheme"
Cohesion: 0.38
Nodes (4): ColorScheme, Bool, Color, UITheme

### Community 14 - ".init"
Cohesion: 0.33
Nodes (7): AppPaths, FileManager, String, URL, .persistedFolderReviewSessionURL, .persistedReviewSessionURL, .preferredLoadURLs

### Community 15 - "CodingKeys"
Cohesion: 0.18
Nodes (11): CodingKey, CodingKeys, assetIDs, endDate, id, itemIDs, kind, localIdentifier (+3 more)

### Community 16 - "FolderLibraryService.swift"
Cohesion: 0.13
Nodes (15): AVAssetResourceLoader, AVAssetResourceLoaderDelegate, AVAssetResourceLoadingRequest, AVURLAsset, CoreGraphics, ImageIO, NSObject, DescriptorAssetResourceLoader (+7 more)

### Community 17 - "Foundation"
Cohesion: 0.16
Nodes (6): CSQLite, Darwin, Foundation, PackageDescription, PhotosLibrarySortHelper, XCTest

### Community 18 - "PhotosSortCore"
Cohesion: 0.21
Nodes (10): AppKit, AVFoundation, AVKit, Combine, CryptoKit, Dispatch, Photos, PhotosSortCore (+2 more)

### Community 19 - "SQLiteReviewStore"
Cohesion: 0.08
Nodes (30): Error, Set, .groupControls, OpaquePointer, LegacyReviewImport, ReviewGroupSnapshot, ScopePosition, Int (+22 more)

### Community 21 - "ReviewViewModel"
Cohesion: 0.04
Nodes (60): CGPoint, .body, ReviewViewModel, .autoplayPreviewVideos, .canFinalizeBatchWithoutActions, .canInitiateScan, .canOpenFocusedItem, .canOpenSummary (+52 more)

### Community 22 - ".restartSelectedPreview"
Cohesion: 0.08
Nodes (20): .selectedAssetID, .body, RequestID, CancellableMediaRequest, .isActive, ProgressivePreviewState, ReviewPreviewPrefetch, Bool (+12 more)

### Community 23 - ".body"
Cohesion: 0.08
Nodes (19): Commands, NavigationSplitViewVisibility, AppCommands, .body, .body, FolderReviewStateSnapshot, URL, PhotoAccessActionsView (+11 more)

### Community 26 - "PhotosReviewModel"
Cohesion: 0.06
Nodes (32): AnyCancellable, PhotosReviewModel, .canCreateCurrentRoleAlbum, .canDisplayReviewWorkspaceWhileScanning, .currentGroup, .dateFrom, .dateTo, .hasNextGroup (+24 more)

### Community 27 - "String"
Cohesion: 0.09
Nodes (34): Codable, Hashable, Identifiable, AlbumBindingStep, .id, PhotoAlbumChoice, .id, .albumBindingSteps (+26 more)

### Community 28 - "ReviewPassProgress"
Cohesion: 0.10
Nodes (15): .reviewPassGroupNumber, PhotosSortAppUITests, .reviewPassGroupNumber, PhotoCommitReconciliation, ReviewFrontierPosition, Set, ReviewPassProgress, .totalCount (+7 more)

### Community 29 - "InspectionPane"
Cohesion: 0.11
Nodes (24): NSViewRepresentable, AppKitLivePhotoView, InspectionPane, .body, PhotosInspectionRequest, PhotosInspectionWorkspace, .body, AnyObject (+16 more)

### Community 30 - ".image"
Cohesion: 0.13
Nodes (21): LivePhotoMediaView, MediaRequestLatch, MediaValueBox, PhotoKitMediaLoader, SendablePhotoImageManager, AVAsset, CGSize, CheckedContinuation (+13 more)

### Community 31 - "ReviewWorkspaceView"
Cohesion: 0.09
Nodes (23): AVPlayer, PhotoAssetInspector, .isVideo, .body, ReviewWorkspaceView, .compactWorkspace, .comparisonSelectionBar, .decisionControls (+15 more)

### Community 32 - "ReviewMode"
Cohesion: 0.09
Nodes (29): CaseIterable, PhotosSourceMode, album, allPhotos, .id, .title, PhotoSourceMode, album (+21 more)

### Community 33 - "AlignmentTests"
Cohesion: 0.17
Nodes (6): FolderSelection, .displayName, .body, AlignmentTests, UInt64, URL

### Community 34 - ".presentError"
Cohesion: 0.18
Nodes (5): albumUnavailable, PHAssetCollection, Task, Void, .body

### Community 35 - "PendingReviewItem"
Cohesion: 0.11
Nodes (19): .commitEligibleCount, .discardCount, .editCount, .keepCount, .unavailableCount, .unresolvedConflictCount, .body, .discardCountTotal (+11 more)

### Community 36 - "View"
Cohesion: 0.17
Nodes (18): PhotosSortApp, .body, PhotosSortRootView, .body, Scene, AlbumBindingView, CommitSummaryView, .body (+10 more)

### Community 37 - "ReviewGroupView"
Cohesion: 0.13
Nodes (15): DateIntervalFormatter, ScrollViewProxy, PreviewRequest, ReviewGroupView, .activePreviewIsVideo, .cardHeight, .compactThumbnailRail, .groupDateLabel (+7 more)

### Community 38 - "cancel"
Cohesion: 0.11
Nodes (7): AlbumBindingChoice, bind, cancel, create, Data, PHChange, Task

### Community 39 - ".thumbnail"
Cohesion: 0.16
Nodes (14): AnyObject, AVPlayer, CGFloat, CGSize, Double, MainActor, NSString, PHImageContentMode (+6 more)

### Community 40 - "FolderCommitService"
Cohesion: 0.25
Nodes (9): NSError, FolderCommitService, Bool, Int32, Set, String, URL, UUID (+1 more)

### Community 51 - "ReviewDecision"
Cohesion: 0.25
Nodes (7): .body, ReviewPalette, String, ReviewDecision, discard, edit, keep

### Community 52 - "AlbumOption"
Cohesion: 0.18
Nodes (12): AlbumKind, .label, smart, user, AlbumOption, .id, .pickerTitle, .subtitle (+4 more)

### Community 53 - ".highlightedAssetID"
Cohesion: 0.17
Nodes (5): FolderFileIdentity, .hasHighlightInCurrentGroup, .highlightedItem, UInt64, highlightedItemByGroup

### Community 54 - "DestinationRole"
Cohesion: 0.25
Nodes (4): DestinationRole, edit, fullySorted, manualDelete

### Community 55 - ".makePhotoScopePosition"
Cohesion: 0.17
Nodes (5): .currentGroup, .groups, Int, UUID, .body

### Community 56 - "ReviewMediaMetadata"
Cohesion: 0.24
Nodes (5): ReviewMediaMetadata, Bool, TimeInterval, TemporalGrouping, TemporalGroupingCoreTests

### Community 57 - "PhotosScopeSnapshot"
Cohesion: 0.24
Nodes (7): PhotosScopeSnapshot, Bool, Date, Int, .completedScope, .emptyScope, .reviewHeader

### Community 58 - "ScanSettings"
Cohesion: 0.29
Nodes (5): Float, ScanSettings, .validatedGroupLimit, TimeInterval, String

### Community 59 - "PhotosReviewError"
Cohesion: 0.14
Nodes (14): PhotosReviewError, .errorDescription, fullAccessRequired, photoChangeFailed, sourceAlbumUnavailable, LocalizedError, StoreError, copyVerificationFailed (+6 more)

### Community 60 - ".thumbnail"
Cohesion: 0.22
Nodes (8): .currentGroupIndex, CGSize, Double, MainActor, NSString, PHImageRequestOptionsDeliveryMode, UIImage, .previewPixelCount

### Community 61 - "AssetCardView"
Cohesion: 0.16
Nodes (13): AssetCardView, .mediaBadgeStrip, PhotoClassificationIndicator, .body, .fill, .symbol, .tint, Bool (+5 more)

### Community 62 - "ReviewError"
Cohesion: 0.14
Nodes (14): ReviewError, albumNotFound, emptySourceFolder, .errorDescription, missingAlbumSelection, missingSourceFolder, noReviewedItemsToCommit, photoAccessDenied (+6 more)

### Community 63 - "HoverZoomPanel"
Cohesion: 0.21
Nodes (10): AVPlayerView, AppKitVideoPlayerView, HoverZoomPanel, .body, .mediaBadgeStrip, .statusBadge, AVPlayer, Context (+2 more)

### Community 64 - "Current Implementation Audit"
Cohesion: 0.15
Nodes (12): Current Implementation Audit, Destination albums do not currently mean “already sorted”, Documentation drift, Findings that change the starting assumptions, Group completion and skip behavior differ from the new workflow, Mac-only behavior and current architecture, Persistence and recovery, PhotoKit access and media preparation (+4 more)

### Community 65 - "ClassificationIndicator"
Cohesion: 0.26
Nodes (7): ClassificationIndicator, .borderStyle, .fillColor, .body, .selectedPhotoPanel, Color, StrokeStyle

### Community 66 - "ReviewItem"
Cohesion: 0.15
Nodes (11): FolderScanListing, Int, ReviewItem, .absolutePath, .isVideo, .photoLocalIdentifier, .preferredDate, .relativePath (+3 more)

### Community 67 - "PhotoDateRange"
Cohesion: 0.23
Nodes (6): Calendar, .normalizedDateRange, PhotoDateRange, Bool, Date, PhotoDateRangeTests

### Community 68 - "BundleIdentifierDataMigration"
Cohesion: 0.35
Nodes (3): BundleIdentifierDataMigration, symbolicLinkInSource, BundleIdentifierDataMigrationTests

### Community 70 - "Feasibility and Architecture Proposal"
Cohesion: 0.18
Nodes (10): Build and distribution structure, Commit protocol and recovery, Destination album identity and recovery, Feasibility and Architecture Proposal, Independent architecture review, Pending queue and stored decisions, Persistence format decision, Proposed component boundaries (+2 more)

### Community 71 - "URL"
Cohesion: 0.31
Nodes (6): copiedFilesDidNotMatch, Bool, FileManager, Set, String, URL

### Community 72 - "ReviewItemSource"
Cohesion: 0.20
Nodes (8): Kind, file, photoAsset, ReviewItemSource, file, photoAsset, Decoder, Encoder

### Community 74 - "SessionSummarySheet"
Cohesion: 0.35
Nodes (5): SessionSummarySheet, .canQueue, .folderSummary, .photosSummary, Color

### Community 75 - "Design Concepts and Recommendation"
Cohesion: 0.20
Nodes (9): 1. Balanced Workbench, 2. Review Console, 3. Photo-First Triage, Accessibility and safety notes, Design Concepts and Recommendation, Prototype walkthrough, Recommendation, Task and platform comparison (+1 more)

### Community 76 - "Phase 2 Implementation Roadmap"
Cohesion: 0.20
Nodes (10): 0. Owner approval and behavior baseline, 1. Extract the shared domain and test its invariants, 2. Add local queue persistence and safe migration, 3. Implement album binding, reconciliation, and commit journal, 4. Build the progressive metadata index and media loading, 5. Integrate the Mac experience, 6. Build the universal iPhone/iPad app, 7. Hardening and distribution readiness (+2 more)

### Community 77 - "ReviewHUDBar"
Cohesion: 0.31
Nodes (9): ReviewHUDBar, .body, .discardFraction, .estimatedDiscardText, .keepFraction, .metricRow, CGFloat, Int (+1 more)

### Community 78 - "ScanBatchCheckpoint"
Cohesion: 0.29
Nodes (5): ScanBatchCheckpoint, ScanBatcher, Bool, Decoder, Int

### Community 79 - "CodingKeys"
Cohesion: 0.20
Nodes (10): CodingKeys, batchNumber, frozenItems, groupingFingerprint, hasMore, pendingGroups, readyForNextBatch, remainingItemIDs (+2 more)

### Community 80 - ".scan"
Cohesion: 0.24
Nodes (6): SimilarityScanner, Bool, MainActor, Set, String, UUID

### Community 81 - ".testFolderScanDoesNotPublishFilesAfterAncestorIsReplacedDuringMetadataRead"
Cohesion: 0.33
Nodes (4): FolderScanTestGate, CheckedContinuation, Never, Void

### Community 82 - ".incrementedReleaseVersion"
Cohesion: 0.25
Nodes (3): ReleaseVersioning, Any, String

### Community 83 - "Decision log"
Cohesion: 0.32
Nodes (8): Decision log, Developer ID signing notarization and stapling, Discard-first and Keep-first review modes, Resources/Info.plist version source of truth, Build GitHub Actions workflow, Release GitHub Actions workflow, Standalone app and DMG packaging, Public distribution readiness is partial

### Community 84 - "Unreleased"
Cohesion: 0.25
Nodes (7): Added, Changed, Fixed, Internal / Maintenance, Reliability / Data Safety, Unreleased, Working Changelog

### Community 85 - ".body"
Cohesion: 0.29
Nodes (3): .body, .body, .body

### Community 87 - "ServiceError"
Cohesion: 0.25
Nodes (8): ServiceError, albumCreationFailed, albumFetchFailed, albumMutationFailed, ambiguousDestinationAlbum, assetNotFound, .errorDescription, missingDestinationAlbum

### Community 88 - "PhotosAppScreen"
Cohesion: 0.29
Nodes (7): PhotosAppScreen, albumBinding, conflicts, home, pending, pendingReview, review

### Community 89 - "PhotosReviewMode"
Cohesion: 0.29
Nodes (7): PhotosReviewMode, .defaultDecision, discardFirst, .id, keepFirst, .shortDefault, .title

### Community 90 - "ScanBatchingTests"
Cohesion: 0.48
Nodes (3): ScanBatchingTests, String, TimeInterval

### Community 91 - "PlayerItemRequestResult"
Cohesion: 0.40
Nodes (5): AVPlayerItem, PlayerItemBox, PlayerItemRequestResult, success, unavailable

### Community 92 - "Verified Apple capabilities and limits"
Cohesion: 0.33
Nodes (6): Cross-device IDs and membership, Keywords: present, but not a Phase 2 baseline, Native media and comparison, PhotoKit permissions and albums, Progressive scan and iCloud media, Verified Apple capabilities and limits

### Community 93 - "Multiplatform Expansion — Phase 1"
Cohesion: 0.33
Nodes (6): Evidence and limits, Multiplatform Expansion — Phase 1, Owner decisions (2026-10-29), Prototype boundary, Required source correction for Phase 2, Start here

### Community 94 - "AppMetadata"
Cohesion: 0.33
Nodes (5): AppMetadata, .build, .releaseLabel, .version, String

### Community 95 - "MigrationError"
Cohesion: 0.33
Nodes (6): MigrationError, destinationAlreadyContainsData, .errorDescription, invalidMigrationMarker, orphanedSQLiteSidecar, sourceAppStillRunning

### Community 96 - "NSImage"
Cohesion: 0.47
Nodes (3): CGFloat, NSImage, .previewPixelCount

### Community 97 - "Equatable"
Cohesion: 0.40
Nodes (5): Equatable, Outcome, alreadyMigrated, migrated, noSourceData

### Community 98 - "Q: Hi. I want an option to scan an album/folder like I do now, but have it auto-stop after coming up with a settable (but default 100) number of groups."
Cohesion: 0.40
Nodes (4): Answer, Outcome, Q: Hi. I want an option to scan an album/folder like I do now, but have it auto-stop after coming up with a settable (but default 100) number of groups., Source Nodes

### Community 100 - "MigrationRecord"
Cohesion: 0.67
Nodes (3): MigrationRecord, Date, Int

### Community 103 - "EffectiveReviewState"
Cohesion: 0.67
Nodes (3): EffectiveReviewState, discard, keep

## Knowledge Gaps
- **359 isolated node(s):** `PackageDescription`, `.body`, `about`, `.version`, `.build` (+354 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 482 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **21 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ReviewViewModel` connect `ReviewViewModel` to `ReviewGroup`, `Sendable`, `PhotoLibraryService`, `FolderLibraryService`, `ReviewSessionFileStore`, `.ensureAuthorizationForQueueing`, `SwiftUI`, `.init`, `FolderLibraryService.swift`, `PhotosSortCore`, `SQLiteReviewStore`, `.restartSelectedPreview`, `.body`, `PhotosReviewModel`, `ReviewPassProgress`, `InspectionPane`, `ReviewMode`, `AlignmentTests`, `PendingReviewItem`, `ReviewGroupView`, `cancel`, `.thumbnail`, `FolderCommitService`, `AlbumOption`, `.highlightedAssetID`, `DestinationRole`, `.makePhotoScopePosition`, `ScanSettings`, `AssetCardView`, `ReviewItem`, `PhotoDateRange`, `.scheduleSessionSave`, `.startScan`, `SessionSummarySheet`, `ScanBatchCheckpoint`, `.scan`, `.restoreReviewSessionIfAvailable`, `NSImage`, `ReviewGroupDecisions`, `EffectiveReviewState`?**
  _High betweenness centrality (0.340) - this node is a cross-community bridge._
- **Why does `PhotosReviewModel` connect `PhotosReviewModel` to `FolderLibraryService.swift`, `PhotosSortCore`, `SQLiteReviewStore`, `.restartSelectedPreview`, `String`, `ReviewPassProgress`, `ReviewWorkspaceView`, `ReviewMode`, `.presentError`, `PendingReviewItem`, `View`, `ReviewDecision`, `DestinationRole`, `PhotosScopeSnapshot`, `.thumbnail`, `ClassificationIndicator`, `PhotoDateRange`, `.body`, `PhotosAppScreen`, `PhotosReviewMode`?**
  _High betweenness centrality (0.135) - this node is a cross-community bridge._
- **Why does `SQLiteReviewStore` connect `SQLiteReviewStore` to `Sendable`, `AlignmentTests`, `BundleIdentifierDataMigration`, `.init`, `ReviewViewModel`, `.body`, `PhotosReviewModel`?**
  _High betweenness centrality (0.052) - this node is a cross-community bridge._
- **Are the 9 inferred relationships involving `ReviewViewModel` (e.g. with `PhotosLibrarySortHelperApp` and `FolderCommitService`) actually correct?**
  _`ReviewViewModel` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Are the 9 inferred relationships involving `PhotosReviewModel` (e.g. with `ProgressivePreviewState` and `ReviewPassProgress`) actually correct?**
  _`PhotosReviewModel` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Are the 20 inferred relationships involving `ReviewGroup` (e.g. with `.captureFolderReviewStateForRescan()` and `.currentGroup`) actually correct?**
  _`ReviewGroup` has 20 INFERRED edges - model-reasoned connections that need verification._
- **What connects `PackageDescription`, `.body`, `about` to the rest of the system?**
  _359 weakly-connected nodes found - possible documentation gaps or missing edges._