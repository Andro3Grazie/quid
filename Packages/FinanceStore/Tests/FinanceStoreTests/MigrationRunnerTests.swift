@testable import FinanceStore
import Foundation
import SQLite
import Testing

/// These migrations exist only in the tests. The app's own list is `Migration.all`.
struct MigrationRunnerTests {
    private let createPet = Migration(sql: "CREATE TABLE pet (name TEXT)")
    private let addAge = Migration(sql: "ALTER TABLE pet ADD COLUMN age INTEGER")
    private let file: TemporaryDatabase
    private let database: EncryptedDatabase

    init() throws {
        file = try TemporaryDatabase()
        database = try file.open()
    }

    @Test("GH-4.3: applies version 1 and records it")
    func appliesVersion1() throws {
        try run([createPet])

        #expect(try database.schemaVersion == 1)
        #expect(try tableCount() == 1)
    }

    @Test("GH-4.3: the version is still there after reopening")
    func versionIsStoredInTheFile() throws {
        try run([createPet])
        try database.close()

        #expect(try file.open().schemaVersion == 1)
    }

    @Test("GH-4.3: a second run changes nothing")
    func secondRunChangesNothing() throws {
        try run([createPet])
        let before = try Data(contentsOf: file.url)

        try run([createPet])

        #expect(try Data(contentsOf: file.url) == before)
        #expect(try database.schemaVersion == 1)
    }

    @Test("GH-4.3: applies only the migrations that are missing")
    func appliesOnlyMissingMigrations() throws {
        try run([createPet])
        try database.connection.execute("INSERT INTO pet VALUES ('Rex')")

        try run([createPet, addAge])

        #expect(try database.schemaVersion == 2)
        #expect(try database.connection.scalar("SELECT name FROM pet WHERE age IS NULL") as? String == "Rex")
    }

    @Test("GH-4.3: a failing migration leaves the database unchanged")
    func failingMigrationIsRolledBack() throws {
        let failsHalfway = Migration(sql: "CREATE TABLE pet (name TEXT); INSERT INTO missing VALUES (1)")

        #expect(throws: (any Error).self) { try run([failsHalfway]) }

        #expect(try database.schemaVersion == 0)
        #expect(try tableCount() == 0)
    }

    @Test("GH-4.3: refuses a database from a newer version of the app")
    func refusesANewerDatabase() throws {
        try run([createPet, addAge])

        #expect(throws: StoreError.newerSchema(found: 2, supported: 1)) { try run([createPet]) }
    }

    @Test("GH-4.3: the app has no migrations yet, so the version stays 0")
    func appHasNoMigrationsYet() throws {
        try database.migrate()

        #expect(try database.schemaVersion == 0)
    }

    private func run(_ migrations: [Migration]) throws {
        try MigrationRunner(migrations: migrations).run(on: database.connection)
    }

    private func tableCount() throws -> Int64? {
        try database.connection.scalar("SELECT count(*) FROM sqlite_master WHERE type = 'table'") as? Int64
    }
}
