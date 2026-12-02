# Graph Report - Photos Library Sort Helper  (2026-11-02)

## Corpus Check
- 90 files · ~79,703 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 12 file(s) not represented in the graph (top: (none) 4, .plist 2, .command 1)

## Summary
- 1804 nodes · 5037 edges · 95 communities (60 shown, 35 thin omitted)
- Extraction: 85% EXTRACTED · 15% INFERRED · 0% AMBIGUOUS · INFERRED: 777 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ae4c11af`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Photos Library Access
- SQLite Review Persistence
- Folder Scanning and Metadata
- Scan Session Coordination
- Media Inspection and Loading
- macOS Review Coordinator
- Review and Commit Models
- iOS Photos Review Coordinator
- Cancellable Preview Loading
- Review State and Classification UI
- Saved Session Serialization
- iOS Item Classification Views
- Scan Preference Serialization
- macOS Release Workflow
- macOS Review Workspace
- Bundle Identity Migration
- Shared Review Persistence Domain
- Review Source and Mode Models
- Review Session Interaction State
- iOS Scope Scan and Commit
- Focused Item Navigation
- Photo Authorization and Restoration
- Scan Preference Storage
- CI Build Workflow
- iOS Review Workspace
- Pending Review Queue
- Review Pass Progress
- Source and Mode Transitions
- Review Session Recovery
- macOS Photo Preview Loading
- macOS Windows and Settings
- Swift Package Test Dependencies
- Application Support Paths
- Folder Commit Safety
- Photos Album Binding
- Review Decision Resolution
- Temporal Media Grouping
- iOS Photo Inspector
- Folder Commit Safety Tests
- Keyboard Review Actions
- Review Workflow Integration Tests
- Product Principles and Status
- Review Group Presentation
- macOS Keyboard Event Bridge
- Review HUD Navigation
- Media Card Classification
- Review Error Definitions
- Sidebar and Photo Permissions
- Multiplatform Architecture Audit
- Interface Theme Tokens
- Photos Scope Workflow
- Review Summary Presentation
- Multiplatform Architecture Proposal
- iOS Thumbnail Cache
- Photo Date Range Filtering
- iOS Screen State Tests
- UX Concept Comparison
- Multiplatform Delivery Roadmap
- Photo Authorization Guidance
- macOS Video Player Bridge
- Release Versioning
- Review Decision Origins
- Release Distribution Decisions
- Working Change Log
- iOS UI and Persistence Tests
- Review Item Source Model
- iOS Queue and Conflict Controls
- Hover Preview Panel
- Folder Scan Race Tests
- Apple Capability Feasibility
- Multiplatform Phase One Overview
- iOS App Entry and Scene
- App Build Metadata
- Historical Feature Request
- Similarity Grouping
- macOS App Build Script
- iOS Version Metadata Preparation
- Effective Review Disposition
- iOS Build Script
- Build Number Update Script
- Release Version Update Script
- DMG Notarization Script
- Swift Test Runner Script
- 128pt Retina App Icon
- 128pt App Icon
- 16pt Retina App Icon
- 16pt App Icon
- 256pt Retina App Icon
- 32pt Retina App Icon
- 512pt Retina App Icon
- 256pt App Icon
- 32pt App Icon
- 512pt App Icon

## God Nodes (most connected - your core abstractions)
1. `ReviewViewModel` - 316 edges
2. `PhotosReviewModel` - 161 edges
3. `ReviewGroup` - 80 edges
4. `PhotoLibraryService` - 56 edges
5. `SQLiteReviewStore` - 54 edges
6. `FolderLibraryService` - 51 edges
7. `PendingReviewItem` - 48 edges
8. `ReviewItem` - 45 edges
9. `DestinationRole` - 41 edges
10. `ReviewGroupView` - 39 edges

## Surprising Connections (you probably didn't know these)
- `Release GitHub Actions workflow` --references--> `Public distribution readiness is partial`  [INFERRED]
  .github/workflows/release.yml → docs/WHERE_WE_STAND.md
- `.currentGroup` --references--> `ReviewGroupSnapshot`  [INFERRED]
  iOSApp/Sources/PhotosReviewModel.swift → Sources/PhotosSortCore/ReviewDomain.swift
- `Release GitHub Actions workflow` --implements--> `Developer ID signing notarization and stapling`  [EXTRACTED]
  .github/workflows/release.yml → docs/DECISIONS.md
- `Release GitHub Actions workflow` --implements--> `Resources/Info.plist version source of truth`  [EXTRACTED]
  .github/workflows/release.yml → docs/DECISIONS.md
- `PhotoAssetThumbnail` --calls--> `ProgressivePreviewState`  [INFERRED]
  iOSApp/Sources/ReviewViews.swift → Sources/PhotosSortCore/PreviewLoading.swift

## Import Cycles
- None detected.

## Hyperedges (group relationships)
- **Versioned packaged release artifact flow** — docs_decisions_info_plist_version_source_of_truth, github_workflows_build_workflow, github_workflows_release_workflow, status_build_app_dmg_packaging [EXTRACTED 1.00]
- **Local-first safety-oriented review flow** — readme_local_first_conservative_manual_workflow, readme_no_automatic_deletion, status_photos_and_folder_source_modes [INFERRED 0.95]

## Communities (95 total, 35 thin omitted)

### Community 0 - "Photos Library Access"
Cohesion: 0.05
Nodes (27): AlbumQueueBatchResult, ImageBox, InspectionRequestState, .isCancelled, LivePhotoBox, PhotoLibraryService, PhotoRequestCancellationState, .isCancelled (+19 more)

### Community 1 - "SQLite Review Persistence"
Cohesion: 0.09
Nodes (10): SQLiteReviewStore, SQLiteReviewStoreError, .errorDescription, invalidDatabaseSnapshot, migrationValidationFailed, noPendingItems, open, sqlite (+2 more)

### Community 2 - "Folder Scanning and Metadata"
Cohesion: 0.06
Nodes (17): CoreGraphics, ImageIO, DescriptorAssetResourceLoader, FolderLibraryService, FolderScanListing, FolderVideoPreviewLease, OpenDirectoryIdentity, ReviewItem (+9 more)

### Community 3 - "Scan Session Coordination"
Cohesion: 0.06
Nodes (18): ScanResult, ScanSettings, .validatedGroupLimit, StoreError, copyVerificationFailed, .errorDescription, invalidFolderSession, FolderReviewStateSnapshot (+10 more)

### Community 4 - "Media Inspection and Loading"
Cohesion: 0.06
Nodes (17): AVKit, LivePhotoMediaView, MediaRequestLatch, MediaValueBox, PhotoKitMediaLoader, SendablePhotoImageManager, .body, PhotosUI (+9 more)

### Community 5 - "macOS Review Coordinator"
Cohesion: 0.04
Nodes (49): ReviewViewModel, .autoplayPreviewVideos, .canInitiateScan, .canOpenFocusedItem, .canOpenSummary, .canRevealHighlightedItemInFinder, .canRevealQueueDestinations, .canRevealSourceFolder (+41 more)

### Community 6 - "Review and Commit Models"
Cohesion: 0.08
Nodes (40): AlbumKind, .label, smart, user, AlbumOption, .id, .pickerTitle, .subtitle (+32 more)

### Community 7 - "iOS Photos Review Coordinator"
Cohesion: 0.05
Nodes (22): PhotosReviewModel, .canCreateCurrentRoleAlbum, .canDisplayReviewWorkspaceWhileScanning, .currentGroup, .currentGroupIndex, .dateFrom, .dateTo, .hasNextGroup (+14 more)

### Community 8 - "Cancellable Preview Loading"
Cohesion: 0.09
Nodes (9): .selectedAssetID, .body, CancellableMediaRequest, .isActive, ProgressivePreviewState, ReviewPreviewPrefetch, CancelledRequestIDs, .all (+1 more)

### Community 9 - "Review State and Classification UI"
Cohesion: 0.11
Nodes (13): .body, .statusBadge, AlbumBindingChoice, bind, cancel, create, .discardCountTotalReviewed, .explicitDiscardItemIDs (+5 more)

### Community 10 - "Saved Session Serialization"
Cohesion: 0.07
Nodes (28): CodingKeys, autoplayPreviewVideos, currentGroupID, currentGroupIndex, currentHighlightedAssetID, currentHighlightedItemID, folderRecursiveScan, folderSelection (+20 more)

### Community 11 - "iOS Item Classification Views"
Cohesion: 0.13
Nodes (18): .body, AlbumBindingView, ClassificationIndicator, .body, .borderStyle, .fillColor, CommitSummaryView, .body (+10 more)

### Community 12 - "Scan Preference Serialization"
Cohesion: 0.05
Nodes (37): CodingKeys, assetIDs, endDate, id, itemIDs, kind, localIdentifier, path (+29 more)

### Community 13 - "macOS Release Workflow"
Cohesion: 0.05
Nodes (37): env, APPLE_APP_SPECIFIC_PASSWORD, APPLE_ID, APPLE_TEAM_ID, BUILD_NUMBER, CODESIGN_IDENTITY, FORCE_JAVASCRIPT_ACTIONS_TO_NODE24, GH_TOKEN (+29 more)

### Community 14 - "macOS Review Workspace"
Cohesion: 0.09
Nodes (11): AppCommands, .body, .body, .folderCommitDestinationRootPath, ReviewInspectorView, .body, RootView, .body (+3 more)

### Community 15 - "Bundle Identity Migration"
Cohesion: 0.12
Nodes (15): BundleIdentifierDataMigration, MigrationError, copiedFilesDidNotMatch, destinationAlreadyContainsData, .errorDescription, invalidMigrationMarker, orphanedSQLiteSidecar, sourceAppStillRunning (+7 more)

### Community 16 - "Shared Review Persistence Domain"
Cohesion: 0.13
Nodes (20): .groupControls, CommitAttempt, CommitItemIntent, .id, CommitItemOutcome, conflict, retryable, unavailable (+12 more)

### Community 17 - "Review Source and Mode Models"
Cohesion: 0.07
Nodes (28): PhotosReviewMode, .defaultDecision, discardFirst, .id, keepFirst, .shortDefault, .title, PhotosSourceMode (+20 more)

### Community 18 - "Review Session Interaction State"
Cohesion: 0.18
Nodes (6): ReviewGroup, .currentGroup, .groups, .reviewedGroupCount, .totalAssetCountInBatch, reviewDecisionsByGroup

### Community 19 - "iOS Scope Scan and Commit"
Cohesion: 0.15
Nodes (6): PhotosReviewError, albumUnavailable, .errorDescription, fullAccessRequired, photoChangeFailed, sourceAlbumUnavailable

### Community 20 - "Focused Item Navigation"
Cohesion: 0.10
Nodes (4): .hasHighlightInCurrentGroup, .highlightedItem, .body, highlightedItemByGroup

### Community 22 - "Scan Preference Storage"
Cohesion: 0.15
Nodes (3): ScanPreferencesStore, .fileURL, StoredScanPreferences

### Community 23 - "CI Build Workflow"
Cohesion: 0.09
Nodes (21): runs-on, steps, env, FORCE_JAVASCRIPT_ACTIONS_TO_NODE24, jobs, build, name, on (+13 more)

### Community 24 - "iOS Review Workspace"
Cohesion: 0.10
Nodes (15): .isVideo, ReviewWorkspaceView, .compactWorkspace, .comparisonSelectionBar, .completedScope, .decisionControls, .emptyScope, .regularWorkspace (+7 more)

### Community 25 - "Pending Review Queue"
Cohesion: 0.12
Nodes (18): .commitEligibleCount, .discardCount, .editCount, .keepCount, .unavailableCount, .unresolvedConflictCount, .discardCountTotal, .editQueueCountTotal (+10 more)

### Community 26 - "Review Pass Progress"
Cohesion: 0.23
Nodes (5): .reviewPassGroupNumber, .reviewPassGroupNumber, ReviewPassProgress, .totalCount, ReviewPassProgressTests

### Community 28 - "Review Session Recovery"
Cohesion: 0.24
Nodes (3): Entry, ReviewSessionFileStore, .body

### Community 29 - "macOS Photo Preview Loading"
Cohesion: 0.15
Nodes (3): VideoPreviewLoadResult, ready, unavailable

### Community 30 - "macOS Windows and Settings"
Cohesion: 0.12
Nodes (9): AboutView, .body, AppWindowID, about, MainWindowScene, PhotosLibrarySortHelperApp, .body, PreferencesView (+1 more)

### Community 31 - "Swift Package Test Dependencies"
Cohesion: 0.20
Nodes (6): CSQLite, Foundation, PackageDescription, PhotosLibrarySortHelper, PhotosSortCore, XCTest

### Community 32 - "Application Support Paths"
Cohesion: 0.33
Nodes (4): AppPaths, .persistedFolderReviewSessionURL, .persistedReviewSessionURL, .preferredLoadURLs

### Community 34 - "Photos Album Binding"
Cohesion: 0.21
Nodes (7): AlbumBindingStep, .id, PhotoAlbumChoice, .id, .albumBindingSteps, .selectedAlbumTitle, .body

### Community 35 - "Review Decision Resolution"
Cohesion: 0.16
Nodes (7): PhotoCommitReconciliation, ReviewDecision, discard, edit, keep, ReviewFrontierPosition, ReviewFrontierPositionTests

### Community 36 - "Temporal Media Grouping"
Cohesion: 0.24
Nodes (3): ReviewMediaMetadata, TemporalGrouping, TemporalGroupingCoreTests

### Community 37 - "iOS Photo Inspector"
Cohesion: 0.21
Nodes (3): PhotoAssetInspector, PhotoInspectorSheet, .body

### Community 39 - "Keyboard Review Actions"
Cohesion: 0.16
Nodes (8): ReviewKeyboardAction, nextGroup, nextItem, previousGroup, previousItem, queueForEdit, toggleKeepDiscard, ReviewKeyboardActionTests

### Community 41 - "Product Principles and Status"
Cohesion: 0.16
Nodes (10): Project rules router, AGENTS.md source-of-truth pointer, Personal workflow contribution policy, Controls to try, Interactive Prototype Lab, Current project status, No automatic deletion, Photos Library Sort Helper README (+2 more)

### Community 42 - "Review Group Presentation"
Cohesion: 0.16
Nodes (10): PreviewRequest, ReviewGroupView, .activePreviewIsVideo, .cardHeight, .comparablePhotoAssetIDs, .groupDateLabel, .highlightedAssetID, .highlightedIsKept (+2 more)

### Community 44 - "Review HUD Navigation"
Cohesion: 0.20
Nodes (8): .compactThumbnailRail, .regularThumbnailColumn, ReviewHUDBar, .body, .discardFraction, .estimatedDiscardText, .keepFraction, .metricRow

### Community 45 - "Media Card Classification"
Cohesion: 0.16
Nodes (8): AssetCardView, .mediaBadgeStrip, PhotoClassificationIndicator, .body, .fill, .symbol, .tint, .highlightedMediaBadges

### Community 46 - "Review Error Definitions"
Cohesion: 0.14
Nodes (14): ReviewError, albumNotFound, emptySourceFolder, .errorDescription, missingAlbumSelection, missingSourceFolder, noReviewedItemsToCommit, photoAccessDenied (+6 more)

### Community 47 - "Sidebar and Photo Permissions"
Cohesion: 0.22
Nodes (7): AppKit, AVFoundation, CryptoKit, Photos, PhotoAccessActionsView, SourceSidebarView, .authorizationSection

### Community 48 - "Multiplatform Architecture Audit"
Cohesion: 0.15
Nodes (12): Current Implementation Audit, Destination albums do not currently mean “already sorted”, Documentation drift, Findings that change the starting assumptions, Group completion and skip behavior differ from the new workflow, Mac-only behavior and current architecture, Persistence and recovery, PhotoKit access and media preparation (+4 more)

### Community 51 - "Review Summary Presentation"
Cohesion: 0.32
Nodes (4): SessionSummarySheet, .canQueue, .folderSummary, .photosSummary

### Community 52 - "Multiplatform Architecture Proposal"
Cohesion: 0.18
Nodes (10): Build and distribution structure, Commit protocol and recovery, Destination album identity and recovery, Feasibility and Architecture Proposal, Independent architecture review, Pending queue and stored decisions, Persistence format decision, Proposed component boundaries (+2 more)

### Community 55 - "iOS Screen State Tests"
Cohesion: 0.20
Nodes (9): Combine, Dispatch, PhotosAppScreen, albumBinding, conflicts, home, pending, pendingReview (+1 more)

### Community 56 - "UX Concept Comparison"
Cohesion: 0.20
Nodes (9): 1. Balanced Workbench, 2. Review Console, 3. Photo-First Triage, Accessibility and safety notes, Design Concepts and Recommendation, Prototype walkthrough, Recommendation, Task and platform comparison (+1 more)

### Community 57 - "Multiplatform Delivery Roadmap"
Cohesion: 0.20
Nodes (10): 0. Owner approval and behavior baseline, 1. Extract the shared domain and test its invariants, 2. Add local queue persistence and safe migration, 3. Implement album binding, reconciliation, and commit journal, 4. Build the progressive metadata index and media loading, 5. Integrate the Mac experience, 6. Build the universal iPhone/iPad app, 7. Hardening and distribution readiness (+2 more)

### Community 61 - "Review Decision Origins"
Cohesion: 0.22
Nodes (7): DecisionOrigin, completedDefault, explicit, PendingItemStatus, conflict, pending, unavailable

### Community 62 - "Release Distribution Decisions"
Cohesion: 0.32
Nodes (6): Decision log, Developer ID signing notarization and stapling, Discard-first and Keep-first review modes, Build GitHub Actions workflow, Release GitHub Actions workflow, Standalone app and DMG packaging

### Community 63 - "Working Change Log"
Cohesion: 0.25
Nodes (7): Added, Changed, Fixed, Internal / Maintenance, Reliability / Data Safety, Unreleased, Working Changelog

### Community 64 - "iOS UI and Persistence Tests"
Cohesion: 0.25
Nodes (3): PhotosSortAppUITests, PhotoCommitReconciliationTests, ReviewPassCounterModelTests

### Community 65 - "Review Item Source Model"
Cohesion: 0.25
Nodes (6): Kind, file, photoAsset, ReviewItemSource, file, photoAsset

### Community 67 - "Hover Preview Panel"
Cohesion: 0.33
Nodes (3): HoverZoomPanel, .mediaBadgeStrip, .statusBadge

### Community 69 - "Apple Capability Feasibility"
Cohesion: 0.33
Nodes (6): Cross-device IDs and membership, Keywords: present, but not a Phase 2 baseline, Native media and comparison, PhotoKit permissions and albums, Progressive scan and iCloud media, Verified Apple capabilities and limits

### Community 70 - "Multiplatform Phase One Overview"
Cohesion: 0.33
Nodes (6): Evidence and limits, Multiplatform Expansion — Phase 1, Owner decisions (2026-10-29), Prototype boundary, Required source correction for Phase 2, Start here

### Community 71 - "iOS App Entry and Scene"
Cohesion: 0.40
Nodes (3): PhotosSortApp, .body, PhotosSortRootView

### Community 72 - "App Build Metadata"
Cohesion: 0.33
Nodes (4): AppMetadata, .build, .releaseLabel, .version

### Community 73 - "Historical Feature Request"
Cohesion: 0.40
Nodes (4): Answer, Outcome, Q: Hi. I want an option to scan an album/folder like I do now, but have it auto-stop after coming up with a settable (but default 100) number of groups., Source Nodes

### Community 78 - "Effective Review Disposition"
Cohesion: 0.67
Nodes (3): EffectiveReviewState, discard, keep

## Knowledge Gaps
- **311 isolated node(s):** `.isCancelled`, `.isCancelled`, `success`, `unavailable`, `albumCreationFailed` (+306 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 551 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **35 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `ReviewViewModel` connect `macOS Review Coordinator` to `Photos Library Access`, `SQLite Review Persistence`, `Folder Scanning and Metadata`, `Scan Session Coordination`, `Media Inspection and Loading`, `Review and Commit Models`, `iOS Photos Review Coordinator`, `Cancellable Preview Loading`, `Review State and Classification UI`, `macOS Review Workspace`, `Shared Review Persistence Domain`, `Review Source and Mode Models`, `Review Session Interaction State`, `Focused Item Navigation`, `Photo Authorization and Restoration`, `Scan Preference Storage`, `Pending Review Queue`, `Review Pass Progress`, `Source and Mode Transitions`, `Review Session Recovery`, `macOS Photo Preview Loading`, `macOS Windows and Settings`, `Application Support Paths`, `Folder Commit Safety`, `Folder Commit Safety Tests`, `Review Workflow Integration Tests`, `Review Group Presentation`, `Media Card Classification`, `Sidebar and Photo Permissions`, `Review Summary Presentation`, `Photo Authorization Guidance`, `Similarity Grouping`, `Effective Review Disposition`?**
  _High betweenness centrality (0.360) - this node is a cross-community bridge._
- **Are the 12 inferred relationships involving `ReviewViewModel` (e.g. with `PhotosLibrarySortHelperApp` and `FolderCommitService`) actually correct?**
  _`ReviewViewModel` has 12 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.isCancelled`, `.isCancelled`, `success` to the rest of the system?**
  _311 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Photos Library Access` be split into smaller, more focused modules?**
  _Cohesion score 0.050778050778050775 - nodes in this community are weakly interconnected._
- **Why does `PhotosReviewModel` connect `iOS Photos Review Coordinator` to `Photos Library Access`, `SQLite Review Persistence`, `Review and Commit Models`, `Cancellable Preview Loading`, `iOS Item Classification Views`, `Shared Review Persistence Domain`, `Review Source and Mode Models`, `iOS Scope Scan and Commit`, `iOS Review Workspace`, `Pending Review Queue`, `Review Pass Progress`, `Photos Album Binding`, `iOS Photo Inspector`, `Photos Scope Workflow`, `iOS Thumbnail Cache`, `Photo Date Range Filtering`, `iOS Screen State Tests`, `iOS Queue and Conflict Controls`, `iOS App Entry and Scene`?**
  _High betweenness centrality (0.116) - this node is a cross-community bridge._
- **Are the 9 inferred relationships involving `PhotosReviewModel` (e.g. with `ProgressivePreviewState` and `ReviewPassProgress`) actually correct?**
  _`PhotosReviewModel` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Should `SQLite Review Persistence` be split into smaller, more focused modules?**
  _Cohesion score 0.09466484268125855 - nodes in this community are weakly interconnected._