/// The random data key that encrypts the database.
public struct DatabaseKey: Sendable {
    /// AES-256 needs a 256-bit key.
    public static let byteCount = 32

    private let bytes: [UInt8]

    public init(bytes: [UInt8]) throws {
        guard bytes.count == Self.byteCount else { throw StoreError.invalidKeyLength }
        self.bytes = bytes
    }

    /// The key as SQLCipher expects a raw key: `x'<64 hex digits>'`.
    /// Any other text would be treated as a passphrase and go through a slow key derivation.
    var sqlCipherLiteral: String {
        let hexDigits = Array("0123456789abcdef")
        let hex = bytes.flatMap { [hexDigits[Int($0 >> 4)], hexDigits[Int($0 & 0x0F)]] }
        return "x'\(String(hex))'"
    }
}

/// Keeps the key out of logs and test output when the value is printed.
extension DatabaseKey: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {
    public var description: String { "DatabaseKey(hidden)" }
    public var debugDescription: String { description }
    public var customMirror: Mirror { Mirror(self, children: []) }
}
