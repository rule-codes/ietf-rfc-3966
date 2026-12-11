extension IETF.RFC.`3966`.Number {
    @frozen public struct Local: Sendable, Hashable, CustomStringConvertible {
        public let description: String

        public let context: IETF.RFC.`3966`.Number.Local.Context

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
