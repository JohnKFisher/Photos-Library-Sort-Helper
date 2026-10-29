/// Display-only ordinals for one active review pass. Removing already staged or
/// committed work must not renumber the surviving groups. This does not change
/// the eligible frontier, saved decisions, or navigation.
public struct ReviewPassProgress: Sendable {
    private var originalItemIDsBySlot: [Set<String>] = []
    private var originalSlotByItemID: [String: Int] = [:]
    private var ordinalByGroupID: [String: Int] = [:]

    public init() {}

    public var totalCount: Int { originalItemIDsBySlot.count }

    public func ordinal(for groupID: String) -> Int? { ordinalByGroupID[groupID] }

    public mutating func update(groups: [(id: String, itemIDs: [String])]) {
        guard !groups.isEmpty else {
            ordinalByGroupID = [:]
            return
        }
        var ordinals: [String: Int] = [:]
        var previousSlot = -1
        for group in groups {
            let items = Set(group.itemIDs)
            let slots = Set(items.compactMap { originalSlotByItemID[$0] })
            guard !items.isEmpty, slots.count == 1, let slot = slots.first,
                  items.isSubset(of: originalItemIDsBySlot[slot]), slot > previousSlot else {
                // Added, split, merged, or reordered work defines a new pass.
                start(groups: groups)
                return
            }
            ordinals[group.id] = slot + 1
            previousSlot = slot
        }
        ordinalByGroupID = ordinals
    }

    private mutating func start(groups: [(id: String, itemIDs: [String])]) {
        originalItemIDsBySlot = groups.map { Set($0.itemIDs) }
        originalSlotByItemID = [:]
        ordinalByGroupID = [:]
        for (slot, group) in groups.enumerated() {
            for itemID in group.itemIDs { originalSlotByItemID[itemID] = slot }
            ordinalByGroupID[group.id] = slot + 1
        }
    }
}
