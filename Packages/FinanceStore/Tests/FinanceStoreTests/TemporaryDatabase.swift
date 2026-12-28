@testable import FinanceStore
import Foundation

/// A database file in its own temporary folder, deleted when the test ends.
final class TemporaryDatabase {
    let url: URL
    let key: DatabaseKey
    private let folder: URL

    init() throws {
        folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        url = folder.appending(path: "test.sqlite")
        key = try Self.randomKey()
    }

    deinit {
        try? FileManager.default.removeItem(at: folder)
    }

    func open() throws -> EncryptedDatabase {
        try EncryptedDatabase(at: url, key: key)
    }

    /// Whether this process still has the file open. macOS gives the path of each open file.
    var isOpen: Bool {
        (0 ..< getdtablesize()).contains { descriptor in
            var path = [UInt8](repeating: 0, count: Int(MAXPATHLEN))
            guard fcntl(descriptor, F_GETPATH, &path) != -1 else { return false }
            return String(bytes: path, encoding: .utf8)?.contains(folder.lastPathComponent) == true
        }
    }

    static func randomKey() throws -> DatabaseKey {
        try DatabaseKey(bytes: (0 ..< DatabaseKey.byteCount).map { _ in UInt8.random(in: .min ... .max) })
    }
}
