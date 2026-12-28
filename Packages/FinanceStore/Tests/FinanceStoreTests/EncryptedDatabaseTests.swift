@testable import FinanceStore
import Foundation
import SQLCipher
import SQLite
import Testing

struct EncryptedDatabaseTests {
    private let file: TemporaryDatabase

    /// Runs before every test, like a pytest fixture: each test gets its own file.
    init() throws {
        file = try TemporaryDatabase()
        let database = try file.open()
        try database.connection.execute("CREATE TABLE note (text TEXT); INSERT INTO note VALUES ('synthetic')")
        try database.close()
    }

    @Test("GH-4.2: reopens with the same key")
    func reopensWithTheSameKey() throws {
        let database = try file.open()

        #expect(try database.connection.scalar("SELECT text FROM note") as? String == "synthetic")
    }

    @Test("GH-4.2: fails to open with a wrong key")
    func failsWithAWrongKey() throws {
        let wrongKey = try TemporaryDatabase.randomKey()

        #expect(throws: StoreError.wrongKey) {
            try EncryptedDatabase(at: file.url, key: wrongKey)
        }
    }

    @Test("GH-4.2: the file has no plain-SQLite header and no readable content")
    func fileIsNotPlainSQLite() throws {
        let content = try Data(contentsOf: file.url)

        #expect(!content.isEmpty)
        #expect(!content.starts(with: Data("SQLite format 3".utf8)))
        #expect(content.range(of: Data("synthetic".utf8)) == nil)
    }

    @Test("GH-4.2: SQLCipher is active, not the plain SQLite in macOS")
    func usesSQLCipher() throws {
        #expect(try file.open().connection.cipherVersion?.isEmpty == false)
    }

    @Test("GH-4.2: refuses to open and closes the connection if SQLCipher isn't active")
    func failsWithoutSQLCipher() throws {
        let connection = try Connection(file.url.path)
        // Makes SQLite skip `PRAGMA cipher_version`, so it gives no version, like plain SQLite.
        sqlite3_set_authorizer(connection.handle, { _, action, name, _, _, _ in
            let asksForVersion = action == SQLITE_PRAGMA && name.map { String(cString: $0) } == "cipher_version"
            return asksForVersion ? SQLITE_IGNORE : SQLITE_OK
        }, nil)
        #expect(file.isOpen)

        #expect(throws: StoreError.encryptionUnavailable) {
            try EncryptedDatabase(connection: connection, key: file.key)
        }
        #expect(!file.isOpen)
    }
}

struct DatabaseKeyTests {
    @Test(arguments: [0, 31, 33])
    func rejectsAnyLengthOtherThan32Bytes(count: Int) {
        #expect(throws: StoreError.invalidKeyLength) {
            try DatabaseKey(bytes: Array(repeating: 7, count: count))
        }
    }

    @Test func isPassedToSQLCipherAsARawKey() throws {
        let key = try DatabaseKey(bytes: Array(0 ..< 32))

        #expect(key.sqlCipherLiteral == "x'000102030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f'")
    }

    @Test func isHiddenWhenPrinted() throws {
        let key = try DatabaseKey(bytes: Array(repeating: 0xCD, count: 32))
        var dumped = ""
        dump(key, to: &dumped)

        for text in ["\(key)", String(reflecting: key), dumped] {
            #expect(!text.contains("205"))
            #expect(!text.contains("cd"))
        }
    }
}
