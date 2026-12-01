extension IETF.RFC.`3966` {
    /// The `telephone-subscriber` of a `tel` URI: a global number or a local number.
    public enum Number: Sendable, Hashable {
        /// A global number, such as `+1-201-555-0123`.
        case global(IETF.RFC.`3966`.Number.Global)
        /// A local number with its context, such as `7042` in `example.com`.
        case local(IETF.RFC.`3966`.Number.Local)
    }
}

extension IETF.RFC.`3966`.Number: CustomStringConvertible {
    /// The number as written, without its context.
    public var description: String {
        switch self {
        case .global(let global): global.description
        case .local(let local): local.description
        }
    }
}
