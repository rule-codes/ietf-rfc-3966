extension IETF.RFC.`3966`.Number.Local {
    @frozen public enum Context: Sendable, Hashable, CustomStringConvertible {
        case domain(String)

        case global(String)
    }
}

extension IETF.RFC.`3966`.Number.Local.Context {
    public init(_ text: some StringProtocol) throws(IETF.RFC.`3966`.Error) {
        let text = String(text)
        if text.hasPrefix("+") {
            guard IETF.RFC.`3966`.Grammar.isGlobalDigits(text) else { throw .phoneContext(text) }
            self = .global(text)
        } else {
            guard IETF.RFC.`3966`.Grammar.isDomainName(text) else { throw .phoneContext(text) }
            self = .domain(text)
        }
    }

    public var description: String {
        switch self {
        case .domain(let text), .global(let text): text
        }
    }

    var key: String {
        switch self {
        case .global(let text):
            return IETF.RFC.`3966`.Grammar.digits(text)

        case .domain(let text):
            let lower = text.lowercased()
            return lower.hasSuffix(".") ? String(lower.dropLast()) : lower
        }
    }

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.key == rhs.key }

    public func hash(into hasher: inout Hasher) { hasher.combine(self.key) }
}
