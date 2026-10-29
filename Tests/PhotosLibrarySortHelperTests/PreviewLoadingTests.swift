import Foundation
import PhotosSortCore
import XCTest

private final class CancelledRequestIDs: @unchecked Sendable {
    private let lock = NSLock()
    private var values: [Int] = []
    func append(_ id: Int) { lock.withLock { values.append(id) } }
    var all: [Int] { lock.withLock { values } }
}

@MainActor
final class PreviewLoadingTests: XCTestCase {
    func testCancellationBeforeInstallationAndRequestIDAttachment() async {
        let cancelled = CancelledRequestIDs()
        let relay = CancellableMediaRequest<Int, Int> { cancelled.append($0) }
        relay.cancel()
        let result = await withCheckedContinuation { continuation in
            XCTAssertFalse(relay.install(continuation))
            relay.setRequestID(17)
        }
        XCTAssertNil(result)
        XCTAssertEqual(cancelled.all, [17])
        XCTAssertFalse(relay.isActive)
    }

    func testSynchronousFinalBeforeRequestIDAndRepeatedCallbacks() async {
        let cancelled = CancelledRequestIDs()
        let relay = CancellableMediaRequest<Int, Int> { cancelled.append($0) }
        let result = await withCheckedContinuation { continuation in
            relay.install(continuation)
            relay.finish(42)
            relay.setRequestID(9)
            relay.finish(10)
            relay.cancel()
        }
        XCTAssertEqual(result, 42)
        XCTAssertEqual(cancelled.all, [9])
    }

    func testTaskCancellationCompletesWithoutAnyPhotoKitCallback() async {
        let cancelled = CancelledRequestIDs()
        let relay = CancellableMediaRequest<Int, Int> { cancelled.append($0) }
        let ready = AsyncStream<Void>.makeStream()
        let task = Task {
            await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    relay.install(continuation)
                    relay.setRequestID(23)
                    ready.continuation.yield(())
                    ready.continuation.finish()
                }
            } onCancel: { relay.cancel() }
        }
        for await _ in ready.stream { break }
        task.cancel()
        let result = await task.value
        XCTAssertNil(result)
        XCTAssertEqual(cancelled.all, [23])
    }

    func testConcurrentFinalAndCancellationResumeOnlyOnce() async {
        for _ in 0..<50 {
            let relay = CancellableMediaRequest<Int, Int> { _ in }
            let result = await withCheckedContinuation { continuation in
                relay.install(continuation)
                DispatchQueue.concurrentPerform(iterations: 8) { index in
                    if index.isMultiple(of: 2) { relay.finish(42) } else { relay.cancel() }
                }
            }
            XCTAssertTrue(result == nil || result == 42)
            XCTAssertFalse(relay.isActive)
        }
    }

    func testPreviewQualityOnlyImprovesAndLateCallbacksCannotReplaceFinal() {
        var state = ProgressivePreviewState()
        let generation = state.begin(pixelCount: 100)
        XCTAssertFalse(state.acceptPreview(pixelCount: 50, generation: generation))
        XCTAssertTrue(state.acceptPreview(pixelCount: 200, generation: generation))
        XCTAssertTrue(state.acceptPreview(pixelCount: 400, generation: generation))
        XCTAssertFalse(state.acceptPreview(pixelCount: 300, generation: generation))
        XCTAssertTrue(state.finish(hasImage: true, generation: generation))
        XCTAssertFalse(state.acceptPreview(pixelCount: 800, generation: generation))
        XCTAssertFalse(state.acceptsProgress(generation: generation))
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.failed)
    }

    func testFailureAfterPreviewFinishesLoadingWithoutInvalidatingUsableImage() {
        var state = ProgressivePreviewState()
        let generation = state.begin()
        XCTAssertTrue(state.acceptPreview(pixelCount: 200, generation: generation))
        XCTAssertTrue(state.finish(hasImage: false, generation: generation))
        XCTAssertTrue(state.failed)
        XCTAssertFalse(state.isLoading)
        // A preview callback queued before the error can still supply the best
        // available image; it must not restart loading or hide the retry state.
        XCTAssertTrue(state.acceptPreview(pixelCount: 400, generation: generation))
        XCTAssertTrue(state.failed)
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.acceptsProgress(generation: generation))
    }

    func testNavigationAndCancellationRejectOldPreviewAndProgressCallbacks() {
        var state = ProgressivePreviewState()
        let old = state.begin()
        state.cancel()
        let next = state.begin()
        XCTAssertFalse(state.acceptPreview(pixelCount: 400, generation: old))
        XCTAssertFalse(state.finish(hasImage: false, generation: old))
        XCTAssertFalse(state.acceptsProgress(generation: old))
        XCTAssertTrue(state.acceptsProgress(generation: next))
        XCTAssertTrue(state.acceptPreview(pixelCount: 100, generation: next))
        state.cancel()
        XCTAssertFalse(state.acceptsProgress(generation: next))
        XCTAssertFalse(state.isLoading)
    }

    func testCachedFinalNeedsNoUpgradeAndRejectsDegradedCallbacks() {
        var state = ProgressivePreviewState()
        let generation = state.begin(pixelCount: 1_000, hasFinalImage: true)
        XCTAssertFalse(state.isLoading)
        XCTAssertFalse(state.acceptPreview(pixelCount: 2_000, generation: generation))
    }

    func testPrefetchPrioritizesLeadImagesAndBoundsWindowAndRequestCount() {
        let groups = (0..<5).map { group in (0..<20).map { "g\(group)-p\($0)" } }
        let plan = ReviewPreviewPrefetch.itemIDs(groups: groups, currentIndex: 1)
        XCTAssertEqual(plan.count, 12)
        XCTAssertEqual(Array(plan.prefix(4)), ["g2-p0", "g3-p0", "g2-p1", "g3-p1"])
        XCTAssertTrue(plan.allSatisfy { $0.hasPrefix("g2-") || $0.hasPrefix("g3-") })
        XCTAssertTrue(ReviewPreviewPrefetch.itemIDs(groups: groups, currentIndex: 4).isEmpty)
        XCTAssertTrue(ReviewPreviewPrefetch.itemIDs(groups: groups, currentIndex: -1).isEmpty)
        XCTAssertTrue(ReviewPreviewPrefetch.itemIDs(groups: [], currentIndex: 0).isEmpty)
    }

    func testPrefetchDeduplicatesAndHandlesShortGroups() {
        let plan = ReviewPreviewPrefetch.itemIDs(groups: [["current"], ["a"], ["a", "b", "c"], ["too-far"]], currentIndex: 0)
        XCTAssertEqual(plan, ["a", "b", "c"])
    }

    func testNavigationCancelsSuspendedPrefetchBeforeStartingAnotherItem() async {
        let ready = AsyncStream<Void>.makeStream()
        let relay = CancellableMediaRequest<Int, Int> { _ in }
        var requested: [String] = []
        let task = Task {
            await ReviewPreviewPrefetch.load(itemIDs: ["next", "later"]) { id in
                requested.append(id)
                let _: Int? = await withTaskCancellationHandler {
                    await withCheckedContinuation { continuation in
                        relay.install(continuation)
                        relay.setRequestID(1)
                        ready.continuation.yield(())
                        ready.continuation.finish()
                    }
                } onCancel: { relay.cancel() }
            }
        }
        for await _ in ready.stream { break }
        task.cancel()
        await task.value
        XCTAssertEqual(requested, ["next"])
        await ReviewPreviewPrefetch.load(itemIDs: ["new-next"]) { requested.append($0) }
        XCTAssertEqual(requested, ["next", "new-next"])
    }
}
