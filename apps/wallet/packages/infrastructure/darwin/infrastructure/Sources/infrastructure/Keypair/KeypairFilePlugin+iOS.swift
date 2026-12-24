#if os(iOS)
import Flutter
import UIKit

final class KeypairFilePlugin: NSObject, KeypairFileApi, UIDocumentPickerDelegate {
    private let host: () -> UIViewController?
    private var pending: CheckedContinuation<Bool, Never>?
    // A terminated process cannot run defer. Clear only our staging area on the next launch.
    private static let stagingRoot: URL = {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("KeypairExports", isDirectory: true)
        try? FileManager.default.removeItem(at: url)
        return url
    }()

    init(host: @escaping () -> UIViewController?) {
        self.host = host
        super.init()
        _ = Self.stagingRoot
    }

    @MainActor
    func save(filename: String, json: FlutterStandardTypedData) async throws -> Bool {
        guard pending == nil, let presenter = host(), presenter.viewIfLoaded?.window != nil,
              presenter.presentedViewController == nil,
              (filename as NSString).lastPathComponent == filename, filename.hasSuffix(".json") else {
            throw KeypairFileError(code: "unavailable", message: nil, details: nil)
        }
        let dir = Self.stagingRoot.appendingPathComponent(UUID().uuidString, isDirectory: true)
        let file = dir.appendingPathComponent(filename)
        defer { try? FileManager.default.removeItem(at: dir) }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true,
                attributes: [.posixPermissions: 0o700, .protectionKey: FileProtectionType.complete])
            try json.data.write(to: file, options: [.withoutOverwriting, .completeFileProtection])
        } catch {
            throw KeypairFileError(code: "write-failed", message: nil, details: nil)
        }
        let picker = UIDocumentPickerViewController(forExporting: [file], asCopy: true)
        picker.delegate = self
        picker.modalPresentationStyle = .fullScreen
        return await withCheckedContinuation { continuation in
            pending = continuation
            presenter.present(picker, animated: true)
        }
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        finish(!urls.isEmpty)
    }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        finish(false)
    }

    private func finish(_ saved: Bool) {
        let continuation = pending
        pending = nil
        continuation?.resume(returning: saved)
    }
}
#endif
