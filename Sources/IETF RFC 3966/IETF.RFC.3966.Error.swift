public import ITU_T_E_164

extension IETF.RFC.`3966` {
    @frozen public enum Error: Swift::Error, Equatable {
        case scheme
        case number(String)
        case e164(ITU.T.E.`164`.Number.Error)
        case missingPhoneContext
        case phoneContextOnGlobalNumber
        case phoneContext(String)
        case `extension`(String)
        case subaddress(String)
        case extensionAndSubaddress
        case parameter(String)
        case repeatedParameter(String)
    }
}

extension IETF.RFC.`3966`.Error: Swift.Hashable {}
