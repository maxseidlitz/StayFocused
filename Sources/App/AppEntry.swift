import AppKit

#if !SCREENSHOTS   // Tests/Screenshots.swift bringt einen eigenen Start mit
@main
enum Main {
    static func main() {
        let app = NSApplication.shared
        let controller = Controller()
        app.delegate = controller
        app.setActivationPolicy(.accessory)
        app.run()
    }
}
#endif
