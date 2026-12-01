public import ITU_T_E_164

extension IETF.RFC.`3966`.Number {
    /// A global number: `+`, then the digits of an E.164 number, with or without visual
    /// separators (sections 5.1.1 and 5.1.4).
    ///
    /// Two global numbers are equal when their E.164 numbers are equal; the separators do not
    /// count.
    public struct Global: Sendable, Hashable, CustomStringConvertible {
        /// The E.164 number.
        public let number: ITU.T.E.`164`.Number

        /// The number as written, with `+` and the visual separators, for example
        /// `+1-201-555-0123`.
        public let description: String

        /// The global number of `number`, written without separators, for example
        /// `+31201234567`.
        public init(_ number: ITU.T.E.`164`.Number) {
            self.number = number
            self.description = number.description
        }

        /// Reads `global-number-digits`, such as `+31-20-123-4567`, and keeps the text as
        /// written.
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
