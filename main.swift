import AppKit
import Combine
import ServiceManagement
import SwiftUI

let testFile = ProcessInfo.processInfo.environment["STICKY_FILE"] // for trying it without touching real tasks
let fileURL = testFile.map { URL(fileURLWithPath: $0) }
    ?? URL.applicationSupportDirectory.appending(path: "StickyTodo/tasks.json")

let ink = Color(red: 0.11, green: 0.17, blue: 0.40)
func hand(_ size: CGFloat) -> Font { .custom("Bradley Hand", size: size) }

/// A slightly wobbly pen line through the given points (unit coordinates).
struct Pen: Shape {
    var points: [CGPoint]
    func path(in r: CGRect) -> Path {
        var p = Path()
        let pts = points.map { CGPoint(x: r.minX + $0.x * r.width, y: r.minY + $0.y * r.height) }
        p.move(to: pts[0])
        for (i, b) in pts.enumerated().dropFirst() {
            let a = pts[i - 1]
            p.addQuadCurve(to: b, control: CGPoint(x: (a.x + b.x) / 2 + (i.isMultiple(of: 2) ? 1.2 : -1), y: (a.y + b.y) / 2 + 1))
        }
        return p
    }
}

/// A real note: edges not quite straight, and the bottom-right corner lifting a little.
struct Paper: Shape {
    static let curl: CGFloat = 22
    func path(in r: CGRect) -> Path {
        let c = Self.curl
        var p = Path()
        p.move(to: CGPoint(x: r.minX + 2, y: r.minY + 1))
        p.addQuadCurve(to: CGPoint(x: r.maxX - 1, y: r.minY + 2), control: CGPoint(x: r.midX, y: r.minY - 1))
        p.addQuadCurve(to: CGPoint(x: r.maxX - 2, y: r.maxY - c), control: CGPoint(x: r.maxX + 1, y: r.midY))
        p.addQuadCurve(to: CGPoint(x: r.maxX - c, y: r.maxY - 2), control: CGPoint(x: r.maxX - 5, y: r.maxY - 5))
        p.addQuadCurve(to: CGPoint(x: r.minX + 2, y: r.maxY - 1), control: CGPoint(x: r.midX, y: r.maxY - 5))
        p.addQuadCurve(to: CGPoint(x: r.minX + 2, y: r.minY + 1), control: CGPoint(x: r.minX - 1, y: r.midY))
        return p
    }
}

/// The underside showing where the corner has turned up.
struct Curl: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.maxX - 2, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: r.maxY - 2), control: CGPoint(x: r.maxX - 5, y: r.maxY - 5))
        p.addQuadCurve(to: CGPoint(x: r.maxX - 2, y: r.minY), control: CGPoint(x: r.minX + 3, y: r.minY + 3))
        return p
    }
}

struct Checkbox: View {
    let done: Bool
    var body: some View {
        ZStack {
            Pen(points: [.init(x: 0.08, y: 0.12), .init(x: 0.92, y: 0.06), .init(x: 0.96, y: 0.9), .init(x: 0.05, y: 0.95), .init(x: 0.1, y: 0.05)])
                .stroke(ink, lineWidth: 1.4)
            if done {
                Pen(points: [.init(x: 0.2, y: 0.5), .init(x: 0.45, y: 0.82), .init(x: 1.2, y: -0.15)])
                    .stroke(ink, style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }
        }
        .frame(width: 14, height: 14)
    }
}

/// Moves the window when pressed. Ignores right-clicks so the menu underneath still opens.
struct DragArea: NSViewRepresentable {
    final class Grip: NSView {
        override func hitTest(_ point: NSPoint) -> NSView? { NSApp.currentEvent?.type == .leftMouseDown ? super.hitTest(point) : nil }
        override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) { window?.performDrag(with: event) }
    }

    func makeNSView(context _: Context) -> Grip { Grip() }
    func updateNSView(_: Grip, context _: Context) {}
}

struct Note: View {
    @State private var board = Board.load(fileURL)
    @State private var now = Date()
    @State private var draft = ""
    @State private var showHistory = false
    @State private var showLater = false
    @State private var editing: UUID?
    @State private var editText = ""
    @State private var saveFailed = false
    @FocusState private var focus: UUID?
    private let addField = UUID()
    private let clock = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if saveFailed { Text("could not save!").font(hand(14)).foregroundStyle(.red) }
            if showHistory { history } else { todayList }
        }
        .padding(16)
        .foregroundStyle(ink)
        .tint(ink)
        .frame(minWidth: 240, maxWidth: .infinity, minHeight: 240, maxHeight: .infinity, alignment: .topLeading)
        .background {
            ZStack(alignment: .top) {
                LinearGradient(colors: [Color(red: 1, green: 0.95, blue: 0.62), Color(red: 0.99, green: 0.90, blue: 0.48)],
                               startPoint: .top, endPoint: .bottom)
                LinearGradient(colors: [.black.opacity(0.045), .black.opacity(0.015)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 30) // glue strip
            }
            DragArea() // the paper margins move the note too
        }
        .clipShape(Paper())
        .overlay(alignment: .bottomTrailing) {
            Curl()
                .fill(LinearGradient(colors: [Color(red: 1, green: 0.97, blue: 0.75), Color(red: 0.90, green: 0.79, blue: 0.36)],
                                     startPoint: .bottomTrailing, endPoint: .topLeading))
                .frame(width: Paper.curl, height: Paper.curl)
                .shadow(color: .black.opacity(0.22), radius: 3, x: -2, y: -2)
                .allowsHitTesting(false)
        }
        .onReceive(clock) { now = $0 }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)) { _ in now = Date() }
        .onChange(of: board.items) { saveFailed = (try? board.save(fileURL)) == nil }
        .onAppear { focus = addField }
    }

    private var header: some View {
        HStack {
            Text(showHistory ? "last 7 days" : now.formatted(.dateTime.weekday(.wide).day().month()))
                .font(hand(20))
                .underline()
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(DragArea())
            Button(showHistory ? "← back" : "history") { showHistory.toggle(); now = Date() }
                .buttonStyle(.plain)
                .font(hand(14))
                .opacity(0.65)
        }
        .contextMenu {
            Button(SMAppService.mainApp.status == .enabled ? "Don't open at login" : "Open at login") {
                let app = SMAppService.mainApp
                if app.status == .enabled { try? app.unregister() } else { try? app.register() }
            }
            Button("Quit Chit") { NSApp.terminate(nil) }
        }
    }

    private var todayList: some View {
        let items = board.today(now)
        let later = board.later(now)
        return List {
            ForEach(items) { row($0, now: now) }
                .onMove { board.move(items, from: $0, to: $1) }

            TextField("", text: $draft, prompt: Text("+ write a task…").foregroundStyle(ink.opacity(0.45)))
                .textFieldStyle(.plain)
                .font(hand(17))
                .focused($focus, equals: addField)
                .onSubmit { board.add(draft); draft = ""; focus = addField }
                .plainRow()

            if !later.isEmpty {
                Button("\(showLater ? "▾" : "▸") for later (\(later.count))") { showLater.toggle() }
                    .buttonStyle(.plain)
                    .font(hand(15))
                    .opacity(0.65)
                    .plainRow()
                if showLater { ForEach(later) { row($0, now: now) } }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .environment(\.defaultMinListRowHeight, 24)
    }

    private func row(_ item: Item, now: Date) -> some View {
        let done = item.doneDay != nil
        return HStack(alignment: .firstTextBaseline, spacing: 9) {
            Button { board.update(item.id) { $0.doneDay = done ? nil : dayKey(Date()) } } label: {
                Checkbox(done: done)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(done ? "Untick \(item.text)" : "Tick \(item.text)")

            if editing == item.id {
                TextField("", text: $editText)
                    .textFieldStyle(.plain)
                    .font(hand(17))
                    .focused($focus, equals: item.id)
                    .onSubmit { finishEdit() }
                    .onExitCommand { editing = nil }
                    .onChange(of: focus) { if focus != item.id { finishEdit() } }
            } else {
                Text(item.text)
                    .font(hand(17))
                    .opacity(done ? 0.55 : 1)
                    .overlay {
                        if done {
                            Pen(points: [.init(x: 0, y: 0.6), .init(x: 0.35, y: 0.52), .init(x: 0.7, y: 0.58), .init(x: 1.02, y: 0.46)])
                                .stroke(ink, lineWidth: 1.3)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading) // no tap gesture here: it blocks drag-to-reorder
                if let when = waitingFor(item, now) {
                    Text(when).font(hand(13)).opacity(0.55)
                }
            }
        }
        .plainRow()
        .contextMenu {
            Menu("Save for…") {
                ForEach(1...7, id: \.self) { ahead in
                    let date = Calendar.current.date(byAdding: .day, value: ahead, to: now)!
                    Button(ahead == 1 ? "Tomorrow" : date.formatted(.dateTime.weekday(.wide).day().month())) {
                        board.update(item.id) { $0.onDay = dayKey(date); $0.weekend = false }
                    }
                }
                Divider()
                Button("The weekend") { board.update(item.id) { $0.weekend = true; $0.onDay = nil } }
            }
            if waitingFor(item, now) != nil {
                Button("Bring to today") { board.update(item.id) { $0.weekend = false; $0.onDay = nil } }
            }
            Button("Edit") { edit(item) }
            Button("Delete", role: .destructive) { board.items.removeAll { $0.id == item.id } }
        }
    }

    /// Short label for a task that is tucked away, e.g. "Sat 26".
    private func waitingFor(_ item: Item, _ now: Date) -> String? {
        guard item.doneDay == nil, board.later(now).contains(item) else { return nil }
        if item.weekend { return "weekend" }
        let parts = (item.onDay ?? "").split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, let date = Calendar.current.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])) else { return nil }
        return date.formatted(.dateTime.weekday(.abbreviated).day())
    }

    private func edit(_ item: Item) {
        finishEdit()
        editText = item.text
        editing = item.id
        DispatchQueue.main.async { focus = item.id }
    }

    private func finishEdit() {
        guard let id = editing else { return }
        editing = nil
        let text = editText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty { board.update(id) { $0.text = text } } // emptied text keeps the old one; delete is explicit
    }

    private var history: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(board.history(now), id: \.date) { day in
                    Text(day.date.formatted(.dateTime.weekday(.abbreviated).day().month())).font(hand(16)).underline()
                    if day.items.isEmpty { Text("—").font(hand(15)).opacity(0.5) }
                    ForEach(day.items) { item in
                        HStack(spacing: 9) {
                            Checkbox(done: true)
                            Text(item.text).font(hand(16))
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension View {
    func plainRow() -> some View {
        listRowInsets(EdgeInsets(top: 3, leading: 0, bottom: 3, trailing: 0))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }
}

final class NoteWindow: NSWindow {
    override var canBecomeKey: Bool { true } // borderless windows refuse typing otherwise

    // The shared text editor paints a white box while typing; keep the paper showing through.
    override func fieldEditor(_ create: Bool, for object: Any?) -> NSText? {
        let editor = super.fieldEditor(create, for: object)
        editor?.drawsBackground = false
        (object as? NSTextField)?.drawsBackground = false
        return editor
    }
}

// Without this the first click on an inactive note only wakes it up.
final class NoteHost: NSHostingView<Note> {
    override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NoteWindow!

    func applicationDidFinishLaunching(_: Notification) {
        window = NoteWindow(contentRect: NSRect(x: 0, y: 0, width: 300, height: 340),
                            styleMask: [.borderless, .resizable], backing: .buffered, defer: false)
        let host = NoteHost(rootView: Note())
        host.sizingOptions = [.minSize]
        window.contentView = host
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.appearance = NSAppearance(named: .aqua) // paper stays paper in dark mode
        // Sits on the desktop: above the icons, below every app window, on every Space.
        window.level = NSWindow.Level(Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        if let screen = NSScreen.main?.visibleFrame {
            window.setFrameOrigin(NSPoint(x: screen.maxX - 330, y: screen.maxY - 370))
        }
        window.setFrameAutosaveName("StickyTodo") // remembers where you put it
        window.makeKeyAndOrderFront(nil)

        if testFile == nil, !UserDefaults.standard.bool(forKey: "askedLogin") {
            UserDefaults.standard.set(true, forKey: "askedLogin")
            try? SMAppService.mainApp.register()
        }
    }
}

// No menu bar is shown, but Cmd+C/V/X/A/Z only work if an Edit menu exists.
let edit = NSMenu(title: "Edit")
for (title, action, key) in [("Undo", Selector(("undo:")), "z"), ("Cut", #selector(NSText.cut(_:)), "x"),
                             ("Copy", #selector(NSText.copy(_:)), "c"), ("Paste", #selector(NSText.paste(_:)), "v"),
                             ("Select All", #selector(NSText.selectAll(_:)), "a")] {
    edit.addItem(withTitle: title, action: action, keyEquivalent: key)
}
let menu = NSMenu()
menu.addItem(NSMenuItem())
menu.items[0].submenu = edit

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.mainMenu = menu
app.setActivationPolicy(.accessory) // no Dock icon
app.run()
