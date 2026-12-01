extension IETF.RFC.`3966` {
    /// A parameter other than `ext`, `isub` and `phone-context`: `;name` or `;name=value`.
    ///
    /// The name and the value are kept as written, `%` triples included. Two parameters are
    /// equal when their names are equal without regard to case and their values are equal
    /// without regard to case, a `%` triple of an unreserved character counting as that
    /// character.
    public struct Parameter: Sendable, Hashable, CustomStringConvertible {
        /// The name as written: letters, digits and `-`.
        public let name: String

        /// The value as written, or nil when the parameter has no `=`.
        public let value: String?

        /// The parameter `name`, with `value` if it has one.
        ///
        /// The names `ext`, `isub` and `phone-context` are refused here, in any case; the URI
        /// holds those itself.
        public init(
            _ name: some StringProtocol,
            value: (some StringProtocol)? = String?.none
        ) throws(IETF.RFC.`3966`.Error) {
            let name = String(name)
            let value = value.map { String($0) }
            guard IETF.RFC.`3966`.Grammar.isName(name) else { throw .parameter(name) }
            guard !Self.reserved.contains(name.lowercased()) else { throw .parameter(name) }
            if let value {
                guard IETF.RFC.`3966`.Grammar.isValue(value) else { throw .parameter(name) }
            }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`3966`.Parameter {
    /// True for a mandatory parameter, whose name starts with `m-` (section 5.4). A URI
    /// with a mandatory parameter the application does not know must not be used.
    public var isMandatory: Bool { self.name.lowercased().hasPrefix("m-") }

    /// `;name` or `;name=value`, as written.
    public var description: String {
        ";" + self.name + (self.value.map { "=" + $0 } ?? "")
    }

    var key: String { self.name.lowercased() }

    var valueKey: String? { self.value.map(IETF.RFC.`3966`.Grammar.normalized) }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.key == rhs.key && lhs.valueKey == rhs.valueKey
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.key)
        hasher.combine(self.valueKey)
    }

    static let reserved: Set<String> = ["ext", "isub", "phone-context"]
}
