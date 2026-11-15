#if os(iOS)
import Flutter
import UIKit
import UniformTypeIdentifiers
#elseif os(macOS)
import AppKit
import FlutterMacOS
#endif

public final class SecureClipboardPlugin: NSObject, FlutterPlugin, SecureClipboardApi {
    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #else
        let messenger = registrar.messenger
        #endif
        SecureClipboardApiSetup.setUp(binaryMessenger: messenger, api: SecureClipboardPlugin())
    }

    func copy(text: String, expiresInMilliseconds: Int64) throws {
        let lifetime = TimeInterval(expiresInMilliseconds) / 1000
        #if os(iOS)
        UIPasteboard.general.setItems([[UTType.utf8PlainText.identifier: text]], options: [
            .localOnly: true,
            .expirationDate: Date(timeIntervalSinceNow: lifetime)
        ])
        #elseif os(macOS)
        let item = NSPasteboardItem()
        guard item.setData(Data(), forType: .init("org.nspasteboard.ConcealedType")),
              item.setData(Data(), forType: .init("org.nspasteboard.TransientType")),
              item.setString(text, forType: .string) else {
            throw PigeonError(code: "copy-failed", message: nil, details: nil)
        }
        let pasteboard = NSPasteboard.general
        pasteboard.prepareForNewContents(with: .currentHostOnly)
        guard pasteboard.writeObjects([item]) else {
            throw PigeonError(code: "copy-failed", message: nil, details: nil)
        }
        let generation = pasteboard.changeCount
        DispatchQueue.main.asyncAfter(deadline: .now() + lifetime) {
            if pasteboard.changeCount == generation {
                pasteboard.clearContents()
            }
        }
        #endif
    }
}
