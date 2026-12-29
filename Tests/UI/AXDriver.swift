// Bedient eine fremde App wie ein Mensch: Elemente über die Bedienungshilfen finden, per Maus und Tastatur klicken.
import AppKit
import ApplicationServices

struct AXDriver {
    let app: AXUIElement

    init(pid: pid_t) { app = AXUIElementCreateApplication(pid) }

    func attribute<T>(_ element: AXUIElement, _ name: String) -> T? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success else { return nil }
        return value as? T
    }

    func texts(_ element: AXUIElement) -> [String] {
        ["AXTitle", "AXDescription", "AXValue", "AXPlaceholderValue", "AXHelp"].compactMap {
            let text: String? = attribute(element, $0)
            return text?.isEmpty == false ? text : nil
        }
    }

    func all(from element: AXUIElement? = nil, depth: Int = 0) -> [AXUIElement] {
        let root = element ?? app
        guard depth < 30 else { return [] }
        var children: [AXUIElement] = attribute(root, "AXChildren") ?? []
        if depth == 0 {
            let windows: [AXUIElement] = attribute(root, "AXWindows") ?? []
            children += windows
            if let extras: AXUIElement = axElement(root, "AXExtrasMenuBar") { children.append(extras) }
        }
        return children.flatMap { [$0] + all(from: $0, depth: depth + 1) }
    }

    private func axElement(_ element: AXUIElement, _ name: String) -> AXUIElement? {
        var value: CFTypeRef?
        guard AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success, let value,
              CFGetTypeID(value) == AXUIElementGetTypeID() else { return nil }
        return unsafeDowncast(value, to: AXUIElement.self)
    }

    func find(_ text: String, role: String? = nil) -> AXUIElement? {
        all().first { element in
            if let role, attribute(element, "AXRole") != role { return false }
            return texts(element).contains { $0.localizedCaseInsensitiveContains(text) }
        }
    }

    func wait(_ text: String, role: String? = nil, seconds: Double = 8) -> AXUIElement? {
        let end = Date().addingTimeInterval(seconds)
        repeat {
            if let found = find(text, role: role) { return found }
            pause(0.4)
        } while Date() < end
        return nil
    }

    func frame(_ element: AXUIElement) -> CGRect? {
        var position: CFTypeRef?, size: CFTypeRef?
        AXUIElementCopyAttributeValue(element, "AXPosition" as CFString, &position)
        AXUIElementCopyAttributeValue(element, "AXSize" as CFString, &size)
        guard let position, let size else { return nil }
        var rect = CGRect.zero
        AXValueGetValue(unsafeDowncast(position, to: AXValue.self), .cgPoint, &rect.origin)
        AXValueGetValue(unsafeDowncast(size, to: AXValue.self), .cgSize, &rect.size)
        return rect
    }

    /// Echter Mausklick in die Mitte des Elements
    @discardableResult
    func click(_ text: String, role: String? = "AXButton", seconds: Double = 8) -> Bool {
        guard let element = wait(text, role: role, seconds: seconds), let rect = frame(element) else { return false }
        Input.click(CGPoint(x: rect.midX, y: rect.midY))
        pause(0.7)
        return true
    }

    @discardableResult
    func rightClick(_ text: String) -> Bool {
        guard let element = wait(text), let rect = frame(element) else { return false }
        Input.click(CGPoint(x: rect.midX, y: rect.midY), button: .right)
        pause(0.7)
        return true
    }

    /// Schalter in Formularen tragen ihren Text nicht selbst: über die Position wählen
    func clickLastCheckbox() -> Bool {
        let boxes = all().filter { attribute($0, "AXRole") == "AXCheckBox" }
        guard let last = boxes.last, let rect = frame(last) else { return false }
        Input.click(CGPoint(x: rect.midX, y: rect.midY))
        pause(0.7)
        return true
    }

    func dump() -> String {
        all().prefix(200).map { element in
            let role: String = attribute(element, "AXRole") ?? "?"
            return "\(role) \(texts(element).joined(separator: " | "))"
        }.joined(separator: "\n")
    }
}

enum Input {
    static func click(_ point: CGPoint, button: CGMouseButton = .left) {
        post(CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: point, mouseButton: button))
        pause(0.15)
        let types: [CGEventType] = button == .left ? [.leftMouseDown, .leftMouseUp] : [.rightMouseDown, .rightMouseUp]
        for type in types {
            post(CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: button))
            pause(0.08)
        }
    }

    static func type(_ text: String) {
        for character in text {
            var units = Array(String(character).utf16)
            for down in [true, false] {
                let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: down)
                event?.flags = []   // sonst wirkt ⌃⌥ vom letzten Kürzel noch nach
                event?.keyboardSetUnicodeString(stringLength: units.count, unicodeString: &units)
                post(event)
            }
            pause(0.03)
        }
        pause(0.4)
    }

    static func key(_ code: CGKeyCode, flags: CGEventFlags = []) {
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)
            event?.flags = flags
            post(event)
            pause(0.05)
        }
        pause(0.6)
    }

    private static func post(_ event: CGEvent?) { event?.post(tap: .cghidEventTap) }
}

func pause(_ seconds: Double) { Thread.sleep(forTimeInterval: seconds) }
