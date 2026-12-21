import AppKit
import ApplicationServices

func attr(_ el: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    return AXUIElementCopyAttributeValue(el, name as CFString, &value) == .success ? value : nil
}
func str(_ el: AXUIElement, _ name: String) -> String { attr(el, name) as? String ?? "" }
func children(_ el: AXUIElement) -> [AXUIElement] { attr(el, "AXChildren") as? [AXUIElement] ?? [] }
func cls(_ el: AXUIElement, _ prefix: String) -> Bool {
    (attr(el, "AXDOMClassList") as? [String] ?? []).contains { $0.hasPrefix(prefix) }
}
func role(_ el: AXUIElement) -> String { str(el, "AXRole") }
func title(_ el: AXUIElement) -> String { str(el, "AXTitle") }
func label(_ el: AXUIElement) -> String {
    let t = title(el)
    return t.isEmpty ? str(el, "AXDescription") : t
}
func dom(_ el: AXUIElement) -> String { str(el, "AXDOMIdentifier") }

func first(_ el: AXUIElement, _ match: (AXUIElement) -> Bool, depth: Int = 50) -> AXUIElement? {
    guard depth >= 0 else { return nil }
    if match(el) { return el }
    for child in children(el) {
        if let found = first(child, match, depth: depth - 1) { return found }
    }
    return nil
}
// Matches at the current level stop descent, so a reference row's own nested
// outline cannot accidentally contribute additional reference rows.
func outer(_ el: AXUIElement, _ match: (AXUIElement) -> Bool, depth: Int = 35) -> [AXUIElement] {
    guard depth >= 0 else { return [] }
    if match(el) { return [el] }
    return children(el).flatMap { outer($0, match, depth: depth - 1) }
}
func press(_ el: AXUIElement) -> Bool {
    AXUIElementPerformAction(el, kAXPressAction as CFString) == .success
}
func selected(_ el: AXUIElement) -> Bool {
    (attr(el, "AXValue") as? NSNumber)?.boolValue == true
}
func output(_ object: [String: Any]) {
    let data = try! JSONSerialization.data(withJSONObject: object, options: [.sortedKeys, .withoutEscapingSlashes])
    print(String(decoding: data, as: UTF8.self))
}
func fail(_ reason: String) -> Never {
    output(["complete": false, "error": reason])
    exit(1)
}
func validID(_ s: String) -> Bool {
    s.range(of: "^[A-Za-z0-9_-]{1,80}$", options: .regularExpression) != nil
}

let args = Array(CommandLine.arguments.dropFirst())
guard args == ["tabs"] || (args.count == 3 && args[0] == "scan" && validID(args[1]) && Int(args[2]) != nil)
    else { fail("Usage: refs tabs | refs scan NODE_ID PREVIOUS_TAB_COUNT") }
guard AXIsProcessTrusted() else { fail("macOS Accessibility permission is required for the process running Pi.") }
guard let app = NSWorkspace.shared.runningApplications.first(where: { $0.localizedName == "Tana Outliner" })
    else { fail("Tana Outliner Desktop is not running.") }

let ax = AXUIElementCreateApplication(app.processIdentifier)
AXUIElementSetMessagingTimeout(ax, 0.5)
_ = AXUIElementSetAttributeValue(ax, "AXManualAccessibility" as CFString, kCFBooleanTrue)
func window() -> AXUIElement? {
    (attr(ax, "AXWindows") as? [AXUIElement])?.first
}
func tabs(_ w: AXUIElement) -> [AXUIElement] {
    outer(w, { role($0) == "AXRadioButton" && cls($0, "WindowTabs-module_windowTabsItem") }, depth: 22)
}
func retryDelay() { Thread.sleep(forTimeInterval: 0.12) }

if args[0] == "tabs" {
    for _ in 0..<18 {
        if let w = window(), first(w, { role($0) == "AXWebArea" }, depth: 14) != nil {
            let ts = tabs(w)
            if !ts.isEmpty { output(["count": ts.count]); exit(0) }
        }
        retryDelay()
    }
    fail("Tana's tab bar was not accessible. Open the desktop window and retry.")
}

let id = args[1], previous = Int(args[2])!
guard previous >= 1 else { fail("Invalid prior tab count.") }
var didSelect = false
var expanded = false
var morePresses = 0
var lastMoreRowCount = -1
var emptyReads = 0
var seenCount: Int?
var lastRows: [[String: Any]] = []
var status = "Could not verify a newly opened tab for this node."
let deadline = Date().addingTimeInterval(5)

func finish(_ count: Int?, _ complete: Bool, _ reason: String? = nil) -> Never {
    let ids = Array(Set(lastRows.compactMap { $0["id"] as? String })).sorted()
    var result: [String: Any] = [
        "nodeId": id, "complete": complete, "ids": ids, "rows": lastRows,
        "source": "Tana Outliner References"
    ]
    if let count = count { result["uiCount"] = count }
    if let reason = reason { result["error"] = reason }
    if complete, let w = window() {
        let ts = tabs(w)
        if ts.count == previous + 1, let last = ts.last, selected(last),
           first(w, { dom($0) == "pane_" + id }, depth: 32) != nil,
           let group = attr(last, "AXParent"), CFGetTypeID(group) == AXUIElementGetTypeID(),
           let close = children(group as! AXUIElement).first(where: { role($0) == "AXButton" && label($0) == "Close tab" }) {
            result["temporaryTabClosed"] = press(close)
        }
    }
    output(result)
    exit(complete ? 0 : 1)
}

while Date() < deadline {
    guard let w = window() else { retryDelay(); continue }
    let ts = tabs(w)
    guard ts.count == previous + 1, let last = ts.last else {
        status = "Expected exactly one new Tana tab. No reference count verified."
        retryDelay(); continue
    }
    if !selected(last) {
        if didSelect { retryDelay(); continue }
        didSelect = press(last)
        retryDelay(); continue
    }
    guard let panel = first(w, { dom($0) == "pane_" + id }, depth: 32),
          let header = first(panel, { role($0) == "AXHeading" && cls($0, "NodePanelHeaderTitle-module_heading") }, depth: 15),
          first(header, { dom($0) == id && cls($0, "wrapEditableAndMenu") }, depth: 7) != nil
        else { status = "Selected tab could not be verified against the requested node ID."; retryDelay(); continue }

    guard let refs = first(panel, { cls($0, "References-module_el") }, depth: 18) else {
        status = "References section has not appeared."
        emptyReads += 1
        // A fully identified, freshly opened panel omits the section at zero.
        if emptyReads >= 5 && seenCount == nil { finish(0, true) }
        retryDelay(); continue
    }
    emptyReads = 0
    guard let heading = children(refs).first(where: { role($0) == "AXHeading" }),
          let count = Int(title(heading).components(separatedBy: " ").first?.replacingOccurrences(of: ",", with: "") ?? "")
        else { status = "Could not parse the app's References count."; retryDelay(); continue }
    seenCount = count
    if count == 0 { finish(0, true) }

    let sections = outer(refs, { cls($0, "ReferenceSection-module_referenceSection") }, depth: 12)
    if sections.isEmpty, !expanded {
        // Expand the reference section itself, not the referenced outlines.
        if let toggle = first(heading, { cls($0, "ExpandableSection-module_title") }, depth: 4) {
            expanded = press(toggle)
        }
        if !expanded { expanded = press(heading) }
        retryDelay(); continue
    }

    lastRows = sections.flatMap { section -> [[String: Any]] in
        let name = first(section, { role($0) == "AXHeading" }, depth: 5).map(title) ?? ""
        return outer(section, { cls($0, "ReferenceSection-module_refListItem") }, depth: 12).map { row in
            let item = first(row, { cls($0, "ReferenceSection-module_nodeAndButton") }, depth: 7) ?? row
            let editor = first(item, { cls($0, "wrapEditableAndMenu") && !dom($0).isEmpty }, depth: 12)
            let path = editor.map(dom) ?? ""
            let nodeID = path.split(separator: "|", omittingEmptySubsequences: false).last.map(String.init) ?? ""
            var record: [String: Any] = ["section": name]
            if validID(nodeID), nodeID != id { record["id"] = nodeID }
            if record["id"] == nil {
                record["unresolved"] = true
            }
            return record
        }
    }

    if lastRows.count == count, lastRows.allSatisfy({ $0["id"] != nil }) {
        finish(count, true)
    }
    status = "Only \(lastRows.filter { $0["id"] != nil }.count) of \(count) displayed references resolved."
    if lastRows.count < count, lastRows.count > lastMoreRowCount, morePresses < 8,
       let more = first(refs, { role($0) == "AXButton" && ["Show more", "Load more", "Show more references", "Load more references"].contains(label($0)) }, depth: 12),
       press(more) {
        morePresses += 1
        lastMoreRowCount = lastRows.count
    }
    retryDelay()
}
finish(seenCount, false, status)
