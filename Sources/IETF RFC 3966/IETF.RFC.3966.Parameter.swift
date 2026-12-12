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
            guard !Self.isReserved(name) else { throw .parameter(name) }
            if let value {
                guard IETF.RFC.`3966`.Grammar.isValue(value) else { throw .parameter(name) }
            }
            self.name = name
            self.value = value
        }
    }
}

extension IETF.RFC.`3966`.Parameter {
    public var isMandatory: Bool { IETF.RFC.`3966`.Grammar.loweredKey(self.name).starts(with: "m-".utf8) }

    public var description: String {
        ";" + self.name + (self.value.map { "=" + $0 } ?? "")
    }

    func hasKey(of other: Self) -> Bool {
        IETF.RFC.`3966`.Grammar.loweredKey(self.name).elementsEqual(IETF.RFC.`3966`.Grammar.loweredKey(other.name))
    }

    func precedes(_ other: Self) -> Bool {
        IETF.RFC.`3966`.Grammar.loweredKey(self.name).lexicographicallyPrecedes(IETF.RFC.`3966`.Grammar.loweredKey(other.name))
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        guard lhs.hasKey(of: rhs) else { return false }
        switch (lhs.value, rhs.value) {
        case (nil, nil): return true
        case (let left?, let right?): return IETF.RFC.`3966`.Grammar.Normalized(left).elementsEqual(IETF.RFC.`3966`.Grammar.Normalized(right))
        default: return false
        }
    }

    public func hash(into hasher: inout Hasher) {
        IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.loweredKey(self.name), into: &hasher)
        if let value {
            IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.Normalized(value), into: &hasher)
        } else {
            hasher.combine(-1)
        }
    }

    static func isReserved(_ name: String) -> Bool {
        let key = IETF.RFC.`3966`.Grammar.loweredKey(name)
        return key.elementsEqual("ext".utf8) || key.elementsEqual("isub".utf8)
            || key.elementsEqual("phone-context".utf8)
    }
}
