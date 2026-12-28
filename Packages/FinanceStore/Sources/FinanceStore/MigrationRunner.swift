import SQLite

/// Applies the migrations a database doesn't have yet, in order. It never goes back.
struct MigrationRunner {
    let migrations: [Migration]

    func run(on connection: Connection) throws {
        let current = try Self.schemaVersion(of: connection)
        guard current <= migrations.count else {
            throw StoreError.newerSchema(found: current, supported: migrations.count)
        }

        for (index, migration) in migrations.enumerated().dropFirst(current) {
            // The schema change and its version number are saved together or not at all.
            try connection.transaction(.immediate) {
                try connection.execute(migration.sql)
                try connection.execute("PRAGMA user_version = \(index + 1)")
            }
        }
    }

    /// `user_version` is a number that SQLite stores in the file for the app to use. It starts at 0.
    static func schemaVersion(of connection: Connection) throws -> Int {
        let version = try connection.scalar("PRAGMA user_version") as? Int64
        return Int(version ?? 0)
    }
}
