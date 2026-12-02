@preconcurrency import AVFoundation
@preconcurrency import Photos
@preconcurrency import PhotosUI
import PhotosSortCore
import SwiftUI
import UIKit

private typealias PhotoKitProgressHandler = @Sendable (
    Double,
    Error?,
    UnsafeMutablePointer<ObjCBool>,
    [AnyHashable: Any]?
) -> Void

private final class SendablePhotoImageManager: @unchecked Sendable {
    let value = PHCachingImageManager()

    func cancelImageRequest(_ requestID: PHImageRequestID) {
        value.cancelImageRequest(requestID)
    }
}

@MainActor
enum PhotoKitMediaLoader {
    private static let imageManager = SendablePhotoImageManager()

    static func image(
        for asset: PHAsset,
        targetSize: CGSize,
        deliveryMode: PHImageRequestOptionsDeliveryMode,
        onPreview: (@Sendable (UIImage) -> Void)? = nil,
        progress: (@Sendable (Double) -> Void)? = nil
    ) async -> UIImage? {
        let manager = imageManager
        let relay = CancellableMediaRequest<MediaValueBox<UIImage>, PHImageRequestID> { manager.cancelImageRequest($0) }
        let result: MediaValueBox<UIImage>? = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                guard relay.install(continuation) else { return }
                let options = PHImageRequestOptions()
                options.isNetworkAccessAllowed = true
                options.deliveryMode = deliveryMode
                options.resizeMode = .exact
                let progressHandler: PhotoKitProgressHandler = { fraction, _, _, _ in
                    progress?(fraction)
                }
                options.progressHandler = progressHandler
                let acceptsDegradedResult = deliveryMode == .fastFormat
                let resultHandler: @Sendable (UIImage?, [AnyHashable: Any]?) -> Void = { image, info in
                    guard relay.isActive else { return }
                    if info?[PHImageCancelledKey] as? Bool == true || info?[PHImageErrorKey] != nil {
                        relay.finish(nil)
                    } else if acceptsDegradedResult || info?[PHImageResultIsDegradedKey] as? Bool != true {
                        relay.finish(image.map(MediaValueBox.init))
                    } else if let image {
                        onPreview?(image)
                    }
                }
                let id = manager.value.requestImage(
                    for: asset,
                    targetSize: targetSize,
                    contentMode: .aspectFit,
                    options: options,
                    resultHandler: resultHandler
                )
                relay.setRequestID(id)
            }
        } onCancel: {
            relay.cancel()
        }
        return result?.value
    }

    static func livePhoto(
        for asset: PHAsset,
        targetSize: CGSize,
        progress: (@Sendable (Double) -> Void)? = nil
    ) async -> PHLivePhoto? {
        let manager = imageManager
        let relay = MediaRequestLatch<PHLivePhoto> { manager.cancelImageRequest($0) }
        let result: MediaValueBox<PHLivePhoto>? = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                relay.install(continuation)
                let options = PHLivePhotoRequestOptions()
                options.isNetworkAccessAllowed = true
                options.deliveryMode = .highQualityFormat
                let progressHandler: PhotoKitProgressHandler = { fraction, _, _, _ in
                    progress?(fraction)
                }
                options.progressHandler = progressHandler
                let resultHandler: @Sendable (PHLivePhoto?, [AnyHashable: Any]?) -> Void = { livePhoto, info in
                    if info?[PHImageCancelledKey] as? Bool == true || info?[PHImageErrorKey] != nil {
                        relay.finish(nil)
                    } else if info?[PHImageResultIsDegradedKey] as? Bool != true {
                        relay.finish(livePhoto)
                    }
                }
                let id = manager.value.requestLivePhoto(
                    for: asset,
                    targetSize: targetSize,
                    contentMode: .aspectFit,
                    options: options,
                    resultHandler: resultHandler
                )
                relay.setRequestID(id)
            }
        } onCancel: {
            relay.cancel()
        }
        return result?.value
    }

    static func video(
        for asset: PHAsset,
        progress: (@Sendable (Double) -> Void)? = nil
    ) async -> AVAsset? {
        let manager = imageManager
        let relay = MediaRequestLatch<AVAsset> { manager.cancelImageRequest($0) }
        let result: MediaValueBox<AVAsset>? = await withTaskCancellationHandler {
            await withCheckedContinuation { continuation in
                relay.install(continuation)
                let options = PHVideoRequestOptions()
                options.isNetworkAccessAllowed = true
                options.deliveryMode = .highQualityFormat
                let progressHandler: PhotoKitProgressHandler = { fraction, _, _, _ in
                    progress?(fraction)
                }
                options.progressHandler = progressHandler
                let resultHandler: @Sendable (AVAsset?, AVAudioMix?, [AnyHashable: Any]?) -> Void = { avAsset, _, info in
                    if info?[PHImageCancelledKey] as? Bool == true || info?[PHImageErrorKey] != nil {
                        relay.finish(nil)
                    } else {
                        relay.finish(avAsset)
                    }
                }
                let id = manager.value.requestAVAsset(forVideo: asset, options: options, resultHandler: resultHandler)
                relay.setRequestID(id)
            }
        } onCancel: {
            relay.cancel()
        }
        return result?.value
    }
}

private struct MediaValueBox<Value>: @unchecked Sendable {
    let value: Value
}

private final class MediaRequestLatch<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private let cancelRequest: @Sendable (PHImageRequestID) -> Void
    private var continuation: CheckedContinuation<MediaValueBox<Value>?, Never>?
    private var requestID: PHImageRequestID?
    private var cancelled = false
    private var finished = false

    init(cancelRequest: @escaping @Sendable (PHImageRequestID) -> Void) {
        self.cancelRequest = cancelRequest
    }

    func install(_ continuation: CheckedContinuation<MediaValueBox<Value>?, Never>) {
        lock.lock()
        let shouldFinish = cancelled || finished
        if !shouldFinish { self.continuation = continuation }
        lock.unlock()
        if shouldFinish { continuation.resume(returning: nil) }
    }

    func setRequestID(_ id: PHImageRequestID) {
        lock.lock()
        let shouldCancel = cancelled || finished
        if !shouldCancel { requestID = id }
        lock.unlock()
        if shouldCancel { cancelRequest(id) }
    }

    func finish(_ value: Value?) {
        lock.lock()
        guard !finished else { lock.unlock(); return }
        finished = true
        let continuation = self.continuation
        self.continuation = nil
        self.requestID = nil
        lock.unlock()
        continuation?.resume(returning: value.map(MediaValueBox.init))
    }

    func cancel() {
        lock.lock()
        guard !finished else { lock.unlock(); return }
        cancelled = true
        let id = requestID
        requestID = nil
        lock.unlock()
        if let id { cancelRequest(id) }
        finish(nil)
    }
}

@MainActor
struct LivePhotoMediaView: UIViewRepresentable {
    let livePhoto: PHLivePhoto
    var startsPlayback = false

    func makeUIView(context: Context) -> PHLivePhotoView {
        PHLivePhotoView()
    }

    func updateUIView(_ view: PHLivePhotoView, context: Context) {
        view.livePhoto = livePhoto
        if startsPlayback { view.startPlayback(with: .full) } else { view.stopPlayback() }
    }
}
