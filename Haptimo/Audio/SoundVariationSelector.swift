import Foundation

/// Picks variations pseudo-randomly from a category while avoiding recent repeats.
///
/// Goal: two consecutive taps must never be identical synthesis parameter sets.
/// When the pool has 3+ entries we additionally avoid the second-previous pick,
/// so we do not get an oscillating A-B-A-B-A pattern either.
///
/// State is per-category so tap, swipe, and hold selections don't interfere with
/// each other. Call `resetHistory()` when the experience is restarted.
final class SoundVariationSelector {

    private var lastIndex: [SoundCategory: Int] = [:]
    private var secondLastIndex: [SoundCategory: Int] = [:]

    /// Return the next variation for `category`, avoiding the immediate previous
    /// (and second-previous if the pool is large enough).
    /// Returns nil if the category has no registered variations.
    func next(for category: SoundCategory) -> SoundVariation? {
        let pool = SoundCatalog.all(for: category)
        guard !pool.isEmpty else { return nil }

        if pool.count == 1 {
            lastIndex[category] = 0
            return pool[0]
        }

        let prev = lastIndex[category] ?? -1
        let prev2 = secondLastIndex[category] ?? -1

        var candidate = Int.random(in: 0..<pool.count)
        if pool.count >= 3 {
            // Avoid both the most recent and the one before it.
            var safety = 0
            while (candidate == prev || candidate == prev2) && safety < 8 {
                candidate = Int.random(in: 0..<pool.count)
                safety += 1
            }
        } else {
            // Only avoid the most recent.
            if candidate == prev {
                candidate = (candidate + 1) % pool.count
            }
        }

        secondLastIndex[category] = prev
        lastIndex[category] = candidate
        return pool[candidate]
    }

    /// Clear history for all categories.
    func resetHistory() {
        lastIndex.removeAll()
        secondLastIndex.removeAll()
    }

    /// Clear history for one category (useful when re-entering a mode).
    func resetHistory(for category: SoundCategory) {
        lastIndex.removeValue(forKey: category)
        secondLastIndex.removeValue(forKey: category)
    }
}
