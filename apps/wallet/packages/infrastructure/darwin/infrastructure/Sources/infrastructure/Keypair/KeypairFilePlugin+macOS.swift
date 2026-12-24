#if os(macOS)
import AppKit
import FlutterMacOS
import UniformTypeIdentifiers

final class KeypairFilePlugin: KeypairFileApi {
    private let host: () -> NSViewController?
    private var saving = false

    init(host: @escaping () -> NSViewController?) {
        self.host = host
    }

    @MainActor
    func save(filename: String, json: FlutterStandardTypedData) async throws -> Bool {
        guard !saving, let window = host()?.view.window else {
            throw KeypairFileError(code: "unavailable", message: nil, details: nil)
        }
        saving = true
        defer { saving = false }
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = filename
        panel.canCreateDirectories = true
        let response = await panel.beginSheetModal(for: window)
        guard response == .OK, let destination = panel.url else { return false }
        do {
            let file = FileWrapper(regularFileWithContents: json.data)
            file.fileAttributes = [
                FileAttributeKey.type.rawValue: FileAttributeType.typeRegular.rawValue,
                FileAttributeKey.posixPermissions.rawValue: 0o600
            ]
            try file.write(to: destination, options: .atomic, originalContentsURL: nil)
            return true
        } catch {
            throw KeypairFileError(code: "write-failed", message: nil, details: nil)
        }
    }
}
#endif
