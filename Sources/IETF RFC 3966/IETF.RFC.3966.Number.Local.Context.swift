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

    func equals(_ other: Self) -> Bool {
        switch (self, other) {
        case (.global(let lhs), .global(let rhs)):
            IETF.RFC.`3966`.Grammar.digitKey(lhs).elementsEqual(IETF.RFC.`3966`.Grammar.digitKey(rhs))

        case (.domain(let lhs), .domain(let rhs)):
            IETF.RFC.`3966`.Grammar.loweredKey(Self.trimmed(lhs)).elementsEqual(IETF.RFC.`3966`.Grammar.loweredKey(Self.trimmed(rhs)))

        default:
            false
        }
    }

    static func trimmed(_ text: String) -> Substring {
        text.hasSuffix(".") ? text.dropLast() : text[...]
    }

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.equals(rhs) }

    public func hash(into hasher: inout Hasher) {
        switch self {
        case .global(let text):
            hasher.combine(0)
            IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.digitKey(text), into: &hasher)

        case .domain(let text):
            hasher.combine(1)
            IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.loweredKey(Self.trimmed(text)), into: &hasher)
        }
    }
}
