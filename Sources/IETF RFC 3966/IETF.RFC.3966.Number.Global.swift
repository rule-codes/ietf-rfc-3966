public import ITU_T_E_164

extension IETF.RFC.`3966`.Number {
    @frozen public struct Global: Sendable, Hashable, CustomStringConvertible {
        public let number: ITU.T.E.`164`.Number

        public let description: String

        public init(_ number: ITU.T.E.`164`.Number) {
            self.number = number
            self.description = number.description
        }

        public init(_ text: some StringProtocol) throws(IETF.RFC.`3966`.Error) {
            let text = String(text)
            guard IETF.RFC.`3966`.Grammar.isGlobalDigits(text) else { throw .number(text) }
            do throws(ITU.T.E.`164`.Number.Error) {
                self.number = try ITU.T.E.`164`.Number(IETF.RFC.`3966`.Grammar.digits(text))
            } catch {
                throw .e164(error)
            }
            self.description = text
        }
    }
}

extension IETF.RFC.`3966`.Number.Global {
    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.number == rhs.number }

    public func hash(into hasher: inout Hasher) { hasher.combine(self.number) }
}
