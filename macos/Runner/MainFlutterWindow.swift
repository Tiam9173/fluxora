import Cocoa
import FlutterMacOS
import window_manager
import LaunchAtLogin

class MainFlutterWindow: NSWindow {
    override func awakeFromNib() {
        let flutterViewController = FlutterViewController()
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
