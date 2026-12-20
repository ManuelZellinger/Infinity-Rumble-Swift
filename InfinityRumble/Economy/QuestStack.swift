import Foundation

/// Always 10 active quests; infinite stack feeds the next when one is cleared.
enum QuestStack {
    static let activeCount = 10

    static func ensureActive(seed: Int, existing: [QuestDef]) -> [QuestDef] {
        var list = existing
        var i = 0
        while list.count < activeCount {
            let batch = QuestFactory.dailyPool(seed: seed + list.count * 17 + i, count: activeCount)
            for q in batch where !list.contains(where: { $0.id == q.id }) {
                list.append(q)
                if list.count >= activeCount { break }
            }
            i += 1
            if i > 20 { break }
        }
        return Array(list.prefix(activeCount))
    }

    static func replaceCompleted(active: [QuestDef], completedId: String, seed: Int) -> [QuestDef] {
        var list = active.filter { $0.id != completedId }
        let nextBatch = QuestFactory.dailyPool(seed: seed + list.count * 31, count: 5)
        for q in nextBatch where !list.contains(where: { $0.id == q.id }) {
            list.append(q)
            break
        }
        return ensureActive(seed: seed, existing: list)
    }
}
