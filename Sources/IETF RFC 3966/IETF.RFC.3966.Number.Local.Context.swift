extension IETF.RFC.`3966`.Number.Local {
    /// The `phone-context` of a local number: a domain name, or the leading digits of a global
    /// number.
    public enum Context: Sendable, Hashable, CustomStringConvertible {
        /// A domain name as written, such as `example.com`. It compares as a host name:
        /// without regard to case, and with or without a final `.`.
        case domain(String)

        /// Global number digits as written, such as `+1-914-555`. They compare digit by digit
        /// after the visual separators are removed. They are a prefix, not an E.164 number.
        case global(String)
    }
}

extension IETF.RFC.`3966`.Number.Local.Context {
    /// Reads a `descriptor`: global number digits when it starts with `+`, otherwise a
    /// domain name.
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

    /// The descriptor as written.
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
