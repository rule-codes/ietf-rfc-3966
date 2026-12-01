public import ITU_T_E_164

extension IETF.RFC.`3966` {
    public enum Error: Swift::Error, Sendable, Equatable {
        /// The text does not start with `tel:`.
        case scheme
        /// The number is not `global-number-digits` or `local-number-digits` (section 3).
        case number(String)
        /// A global number whose digits are not an E.164 number (section 5.1.4).
        case e164(ITU.T.E.`164`.Number.Error)
        /// A local number without a `phone-context` (section 5.1.5).
        case missingPhoneContext
        /// A global number with a `phone-context`; only local numbers have a context.
        case phoneContextOnGlobalNumber
        /// A `phone-context` value that is neither a domain name nor global number digits.
        case phoneContext(String)
        /// An `ext` value that is not one or more phone digits.
        case `extension`(String)
        /// An `isub` value that is not one or more URI characters.
        case subaddress(String)
        /// Both `ext` and `isub`; section 5.3 allows at most one of them.
        case extensionAndSubaddress
        /// A parameter whose name or value does not meet the grammar of section 3.
        case parameter(String)
        /// A parameter name that appears twice, compared without regard to case.
        case repeatedParameter(String)
    }
}
