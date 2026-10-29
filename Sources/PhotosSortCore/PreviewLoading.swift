import Foundation

/// A cancellation-safe bridge for callback APIs whose callback can run before
/// the request identifier is returned, or never run after cancellation.
public final class CancellableMediaRequest<Value: Sendable, RequestID: Sendable>: @unchecked Sendable {
    private let lock = NSLock()
    private let cancelRequest: @Sendable (RequestID) -> Void
    private var continuation: CheckedContinuation<Value?, Never>?
    private var requestID: RequestID?
    private var finished = false

    public init(cancelRequest: @escaping @Sendable (RequestID) -> Void) {
        self.cancelRequest = cancelRequest
    }

    public var isActive: Bool {
        lock.lock()
        defer { lock.unlock() }
        return !finished
    }

    @discardableResult
    public func install(_ continuation: CheckedContinuation<Value?, Never>) -> Bool {
        lock.lock()
        let active = !finished
        if active { self.continuation = continuation }
        lock.unlock()
        if !active { continuation.resume(returning: nil) }
        return active
    }

    public func setRequestID(_ id: RequestID) {
        lock.lock()
        let shouldCancel = finished
        if !shouldCancel { requestID = id }
        lock.unlock()
        if shouldCancel { cancelRequest(id) }
    }

    public func finish(_ value: Value?) {
        lock.lock()
        guard !finished else { lock.unlock(); return }
        finished = true
        let continuation = self.continuation
        self.continuation = nil
        requestID = nil
        lock.unlock()
        continuation?.resume(returning: value)
    }

    public func cancel() {
        lock.lock()
        guard !finished else { lock.unlock(); return }
        finished = true
        let continuation = self.continuation
        let id = requestID
        self.continuation = nil
        requestID = nil
        lock.unlock()
        if let id { cancelRequest(id) }
        continuation?.resume(returning: nil)
    }
}

/// Guards queued preview/progress callbacks against navigation, cancellation,
/// and a final result that has already arrived.
public struct ProgressivePreviewState: Sendable {
    public private(set) var generation = 0
    public private(set) var isLoading = false
    public private(set) var failed = false
    private var bestPixelCount = 0.0

    public init() {}

    @discardableResult
    public mutating func begin(pixelCount: Double = 0, hasFinalImage: Bool = false) -> Int {
        generation &+= 1
        bestPixelCount = pixelCount
        isLoading = !hasFinalImage
        failed = false
        return generation
    }

    public func acceptsProgress(generation: Int) -> Bool {
        self.generation == generation && isLoading
    }

    public mutating func acceptPreview(pixelCount: Double, generation: Int) -> Bool {
        guard self.generation == generation, isLoading || failed, pixelCount > bestPixelCount else { return false }
        bestPixelCount = pixelCount
        return true
    }

    @discardableResult
    public mutating func finish(hasImage: Bool, generation: Int) -> Bool {
        guard acceptsProgress(generation: generation) else { return false }
        isLoading = false
        failed = !hasImage
        return true
    }

    public mutating func cancel() {
        generation &+= 1
        isLoading = false
        failed = false
    }
}

public enum ReviewPreviewPrefetch {
    @MainActor
    public static func load(itemIDs: [String], request: @MainActor (String) async -> Void) async {
        for id in itemIDs {
            guard !Task.isCancelled else { return }
            await request(id)
        }
    }

    /// Lead images from the next two groups come first, with at most twelve
    /// speculative image requests in the plan. The caller runs them serially.
    public static func itemIDs(groups: [[String]], currentIndex: Int) -> [String] {
        guard groups.indices.contains(currentIndex) else { return [] }
        let upcoming = Array(groups.dropFirst(currentIndex + 1).prefix(2))
        var result: [String] = []
        var seen: Set<String> = []
        for offset in 0..<12 {
            for group in upcoming where group.indices.contains(offset) {
                let id = group[offset]
                if seen.insert(id).inserted { result.append(id) }
                if result.count == 12 { return result }
            }
        }
        return result
    }
}
