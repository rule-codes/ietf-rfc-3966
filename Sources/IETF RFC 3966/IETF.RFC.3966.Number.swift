extension IETF.RFC.`3966` {
    @frozen public enum Number: Sendable, Hashable {
        case global(IETF.RFC.`3966`.Number.Global)
        case local(IETF.RFC.`3966`.Number.Local)
    }
}

extension IETF.RFC.`3966`.Number: CustomStringConvertible {
    public var description: String {
        switch self {
        case .global(let global): global.description
        case .local(let local): local.description
        }
    }
}
