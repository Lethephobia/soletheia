#if os(iOS)
import Flutter
#elseif os(macOS)
import FlutterMacOS
#endif

public final class InfrastructurePlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #elseif os(macOS)
        let messenger = registrar.messenger
        #endif
        SecureClipboardApiSetup.setUp(binaryMessenger: messenger, api: SecureClipboardPlugin())
        let files = KeypairFilePlugin { registrar.viewController }
        KeypairFileApiSetup.setUp(binaryMessenger: messenger, api: files)
    }
}
