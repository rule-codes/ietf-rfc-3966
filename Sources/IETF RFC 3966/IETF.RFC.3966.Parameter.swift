extension IETF.RFC.`3966` {
    @frozen public struct Parameter: Sendable, Hashable, CustomStringConvertible {
        public let name: String

        public let value: String?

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
    public var isMandatory: Bool { self.name.lowercased().hasPrefix("m-") }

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
