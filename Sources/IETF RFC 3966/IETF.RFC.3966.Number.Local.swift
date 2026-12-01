extension IETF.RFC.`3966`.Number {
    /// A local number and the `phone-context` it is unique in (section 5.1.5).
    ///
    /// The digits are hexadecimal digits, `*` and `#`, with or without visual separators.
    /// Two local numbers are equal when their digits are equal after the separators are
    /// removed, without regard to case, and their contexts are equal.
    public struct Local: Sendable, Hashable, CustomStringConvertible {
        /// The digits as written, for example `863-1234`.
        public let description: String

        /// The context of the number.
        public let context: IETF.RFC.`3966`.Number.Local.Context

        /// The local number `digits` in `context`.
        public init(
            _ digits: some StringProtocol,
            context: IETF.RFC.`3966`.Number.Local.Context
        ) throws(IETF.RFC.`3966`.Error) {
            let digits = String(digits)
            guard IETF.RFC.`3966`.Grammar.isLocalDigits(digits) else { throw .number(digits) }
            self.description = digits
            self.context = context
        }
    }
}

extension IETF.RFC.`3966`.Number.Local {
    var key: String { IETF.RFC.`3966`.Grammar.digits(self.description).lowercased() }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.key == rhs.key && lhs.context == rhs.context
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.key)
        hasher.combine(self.context)
    }
}
