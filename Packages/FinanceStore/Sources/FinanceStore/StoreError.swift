public enum StoreError: Error, Equatable {
    /// The key must be exactly `DatabaseKey.byteCount` bytes long.
    case invalidKeyLength
    /// The key doesn't open this file, or the file isn't a Quid database.
    /// SQLCipher can't tell the two apart.
    case wrongKey
    /// SQLCipher isn't active, so the data would be saved unencrypted.
    case encryptionUnavailable
    /// A newer version of the app has already migrated this database.
    case newerSchema(found: Int, supported: Int)
}
