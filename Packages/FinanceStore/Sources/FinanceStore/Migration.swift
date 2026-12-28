/// One step in the history of the database schema.
struct Migration {
    let sql: String
}

extension Migration {
    /// The app's migrations. The first entry is version 1, the second is version 2, and so on.
    /// Only add to the end: released migrations never change.
    static let all: [Migration] = []
}
