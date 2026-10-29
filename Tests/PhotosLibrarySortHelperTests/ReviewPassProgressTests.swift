import Foundation
import PhotosSortCore
import XCTest
@testable import PhotosLibrarySortHelper

final class ReviewPassProgressTests: XCTestCase {
    private let sevenGroups = (1...7).map { (id: "g\($0)", itemIDs: ["p\($0)"]) }

    func testRemovingReviewedGroupsAdvancesThroughOriginalSevenSlots() {
        var progress = ReviewPassProgress()
        progress.update(groups: sevenGroups)
        for index in sevenGroups.indices {
            progress.update(groups: Array(sevenGroups.dropFirst(index)))
            XCTAssertEqual(progress.ordinal(for: sevenGroups[index].id), index + 1)
            XCTAssertEqual(progress.totalCount, 7)
        }
        progress.update(groups: [])
        XCTAssertEqual(progress.totalCount, 7)
        XCTAssertNil(progress.ordinal(for: "g7"))
    }

    func testUnchangedRefreshAndPreviousGroupKeepTheirOrdinals() {
        var progress = ReviewPassProgress()
        progress.update(groups: sevenGroups)
        progress.update(groups: sevenGroups)
        XCTAssertEqual(progress.ordinal(for: "g2"), 2)
        XCTAssertEqual(progress.ordinal(for: "g1"), 1)
        XCTAssertEqual(progress.totalCount, 7)
    }

    func testPartialExclusionCanChangeGroupIDWithoutRenumbering() {
        var progress = ReviewPassProgress()
        progress.update(groups: [("first", ["a"]), ("second", ["b", "c", "d"])])
        progress.update(groups: [("subset", ["c", "d"])])
        XCTAssertEqual(progress.ordinal(for: "subset"), 2)
        progress.update(groups: [("smaller-subset", ["d"])])
        XCTAssertEqual(progress.ordinal(for: "smaller-subset"), 2)
        XCTAssertEqual(progress.totalCount, 2)
    }

    func testSplitStartsNewPassInsteadOfGivingTwoGroupsTheSameNumber() {
        var progress = ReviewPassProgress()
        progress.update(groups: [("old", ["a", "bridge", "c"])])
        progress.update(groups: [("left", ["a"]), ("right", ["c"])])
        XCTAssertEqual(progress.ordinal(for: "left"), 1)
        XCTAssertEqual(progress.ordinal(for: "right"), 2)
        XCTAssertEqual(progress.totalCount, 2)
    }

    func testMergeStartsNewPassEvenWhenAnOldIDIsReused() {
        var progress = ReviewPassProgress()
        progress.update(groups: [("first", ["a"]), ("second", ["b"])])
        progress.update(groups: [("second", ["a", "b"])])
        XCTAssertEqual(progress.ordinal(for: "second"), 1)
        XCTAssertEqual(progress.totalCount, 1)
    }

    func testAddedItemStartsNewPassEvenWhenAnOldIDIsReused() {
        var progress = ReviewPassProgress()
        progress.update(groups: [("first", ["a"]), ("second", ["b"])])
        progress.update(groups: [("second", ["b", "new-photo"])])
        XCTAssertEqual(progress.ordinal(for: "second"), 1)
        XCTAssertEqual(progress.totalCount, 1)
    }

    func testNewWorkAfterEmptyFrontierStartsNewPass() {
        var progress = ReviewPassProgress()
        progress.update(groups: sevenGroups)
        progress.update(groups: [])
        progress.update(groups: [("backdated", ["new-photo"])])
        XCTAssertEqual(progress.ordinal(for: "backdated"), 1)
        XCTAssertEqual(progress.totalCount, 1)
    }

    func testReorderedGroupsStartNewPass() {
        var progress = ReviewPassProgress()
        progress.update(groups: sevenGroups)
        progress.update(groups: [sevenGroups[3], sevenGroups[1]])
        XCTAssertEqual(progress.ordinal(for: "g4"), 1)
        XCTAssertEqual(progress.ordinal(for: "g2"), 2)
        XCTAssertEqual(progress.totalCount, 2)
    }

    func testExplicitResetStartsNumberingRemainingGroupsFromOne() {
        var progress = ReviewPassProgress()
        progress.update(groups: sevenGroups)
        progress = ReviewPassProgress()
        progress.update(groups: Array(sevenGroups.dropFirst(3)))
        XCTAssertEqual(progress.ordinal(for: "g4"), 1)
        XCTAssertEqual(progress.totalCount, 4)
    }
}

final class ReviewPassCounterModelTests: XCTestCase {
    @MainActor
    func testMacCounterRetainsPositionAfterFrontierPruningAndResetsWithSource() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = try SQLiteReviewStore(url: directory.appendingPathComponent("review.sqlite"))
        let model = ReviewViewModel(photoReviewStore: store, usesUserPersistence: false)
        model.selectedSourceKind = .photos
        let groups = (1...7).map { ReviewGroup(itemIDs: ["p\($0)"], startDate: nil, endDate: nil) }
        model.groups = groups
        XCTAssertEqual(model.reviewPassGroupNumber, 1)
        XCTAssertEqual(model.reviewPassGroupCount, 7)

        // The navigation frontier becomes six groups after the first is removed.
        model.groups = Array(groups.dropFirst())
        model.currentGroupIndex = 0
        XCTAssertEqual(model.currentGroup?.id, groups[1].id)
        XCTAssertEqual(model.reviewPassGroupNumber, 2)
        XCTAssertEqual(model.reviewPassGroupCount, 7)
        XCTAssertEqual(model.groups.count, 6)
        XCTAssertEqual(model.reviewedGroupCount, 0)

        model.currentGroupIndex = 1
        XCTAssertEqual(model.reviewPassGroupNumber, 3)
        model.previousGroup()
        XCTAssertEqual(model.reviewPassGroupNumber, 2)

        model.requestSourceKindChange(.folder)
        model.confirmSourceKindChange()
        XCTAssertEqual(model.reviewPassGroupCount, 0)
        model.groups = Array(groups.suffix(2))
        XCTAssertEqual(model.reviewPassGroupNumber, 1)
        XCTAssertEqual(model.reviewPassGroupCount, 2)
    }
}
