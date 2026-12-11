public import ITU_T_E_164

extension IETF.RFC.`3966` {
    @frozen public struct URI: Sendable, Hashable {
        public let number: IETF.RFC.`3966`.Number

        public let `extension`: String?

        public let subaddress: String?

        public let parameters: [IETF.RFC.`3966`.Parameter]

        public init(
            _ number: IETF.RFC.`3966`.Number,
            extension: String? = nil,
            subaddress: String? = nil,
            parameters: [IETF.RFC.`3966`.Parameter] = []
        ) throws(IETF.RFC.`3966`.Error) {
            if let `extension` {
                guard IETF.RFC.`3966`.Grammar.isExtension(`extension`) else {
                    throw .extension(`extension`)
                }
            }
            if let subaddress {
                guard IETF.RFC.`3966`.Grammar.isSubaddress(subaddress) else {
                    throw .subaddress(subaddress)
                }
            }
            guard `extension` == nil || subaddress == nil else { throw .extensionAndSubaddress }
            var names: Set<String> = []
            for parameter in parameters {
                guard names.insert(parameter.key).inserted else {
                    throw .repeatedParameter(parameter.name)
                }
            }
            self.number = number
            self.extension = `extension`
            self.subaddress = subaddress
            self.parameters = parameters
        }

        public init(_ number: ITU.T.E.`164`.Number) {
            self.number = .global(.init(number))
            self.extension = nil
            self.subaddress = nil
            self.parameters = []
        }
    }
}

extension IETF.RFC.`3966`.URI {
    public init(_ text: some StringProtocol) throws(IETF.RFC.`3966`.Error) {
        let text = String(text)
        guard text.utf8.count >= 4, text.prefix(4).lowercased() == "tel:" else { throw .scheme }
        let pieces = text.dropFirst(4).split(separator: ";", omittingEmptySubsequences: false)
        let digits = String(pieces[0])

        var `extension`: String?
        var subaddress: String?
        var context: IETF.RFC.`3966`.Number.Local.Context?
        var parameters: [IETF.RFC.`3966`.Parameter] = []
        var names: Set<String> = []

        for piece in pieces.dropFirst() {
            let name: String
            let value: String?
            if let equals = piece.firstIndex(of: "=") {
                name = String(piece[..<equals])
                value = String(piece[piece.index(after: equals)...])
            } else {
                name = String(piece)
                value = nil
            }
            guard IETF.RFC.`3966`.Grammar.isName(name) else { throw .parameter(String(piece)) }
            guard names.insert(name.lowercased()).inserted else { throw .repeatedParameter(name) }
            switch name.lowercased() {
            case "ext":
                guard let value else { throw .extension("") }
                `extension` = value

            case "isub":
                guard let value else { throw .subaddress("") }
                subaddress = value

            case "phone-context":
                context = try .init(value ?? "")

            default:
                parameters.append(try .init(name, value: value))
            }
        }

        let number: IETF.RFC.`3966`.Number
        if digits.hasPrefix("+") {
            guard context == nil else { throw .phoneContextOnGlobalNumber }
            number = .global(try .init(digits))
        } else {
            guard IETF.RFC.`3966`.Grammar.isLocalDigits(digits) else { throw .number(digits) }
            guard let context else { throw .missingPhoneContext }
            number = .local(try .init(digits, context: context))
        }
        try self.init(number, extension: `extension`, subaddress: subaddress, parameters: parameters)
    }
}

extension IETF.RFC.`3966`.URI: CustomStringConvertible {
    public var description: String {
        var text = "tel:" + self.number.description
        if let `extension` { text += ";ext=" + `extension` }
        if let subaddress { text += ";isub=" + subaddress }
        if case .local(let local) = self.number {
            text += ";phone-context=" + local.context.description
        }
        for parameter in self.parameters.sorted(by: { $0.key < $1.key }) {
            text += parameter.description
        }
        return text
    }
}

extension IETF.RFC.`3966`.URI {
    var extensionKey: String? { self.extension.map(IETF.RFC.`3966`.Grammar.digits) }

    var subaddressKey: String? { self.subaddress.map(IETF.RFC.`3966`.Grammar.normalized) }

    var parameterKey: Set<IETF.RFC.`3966`.Parameter> { Set(self.parameters) }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.number == rhs.number
            && lhs.extensionKey == rhs.extensionKey
            && lhs.subaddressKey == rhs.subaddressKey
            && lhs.parameterKey == rhs.parameterKey
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.number)
        hasher.combine(self.extensionKey)
        hasher.combine(self.subaddressKey)
        hasher.combine(self.parameterKey)
    }
}
