import Foundation

struct Item: Codable, Identifiable, Equatable {
    var id = UUID()
    var text: String
    var weekend = false
    var onDay: String? // hidden until this "yyyy-MM-dd", then stays until ticked
    var doneDay: String? // "yyyy-MM-dd"; nil = still open, so it carries over by itself
}

func dayKey(_ date: Date) -> String {
    let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
    return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!)
}

// Sat and Sun, not Calendar.isDateInWeekend: some regions (India) count only Sunday.
func isWeekend(_ date: Date) -> Bool { [1, 7].contains(Calendar.current.component(.weekday, from: date)) }

struct Board: Codable {
    var items: [Item] = []

    private func waiting(_ item: Item, _ now: Date) -> Bool {
        (item.weekend && !isWeekend(now)) || (item.onDay ?? "") > dayKey(now)
    }

    /// What is on the note: open tasks that are due, then the ones ticked today.
    func today(_ now: Date) -> [Item] {
        items.filter { $0.doneDay == nil && !waiting($0, now) } + items.filter { $0.doneDay == dayKey(now) }
    }

    /// Tasks tucked away for a later day.
    func later(_ now: Date) -> [Item] {
        items.filter { $0.doneDay == nil && waiting($0, now) }
    }

    /// Last 7 days, newest first, with what was ticked on each.
    func history(_ now: Date) -> [(date: Date, items: [Item])] {
        (0..<7).map { back in
            let date = Calendar.current.date(byAdding: .day, value: -back, to: now)!
            return (date, items.filter { $0.doneDay == dayKey(date) })
        }
    }

    /// A last word like "@fri", "@tomorrow" or "@weekend" saves the task for then. Any other "@name" stays as typed.
    mutating func add(_ text: String, now: Date = Date()) {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { return }
        var item = Item(text: t)
        if let space = t.lastIndex(where: \.isWhitespace) {
            let word = t[t.index(after: space)...].lowercased()
            let names = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
            var ahead: Int?
            if word == "@today" { ahead = 0 }
            if word == "@tomorrow" || word == "@tmrw" { ahead = 1 }
            if let day = names.firstIndex(where: { word == "@" + $0 || word == "@" + $0.prefix(3) }) {
                // The next such day; today's own name means a week from now.
                ahead = (day + 7 - Calendar.current.component(.weekday, from: now)) % 7 + 1
            }
            if let ahead, ahead > 0 { item.onDay = dayKey(Calendar.current.date(byAdding: .day, value: ahead, to: now)!) }
            item.weekend = word == "@weekend"
            if ahead != nil || item.weekend { item.text = t[..<space].trimmingCharacters(in: .whitespacesAndNewlines) }
        }
        items.append(item)
    }

    mutating func update(_ id: UUID, _ change: (inout Item) -> Void) {
        if let i = items.firstIndex(where: { $0.id == id }) { change(&items[i]) }
    }

    /// Reorder within the visible list (same offsets SwiftUI's onMove gives).
    mutating func move(_ visible: [Item], from: IndexSet, to: Int) {
        let moving = from.map { visible[$0] }
        let ids = Set(moving.map(\.id))
        // Open and ticked tasks are listed apart, so only a neighbour of the same kind marks the spot.
        let ticked = moving.first?.doneDay != nil
        let before = visible[to...].first { !ids.contains($0.id) && ($0.doneDay != nil) == ticked }
        items.removeAll { ids.contains($0.id) }
        let at = items.firstIndex { $0.id == before?.id } ?? items.endIndex
        items.insert(contentsOf: moving, at: at)
    }

    static func load(_ url: URL) -> Board {
        guard let data = try? Data(contentsOf: url) else { return Board() }
        if let board = try? JSONDecoder().decode(Board.self, from: data) { return board }
        // Unreadable file: keep a copy so the next save cannot wipe the tasks.
        try? FileManager.default.copyItem(at: url, to: url.appendingPathExtension("broken-\(Int(Date().timeIntervalSince1970))"))
        return Board()
    }

    func save(_ url: URL) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try JSONEncoder().encode(self).write(to: url, options: .atomic)
    }
}
