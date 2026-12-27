import AppKit
import Carbon.HIToolbox // system-wide shortcut without asking for Accessibility access
import Combine
import ServiceManagement
import SwiftUI

let testFile = ProcessInfo.processInfo.environment["STICKY_FILE"] // for trying it without touching real tasks
let fileURL = testFile.map { URL(fileURLWithPath: $0) }
    ?? URL.applicationSupportDirectory.appending(path: "StickyTodo/tasks.json")

let ink = Color(red: 0.11, green: 0.17, blue: 0.40)
func hand(_ size: CGFloat) -> Font { .custom("Bradley Hand", size: size) }

// Letters a touch tighter, words further apart. Kern is the gap added after a character.
let letterKern: CGFloat = -0.1
let wordKern: CGFloat = 3

func spaced(_ string: String) -> AttributedString {
    var out = AttributedString(string)
    out.kern = letterKern
    for i in out.characters.indices where out.characters[i] == " " {
        out[i..<out.characters.index(after: i)].kern = wordKern
    }
    return out
}

/// The same spacing on whatever is being typed right now.
func respace(_ editor: NSTextView) {
    guard let storage = editor.textStorage else { return }
    let string = storage.string as NSString
    storage.addAttribute(.kern, value: letterKern, range: NSRange(location: 0, length: string.length))
    for i in 0..<string.length where string.character(at: i) == 32 {
        storage.addAttribute(.kern, value: wordKern, range: NSRange(location: i, length: 1))
    }
}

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

/// Crosses out every line of a wrapped task, not just the middle of the block.
struct Struck: TextRenderer {
    let on: Bool
    func draw(layout: Text.Layout, in context: inout GraphicsContext) {
        for line in layout {
            context.draw(line)
            guard on else { continue }
            let pen = Pen(points: [.init(x: 0, y: 0.62), .init(x: 0.35, y: 0.54), .init(x: 0.7, y: 0.6), .init(x: 1.02, y: 0.48)])
            context.stroke(pen.path(in: line.typographicBounds.rect), with: .color(ink), lineWidth: 1.3)
        }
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
        .frame(width: 22, height: 20) // the whole box is clickable, not just its pen lines
        .contentShape(Rectangle())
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

extension Notification.Name { static let quickAdd = Notification.Name("quickAdd") }

private func endQuickAdd() { (NSApp.delegate as? AppDelegate)?.endQuickAdd(goBack: true) }

struct Note: View {
    @AppStorage("pinned") private var pinned = false
    @State private var board = Board.load(fileURL)
    @State private var now = Date()
    @State private var draft = ""
    @State private var showHistory = false
    @State private var showLater = false
    @State private var editing: UUID?
    @State private var editText = ""
    @State private var hovered: UUID?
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
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .onReceive(clock) { now = $0 }
        .onReceive(NotificationCenter.default.publisher(for: NSText.didChangeNotification)) { ($0.object as? NSTextView).map(respace) }
        .onReceive(NSWorkspace.shared.notificationCenter.publisher(for: NSWorkspace.didWakeNotification)) { _ in now = Date() }
        .onChange(of: board.items) { saveFailed = (try? board.save(fileURL)) == nil }
        .onAppear { focus = addField }
        .onReceive(NotificationCenter.default.publisher(for: .quickAdd)) { _ in
            finishEdit()
            showHistory = false
            focus = nil
            // shortcut: does not scroll to the field, add that if the list outgrows the note.
            DispatchQueue.main.async { focus = addField }
        }
    }

    private var header: some View {
        HStack {
            Text(spaced(showHistory ? "last 7 days" : now.formatted(.dateTime.weekday(.wide).day().month())))
                .font(hand(20))
                .underline()
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(DragArea())
            Button {
                pinned.toggle()
                NSApp.windows.compactMap { $0 as? NoteWindow }.forEach { $0.pin(pinned) }
            } label: {
                Image(systemName: pinned ? "pin.fill" : "pin")
                    .rotationEffect(.degrees(pinned ? 0 : 45))
                    .opacity(pinned ? 1 : 0.5)
                    .frame(width: 20, height: 20)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help(pinned ? "Unpin: back to the desktop" : "Pin on top of all apps")
            .accessibilityLabel(pinned ? "Unpin note" : "Pin note on top")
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

            TextField("", text: $draft, prompt: Text(spaced("+ write a task…")).foregroundStyle(ink.opacity(0.45)), axis: .vertical) // wraps; Return still adds
                .textFieldStyle(.plain)
                .font(hand(17))
                .focused($focus, equals: addField)
                .onSubmit { board.add(draft); draft = ""; focus = addField; endQuickAdd() }
                .onExitCommand { endQuickAdd() }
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
        return HStack(alignment: .top, spacing: 6) {
            Button { board.update(item.id) { $0.doneDay = done ? nil : dayKey(Date()) } } label: {
                Checkbox(done: done)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(done ? "Untick \(item.text)" : "Tick \(item.text)")

            if editing == item.id {
                TextField("", text: $editText, axis: .vertical)
                    .textFieldStyle(.plain)
                    .font(hand(17))
                    .focused($focus, equals: item.id)
                    .onSubmit { finishEdit() }
                    .onExitCommand { finishEdit() }
                    .onChange(of: editText) { save(item.id) } // nothing lost if the app quits mid-edit
                    .onChange(of: focus) { if focus != item.id { finishEdit() } }
            } else {
                Text(spaced(item.text))
                    .font(hand(17))
                    .fixedSize(horizontal: false, vertical: true)
                    .opacity(done ? 0.55 : 1)
                    .textRenderer(Struck(on: done))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { edit(item) } // dragging is done from the handle, which this does not cover
                if let when = waitingFor(item, now) {
                    Text(when).font(hand(13)).opacity(0.55)
                }
            }

            Menu { actions(item, now) } label: { Image(systemName: "ellipsis") }
                .menuStyle(.button)
                .buttonStyle(.plain)
                .menuIndicator(.hidden)
                .frame(width: 18, height: 20)
                .opacity(hovered == item.id ? 0.7 : 0)
                .accessibilityLabel("Options for \(item.text)")
            Image(systemName: "line.3.horizontal") // drag handle: keep it free of gestures
                .font(.system(size: 10))
                .frame(width: 16, height: 20)
                .contentShape(Rectangle())
                .opacity(hovered == item.id ? 0.7 : 0)
                .help("Drag to reorder")
        }
        .plainRow()
        .onHover { inside in
            if inside { hovered = item.id } else if hovered == item.id { hovered = nil }
        }
        .contextMenu { actions(item, now) }
    }

    @ViewBuilder private func actions(_ item: Item, _ now: Date) -> some View {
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
            Button("Delete", role: .destructive) { board.items.removeAll { $0.id == item.id } }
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
        DispatchQueue.main.async {
            focus = item.id
            cursorToEnd()
        }
    }

    /// macOS selects everything on focus, so typing would replace the task. Wait for the editor, then move to the end.
    private func cursorToEnd(tries: Int = 20) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.02) {
            // Ask our own window: NSApp.keyWindow is nil while another app is still active.
            if let editor = NSApp.windows.lazy.compactMap({ $0 as? NoteWindow }).first?.firstResponder as? NSTextView,
               editor.string == editText, editor.selectedRange().length > 0 {
                editor.moveToEndOfDocument(nil)
                respace(editor)
            } else if tries > 0 {
                cursorToEnd(tries: tries - 1)
            }
        }
    }

    /// An emptied field keeps the old text; deleting is explicit.
    private func save(_ id: UUID) {
        let text = editText.trimmingCharacters(in: .whitespacesAndNewlines)
        if editing == id, !text.isEmpty { board.update(id) { $0.text = text } }
    }

    private func finishEdit() {
        if let id = editing { save(id) }
        editing = nil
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
                            Text(spaced(item.text)).font(hand(16))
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

    /// Pinned: floats over every app, full-screen ones too. Unpinned: lies on the desktop, above the icons.
    func pin(_ on: Bool) {
        level = on ? .floating : NSWindow.Level(Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        collectionBehavior = on ? [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
                                : [.canJoinAllSpaces, .stationary, .ignoresCycle]
    }
}

// Without this the first click on an inactive note only wakes it up.
final class NoteHost: NSHostingView<Note> {
    override func acceptsFirstMouse(for _: NSEvent?) -> Bool { true }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NoteWindow!
    private var quick = false
    private var returnTo: NSRunningApplication?

    /// Control-Option-N from any app: bring the note up, ready to type.
    func quickAdd() {
        if !quick { returnTo = NSWorkspace.shared.frontmostApplication }
        quick = true
        window.pin(true)
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        NotificationCenter.default.post(name: .quickAdd, object: nil)
    }

    /// Put the note back where it lives, and go back to what you were doing.
    func endQuickAdd(goBack: Bool) {
        guard quick else { return }
        quick = false
        window.pin(UserDefaults.standard.bool(forKey: "pinned"))
        if goBack { returnTo?.activate() }
    }

    func applicationDidResignActive(_: Notification) { endQuickAdd(goBack: false) }

    private func registerShortcut() {
        var pressed = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            (NSApp.delegate as? AppDelegate)?.quickAdd()
            return noErr
        }, 1, &pressed, nil, nil)
        var key: EventHotKeyRef?
        let status = RegisterEventHotKey(UInt32(kVK_ANSI_N), UInt32(controlKey | optionKey),
                                         EventHotKeyID(signature: 0x4348_4954, id: 1), GetApplicationEventTarget(), 0, &key)
        if status != noErr { NSLog("Control-Option-N is not available: \(status)") }
    }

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
        window.pin(UserDefaults.standard.bool(forKey: "pinned"))
        if let screen = NSScreen.main?.visibleFrame {
            window.setFrameOrigin(NSPoint(x: screen.maxX - 330, y: screen.maxY - 370))
        }
        window.setFrameAutosaveName("StickyTodo") // remembers where you put it
        window.makeKeyAndOrderFront(nil)
        registerShortcut()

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
