import Cocoa
import FlutterMacOS
import window_manager
import LaunchAtLogin

private final class QuickControlPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
    var onClose: (() -> Void)?
    override func performClose(_ sender: Any?) { onClose?() }
}

class MainFlutterWindow: NSWindow {
    private var quickPanel: QuickControlPanel?

    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
        let engine = flutterViewController.engine
        // Flutter 3.47.4 assigns additional IDs only in multi-view mode.
        // Keep the implicit controller for runApp and legacy plugins. Before
        // loading its view, release and restore that slot around the opt-in.
        let enableViews = NSSelectorFromString("enableMultiView")
        if engine.responds(to: enableViews), !flutterViewController.isViewLoaded {
            engine.viewController = nil
            engine.perform(enableViews)
            engine.viewController = flutterViewController
            registerQuickControl(engine)
        }
        let windowFrame = self.frame
        self.contentViewController = flutterViewController
        self.setFrame(windowFrame, display: true)

        FlutterMethodChannel(
            name: "launch_at_startup", binaryMessenger: flutterViewController.engine.binaryMessenger
        )
        .setMethodCallHandler { (_ call: FlutterMethodCall, result: @escaping FlutterResult) in
            switch call.method {
            case "launchAtStartupIsEnabled":
                result(LaunchAtLogin.isEnabled)
            case "launchAtStartupSetEnabled":
                if let arguments = call.arguments as? [String: Any] {
                    LaunchAtLogin.isEnabled = arguments["setEnabledValue"] as! Bool
                }
                result(nil)
            default:
                result(FlutterMethodNotImplemented)
            }
        }

        RegisterGeneratedPlugins(registry: flutterViewController)

        FlutterMethodChannel(
            name: "fluxora/localization",
            binaryMessenger: flutterViewController.engine.binaryMessenger
        ).setMethodCallHandler { call, result in
            guard call.method == "updateMenu",
                  let labels = call.arguments as? [String: String] else {
                result(FlutterMethodNotImplemented)
                return
            }
            func update(_ menu: NSMenu) {
                for item in menu.items {
                    if let identifier = item.identifier?.rawValue,
                       identifier.hasPrefix("fluxora."),
                       let title = labels[identifier] {
                        item.title = title
                        item.submenu?.title = title
                    }
                    if let submenu = item.submenu { update(submenu) }
                }
            }
            if let menu = NSApp.mainMenu { update(menu) }
            result(nil)
        }

        FlutterMethodChannel(
            name: "fluxora/application_icon",
            binaryMessenger: flutterViewController.engine.binaryMessenger
        ).setMethodCallHandler { call, result in
            guard call.method == "read" else {
                result(FlutterMethodNotImplemented)
                return
            }
            guard let arguments = call.arguments as? [String: Any],
                  let path = arguments["path"] as? String,
                  path.hasPrefix("/"), path.utf8.count <= 4096,
                  !path.contains("\0") else {
                result(nil)
                return
            }
            DispatchQueue.global(qos: .utility).async {
                let data = autoreleasepool { MainFlutterWindow.applicationIcon(path) }
                DispatchQueue.main.async {
                    result(data.map { FlutterStandardTypedData(bytes: $0) })
                }
            }
        }

        super.awakeFromNib()
    }

    private func registerQuickControl(_ engine: FlutterEngine) {
        let channel = FlutterMethodChannel(
            name: "fluxora/quick_control_window", binaryMessenger: engine.binaryMessenger
        )
        channel.setMethodCallHandler { [weak self, weak engine] call, result in
            guard let self = self, let engine = engine else {
                result(FlutterMethodNotImplemented)
                return
            }
            if call.method == "hide" {
                self.quickPanel?.orderOut(nil)
                result(true)
                return
            }
            guard call.method == "show" else {
                result(FlutterMethodNotImplemented)
                return
            }
            // The current engine only publishes semantics for the main view.
            // Use the accessible in-app panel while VoiceOver is enabled.
            if NSWorkspace.shared.isVoiceOverEnabled {
                result(nil)
                return
            }
            let cursor = NSEvent.mouseLocation
            guard let area = (NSScreen.screens.first { $0.frame.contains(cursor) }
                ?? self.screen ?? NSScreen.main)?.visibleFrame else {
                result(nil)
                return
            }
            let width = min(400, area.width - 16)
            let height = min(660, area.height - 16)
            guard width >= 320, height >= 360 else {
                result(nil)
                return
            }
            let frame = NSRect(
                x: max(area.minX + 8, min(cursor.x - width / 2, area.maxX - width - 8)),
                y: area.maxY - height - 8, width: width, height: height
            )
            if self.quickPanel == nil {
                let panel = QuickControlPanel(
                    contentRect: frame, styleMask: [.borderless], backing: .buffered, defer: false
                )
                let controller = FlutterViewController(engine: engine, nibName: nil, bundle: nil)
                controller.backgroundColor = .clear
                panel.contentViewController = controller
                panel.isReleasedWhenClosed = false
                panel.isOpaque = false
                panel.backgroundColor = .clear
                panel.level = .floating
                panel.hidesOnDeactivate = false
                panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
                panel.onClose = { [weak controller] in
                    if let id = controller?.viewIdentifier {
                        channel.invokeMethod("close", arguments: id)
                    }
                }
                self.quickPanel = panel
            }
            guard let panel = self.quickPanel,
                  let controller = panel.contentViewController as? FlutterViewController else {
                result(nil)
                return
            }
            panel.setFrame(frame, display: true)
            NSApp.activate(ignoringOtherApps: true)
            panel.makeKeyAndOrderFront(nil)
            result(controller.viewIdentifier)
        }
    }

    // Resolve only the observed executable's owning bundle; never search by name.
    private static func applicationIcon(_ path: String) -> Data? {
        guard FileManager.default.fileExists(atPath: path) else { return nil }
        let components = URL(fileURLWithPath: path).standardizedFileURL.pathComponents
        guard let index = components.firstIndex(where: { $0.hasSuffix(".app") }) else {
            return nil
        }
        let bundlePath = NSString.path(withComponents: Array(components.prefix(index + 1)))
        guard Bundle(path: bundlePath) != nil else { return nil }
        let image = NSWorkspace.shared.icon(forFile: bundlePath)
        var rect = NSRect(x: 0, y: 0, width: 96, height: 96)
        guard let source = image.cgImage(forProposedRect: &rect, context: nil, hints: nil),
              let bitmap = CGContext(data: nil, width: 96, height: 96,
                  bitsPerComponent: 8, bytesPerRow: 96 * 4,
                  space: CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        bitmap.interpolationQuality = .high
        bitmap.draw(source, in: CGRect(x: 0, y: 0, width: 96, height: 96))
        guard let scaled = bitmap.makeImage() else { return nil }
        return NSBitmapImageRep(cgImage: scaled).representation(using: .png, properties: [:])
    }

    override public func order(_ place: NSWindow.OrderingMode, relativeTo otherWin: Int) {
        super.order(place, relativeTo: otherWin)
        hiddenWindowAtLaunch()
    }
}
