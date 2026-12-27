public import ITU_T_E_164

extension IETF.RFC.`3966` {
    @frozen public struct URI: Hashable {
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
            for (index, parameter) in parameters.enumerated()
            where parameters[..<index].contains(where: { $0.hasKey(of: parameter) }) {
                throw .repeatedParameter(parameter.name)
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
        guard text.utf8.count >= 4, text.prefix(4).lowercased() == "tel:",
            case let pieces = text.dropFirst(4).split(separator: ";", omittingEmptySubsequences: false),
            let first = pieces.first
        else { throw .scheme }
        let digits = String(first)

        var `extension`: String?
        var subaddress: String?
        var context: IETF.RFC.`3966`.Number.Local.Context?
        var parameters: [IETF.RFC.`3966`.Parameter] = []
        var seen = (extension: false, subaddress: false, context: false)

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
            let key = IETF.RFC.`3966`.Grammar.loweredKey(name)
            if key.elementsEqual("ext".utf8) {
                guard !seen.extension else { throw .repeatedParameter(name) }
                seen.extension = true
                guard let value else { throw .extension("") }
                `extension` = value
            } else if key.elementsEqual("isub".utf8) {
                guard !seen.subaddress else { throw .repeatedParameter(name) }
                seen.subaddress = true
                guard let value else { throw .subaddress("") }
                subaddress = value
            } else if key.elementsEqual("phone-context".utf8) {
                guard !seen.context else { throw .repeatedParameter(name) }
                seen.context = true
                context = try .init(value ?? "")
            } else {
                let parameter = try IETF.RFC.`3966`.Parameter(name, value: value)
                guard !parameters.contains(where: { $0.hasKey(of: parameter) }) else {
                    throw .repeatedParameter(name)
                }
                parameters.append(parameter)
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
        var text = "tel:"
        text.reserveCapacity(64)
        text += self.number.description
        if let `extension` {
            text += ";ext="
            text += `extension`
        }
        if let subaddress {
            text += ";isub="
            text += subaddress
        }
        if case .local(let local) = self.number {
            text += ";phone-context="
            text += local.context.description
        }
        var previous: IETF.RFC.`3966`.Parameter?
        for _ in self.parameters.indices {
            if let next = self.parameter(after: previous) {
                text += ";"
                text += next.name
                if let value = next.value {
                    text += "="
                    text += value
                }
                previous = next
            }
        }
        return text
    }

    func parameter(after previous: IETF.RFC.`3966`.Parameter?) -> IETF.RFC.`3966`.Parameter? {
        var next: IETF.RFC.`3966`.Parameter?
        for parameter in self.parameters where previous.map({ $0.precedes(parameter) }) ?? true {
            if next.map({ parameter.precedes($0) }) ?? true { next = parameter }
        }
        return next
    }
}

extension IETF.RFC.`3966`.URI {
    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.number == rhs.number
            && Self.equal(lhs.extension, rhs.extension) { IETF.RFC.`3966`.Grammar.digitKey($0) }
            && Self.equal(lhs.subaddress, rhs.subaddress) { IETF.RFC.`3966`.Grammar.Normalized($0) }
            && lhs.parameters.count == rhs.parameters.count
            && lhs.parameters.allSatisfy { rhs.parameters.contains($0) }
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(self.number)
        if let `extension` {
            IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.digitKey(`extension`), into: &hasher)
        } else {
            hasher.combine(-1)
        }
        if let subaddress {
            IETF.RFC.`3966`.Grammar.hash(IETF.RFC.`3966`.Grammar.Normalized(subaddress), into: &hasher)
        } else {
            hasher.combine(-1)
        }
        var parameters = 0
        for parameter in self.parameters {
            parameters ^= parameter.hashValue
        }
        hasher.combine(self.parameters.count)
        hasher.combine(parameters)
    }

    static func equal<Key: Swift.Sequence<UInt8>>(_ lhs: String?, _ rhs: String?, _ key: (String) -> Key) -> Bool {
        switch (lhs, rhs) {
        case (nil, nil): true
        case (let left?, let right?): key(left).elementsEqual(key(right))
        default: false
        }
    }
}
