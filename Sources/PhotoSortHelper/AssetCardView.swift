import AppKit
import PhotosSortCore
import SwiftUI

struct AssetCardView: View {
    @EnvironmentObject private var viewModel: ReviewViewModel
    @Environment(\.colorScheme) private var colorScheme

    let group: ReviewGroup
    let assetID: String
    let isKept: Bool
    let isHighlighted: Bool
    let imageHeight: CGFloat
    let onSelected: () -> Void

    @State private var image: NSImage?
    @State private var loadState = ProgressivePreviewState()

    var body: some View {
        let cardBackground = UITheme.cardBackground(for: colorScheme, isHighlighted: isHighlighted)
        let isQueuedForEdit = viewModel.isQueuedForEdit(assetID: assetID)
        let isExplicitKeep = viewModel.isExplicitKeep(assetID: assetID, in: group)
        let isImplicitKeep = viewModel.isImplicitKeep(assetID: assetID, in: group)
        let statusColor: Color = {
            if isQueuedForEdit { return UITheme.suggested }
            if isExplicitKeep { return UITheme.keep }
            if isImplicitKeep { return UITheme.suggested }
            return UITheme.discard
        }()
        let keepDiscardBorder = statusColor.opacity(0.84)
        let highlightScale: CGFloat = isHighlighted ? 1.01 : 1.0
        let highlightShadow: Color = isHighlighted ? Color.accentColor.opacity(0.22) : .clear

        // Split into an intermediate `card` expression so the type-checker solves the
        // long modifier chain and the `.task` closure as two separate units instead of
        // one combined expression (avoids "unable to type-check in reasonable time").
        let card =
        VStack(spacing: 6) {
            ZStack(alignment: .topLeading) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(UITheme.cardImageBackground(for: colorScheme))

                    if let image {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .clipped()
                    } else {
                        ProgressView()
                            .accessibilityLabel("Loading thumbnail")
                    }
                }
                .frame(height: imageHeight)
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(alignment: .bottomLeading) {
                    if loadState.isLoading && image != nil {
                        ProgressView().controlSize(.mini).padding(5)
                            .background(.regularMaterial, in: Circle()).padding(5)
                            .accessibilityLabel("Loading higher resolution thumbnail")
                    }
                }

                HStack(alignment: .top) {
                    mediaBadgeStrip
                    Spacer()
                    if viewModel.selectedSourceKind == .folder { statusBadge }
                }
                .padding(8)

                if viewModel.selectedSourceKind == .photos {
                    let classification = viewModel.classification(assetID: assetID, in: group)
                    PhotoClassificationIndicator(
                        decision: classification.decision,
                        origin: classification.origin,
                        size: max(16, min(20, imageHeight * 0.12))
                    )
                    .padding(5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                }
            }

            HStack {
                Button("Keep only this") {
                    viewModel.keepOnly(assetID: assetID, in: group)
                }
                .buttonStyle(.glass)
                .font(.caption)
                .accessibilityLabel("Keep only this item")
                .accessibilityHint("Marks the selected asset as the only kept item in this group.")

                Spacer()

                Text(viewModel.reviewStateDescription(assetID: assetID, in: group))
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(statusColor)
            }
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(cardBackground)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(keepDiscardBorder, lineWidth: 2)
        )
        .overlay(alignment: .leading) {
            if isHighlighted {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.accentColor)
                    .frame(width: 5)
                    .padding(.vertical, 8)
                    .padding(.leading, 3)
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.accentColor.opacity(isHighlighted ? 0.85 : 0), lineWidth: isHighlighted ? 3 : 0)
        )
        .shadow(color: highlightShadow, radius: isHighlighted ? 10 : 0)
        .scaleEffect(highlightScale)
        .animation(.spring(response: 0.24, dampingFraction: 0.82), value: isHighlighted)
        .animation(.easeInOut(duration: 0.16), value: isKept)
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Review item")
        .accessibilityValue(viewModel.reviewStateDescription(assetID: assetID, in: group))
        .accessibilityHint("Click to toggle keep or discard. Use arrow keys to move the highlight.")
        .onTapGesture {
            onSelected()
            viewModel.toggleKeep(assetID: assetID, in: group)
        }
        .onHover { hovering in
            if hovering && viewModel.shouldAcceptHoverHighlight() {
                onSelected()
            }
        }
        .contextMenu {
            Button("Keep Only This") {
                viewModel.keepOnly(assetID: assetID, in: group)
            }

            Button(isKept ? "Mark Discard" : "Mark Keep") {
                viewModel.toggleKeep(assetID: assetID, in: group)
            }

            Button("Queue For Edit") {
                onSelected()
                viewModel.queueHighlightedAssetForEditingInCurrentGroup()
            }

            if viewModel.canRevealItemInFinder(assetID: assetID) {
                Divider()

                Button("Reveal In Finder") {
                    viewModel.revealItemInFinder(assetID: assetID)
                }
            }
        }

        return card.task(id: "\(assetID)-\(Int(imageHeight))") {
            let side = max(320, imageHeight * 1.6)
            image = viewModel.cachedThumbnail(for: assetID, side: side)
            let generation = loadState.begin(pixelCount: image?.previewPixelCount ?? 0)
            let final = await viewModel.thumbnail(for: assetID, side: side, onPreview: { preview in
                if loadState.acceptPreview(pixelCount: preview.previewPixelCount, generation: generation) { image = preview }
            })
            guard !Task.isCancelled, loadState.finish(hasImage: final != nil, generation: generation) else { return }
            if let final { image = final }
        }
        .onDisappear { loadState.cancel() }
    }

    private var statusBadge: some View {
        let label = viewModel.reviewStatusLabel(assetID: assetID, in: group)
        let color: Color = {
            if viewModel.isQueuedForEdit(assetID: assetID) { return UITheme.suggested }
            if viewModel.isExplicitKeep(assetID: assetID, in: group) { return UITheme.keep }
            if viewModel.isImplicitKeep(assetID: assetID, in: group) { return UITheme.suggested }
            return UITheme.discard
        }()

        return Text(label)
            .font(.caption2.bold())
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.9))
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }

    @ViewBuilder
    private var mediaBadgeStrip: some View {
        let badges = viewModel.mediaBadges(for: assetID)
        if badges.isEmpty {
            EmptyView()
        } else {
            HStack(spacing: 4) {
                ForEach(badges, id: \.self) { badge in
                    Text(badge)
                        .font(.caption2.weight(.semibold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(UITheme.mediaBadgeBackground)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                }
            }
        }
    }
}

private struct PhotoClassificationIndicator: View {
    let decision: ReviewDecision
    let origin: DecisionOrigin?
    let size: CGFloat

    private var tint: Color {
        switch decision {
        case .keep: UITheme.keep
        case .discard: UITheme.discard
        case .edit: UITheme.suggested
        }
    }

    private var symbol: String {
        switch decision {
        case .keep: "checkmark"
        case .discard: "xmark"
        case .edit: "pencil"
        }
    }

    private var fill: Color {
        switch origin {
        case .explicit: tint
        case .completedDefault: tint.opacity(0.74)
        case nil: .black.opacity(0.78)
        }
    }

    var body: some View {
        ZStack {
            Circle().fill(fill)
            Circle().strokeBorder(
                tint,
                style: StrokeStyle(lineWidth: 1.2, dash: origin == .explicit ? [] : [2, 1.5])
            )
            Image(systemName: symbol)
                .font(.system(size: max(7, size * 0.42), weight: .black))
                .foregroundStyle(origin == nil ? tint : Color.black.opacity(0.86))
        }
        .frame(width: size, height: size)
        .overlay(Circle().stroke(.white.opacity(0.9), lineWidth: 0.6))
        .shadow(color: .black.opacity(0.4), radius: 2, y: 1)
        .accessibilityHidden(true)
    }
}
