import Foundation
import SQLite

/// An open connection to the encrypted database file.
public final class EncryptedDatabase {
    let connection: Connection

    /// Opens the database at `url`, or creates it if the file doesn't exist.
    public convenience init(at url: URL, key: DatabaseKey) throws {
        try self.init(connection: Connection(url.path), key: key)
    }

    /// Separate from `init(at:key:)` so that a test can pass a connection without encryption.
    init(connection: Connection, key: DatabaseKey) throws {
        self.connection = connection
        do {
            // Also reads from the file, so a wrong key fails here and not later.
            try connection.key(key.sqlCipherLiteral)
        } catch let Result.error(_, code) where code == Self.notADatabase {
            throw StoreError.wrongKey
        }
        // Plain SQLite ignores this question and gives no version.
        guard connection.cipherVersion?.isEmpty == false else {
            try? connection.close()
            throw StoreError.encryptionUnavailable
        }
    }

    /// The number of migrations applied so far. 0 means none.
    public var schemaVersion: Int {
        get throws { try MigrationRunner.schemaVersion(of: connection) }
    }

    /// Brings the database up to the schema this version of the app needs.
    public func migrate() throws {
        try MigrationRunner(migrations: Migration.all).run(on: connection)
    }

    public func close() throws {
        try connection.close()
    }

    /// SQLite's `SQLITE_NOTADB` error code.
    private static let notADatabase: Int32 = 26
}
