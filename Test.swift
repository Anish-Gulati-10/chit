import Foundation

@main struct Test {
    static func main() throws {
        func day(_ d: Int) -> Date { Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 12))! }
        let thu = day(24), fri = day(25), sat = day(26), mon = day(28)
        func names(_ items: [Item]) -> [String] { items.map(\.text) }

        var b = Board()
        ["a", " b ", "  ", "w", "c"].forEach { b.add($0) }
        assert(names(b.items) == ["a", "b", "w", "c"])
        b.update(b.items[2].id) { $0.weekend = true }

        assert(names(b.today(thu)) == ["a", "b", "c"] && names(b.later(thu)) == ["w"])
        assert(names(b.today(sat)) == ["a", "b", "w", "c"] && b.later(sat).isEmpty)
        assert(names(b.today(mon)) == ["a", "b", "c"], "missed weekend task waits for next Saturday")

        b.update(b.items[0].id) { $0.doneDay = dayKey(thu) }
        assert(names(b.today(thu)) == ["b", "c", "a"], "ticked today stays visible, at the bottom")
        assert(names(b.today(fri)) == ["b", "c"], "open tasks carry over, ticked ones drop off")
        assert(b.history(fri).count == 7 && names(b.history(fri)[1].items) == ["a"])
        assert(b.history(day(31)).allSatisfy { $0.items.isEmpty }, "older than 7 days")

        var v = b.today(fri) // b, c
        b.move(v, from: [1], to: 0)
        assert(names(b.today(fri)) == ["c", "b"])
        v = b.today(fri)
        b.move(v, from: [0], to: 2)
        assert(names(b.today(fri)) == ["b", "c"] && b.items.count == 4)

        var m = Board()
        ["done", "x", "y"].forEach { m.add($0) }
        m.update(m.items[0].id) { $0.doneDay = dayKey(thu) }
        m.move(m.today(thu), from: [0], to: 2) // x dropped under y, just above the ticked one
        assert(names(m.today(thu)) == ["y", "x", "done"])
        m.update(m.items.first { $0.text == "done" }!.id) { $0.doneDay = nil }
        assert(names(m.today(thu)) == ["done", "y", "x"], "unticking puts it back where it was")

        var d = Board()
        d.add("flowers")
        d.update(d.items[0].id) { $0.onDay = dayKey(sat) }
        assert(d.today(fri).isEmpty && names(d.later(fri)) == ["flowers"])
        assert(names(d.today(sat)) == ["flowers"] && d.later(sat).isEmpty)
        assert(names(d.today(mon)) == ["flowers"], "missed day carries over")
        let old = #"{"items":[{"id":"11111111-1111-1111-1111-111111111111","text":"x","weekend":false}]}"#
        assert(try! JSONDecoder().decode(Board.self, from: Data(old.utf8)).items.count == 1, "old file still loads")

        var q = Board() // thu is 24 Dec 2026
        ["call her @fri", "gym @Thursday", "rest @weekend", "tea @tmrw", "now @today", "ping @sam", "@fri", "mail a@b.com"]
            .forEach { q.add($0, now: thu) }
        assert(names(q.items) == ["call her", "gym", "rest", "tea", "now", "ping @sam", "@fri", "mail a@b.com"])
        assert(q.items[0].onDay == dayKey(fri) && q.items[1].onDay == dayKey(day(31)) && q.items[3].onDay == dayKey(fri))
        assert(q.items[2].weekend && q.items[2].onDay == nil && q.items[4].onDay == nil && q.items[5].onDay == nil)

        let url = FileManager.default.temporaryDirectory.appendingPathComponent("sticky-test-\(UUID())/t.json")
        try b.save(url)
        assert(Board.load(url).items == b.items)
        try Data("garbage".utf8).write(to: url)
        assert(Board.load(url).items.isEmpty)
        let files = try FileManager.default.contentsOfDirectory(atPath: url.deletingLastPathComponent().path)
        assert(files.contains { $0.contains("broken-") })
        print("all checks passed")
    }
}
