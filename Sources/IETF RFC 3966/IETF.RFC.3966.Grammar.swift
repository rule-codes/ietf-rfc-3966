extension IETF.RFC.`3966` {
    enum Grammar {}
}

extension IETF.RFC.`3966`.Grammar {

    static func isDigit(_ byte: UInt8) -> Bool { 0x30...0x39 ~= byte }

    static func isAlpha(_ byte: UInt8) -> Bool { 0x41...0x5A ~= byte || 0x61...0x7A ~= byte }

    static func isAlphanum(_ byte: UInt8) -> Bool { isAlpha(byte) || isDigit(byte) }

    static func isHex(_ byte: UInt8) -> Bool {
        isDigit(byte) || 0x41...0x46 ~= byte || 0x61...0x66 ~= byte
    }

    static func isSeparator(_ byte: UInt8) -> Bool {
        byte == UInt8(ascii: "-") || byte == UInt8(ascii: ".")
            || byte == UInt8(ascii: "(") || byte == UInt8(ascii: ")")
    }

    static func isMark(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "-"), UInt8(ascii: "_"), UInt8(ascii: "."), UInt8(ascii: "!"),
            UInt8(ascii: "~"), UInt8(ascii: "*"), UInt8(ascii: "'"), UInt8(ascii: "("),
            UInt8(ascii: ")"):
            true

        default: false
        }
    }

    static func isUnreserved(_ byte: UInt8) -> Bool { isAlphanum(byte) || isMark(byte) }

    static func isParamUnreserved(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "["), UInt8(ascii: "]"), UInt8(ascii: "/"), UInt8(ascii: ":"),
            UInt8(ascii: "&"), UInt8(ascii: "+"), UInt8(ascii: "$"):
            true

        default: false
        }
    }

    static func isReservedInValue(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "/"), UInt8(ascii: "?"), UInt8(ascii: ":"), UInt8(ascii: "@"),
            UInt8(ascii: "&"), UInt8(ascii: "="), UInt8(ascii: "+"), UInt8(ascii: "$"),
            UInt8(ascii: ","):
            true

        default: false
        }
    }

    static func isName(_ text: String) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy { isAlphanum($0) || $0 == UInt8(ascii: "-") }
    }

    static func isValue(_ text: String) -> Bool {
        escaped(text) { isParamUnreserved($0) || isUnreserved($0) }
    }

    static func isSubaddress(_ text: String) -> Bool {
        escaped(text) { isReservedInValue($0) || isUnreserved($0) }
    }

    static func escaped(_ text: String, _ isAllowed: (UInt8) -> Bool) -> Bool {
        let bytes = Array(text.utf8)
        guard !bytes.isEmpty else { return false }
        var index = 0
        while index < bytes.count {
            if bytes[index] == UInt8(ascii: "%") {
                guard index + 2 < bytes.count, isHex(bytes[index + 1]), isHex(bytes[index + 2])
                else { return false }
                index += 3
            } else {
                guard isAllowed(bytes[index]) else { return false }
                index += 1
            }
        }
        return true
    }

    static func isGlobalDigits(_ text: String) -> Bool {
        let bytes = Array(text.utf8)
        guard bytes.first == UInt8(ascii: "+") else { return false }
        let rest = bytes.dropFirst()
        return rest.contains(where: isDigit) && rest.allSatisfy { isDigit($0) || isSeparator($0) }
    }

    static func isLocalDigits(_ text: String) -> Bool {
        func isDialable(_ byte: UInt8) -> Bool {
            isHex(byte) || byte == UInt8(ascii: "*") || byte == UInt8(ascii: "#")
        }
        return text.utf8.contains(where: isDialable)
            && text.utf8.allSatisfy { isDialable($0) || isSeparator($0) }
    }

    static func isExtension(_ text: String) -> Bool {
        text.utf8.contains(where: isDigit) && text.utf8.allSatisfy { isDigit($0) || isSeparator($0) }
    }

    static func isDomainName(_ text: String) -> Bool {
        var labels = text.split(separator: ".", omittingEmptySubsequences: false).map {
            Array($0.utf8)
        }
        if labels.count > 1, labels.last?.isEmpty == true { labels.removeLast() }
        guard let top = labels.last else { return false }
        func isLabel(_ label: [UInt8]) -> Bool {
            guard let first = label.first, let last = label.last else { return false }
            return isAlphanum(first) && isAlphanum(last)
                && label.allSatisfy { isAlphanum($0) || $0 == UInt8(ascii: "-") }
        }
        guard labels.allSatisfy(isLabel), let first = top.first, isAlpha(first) else { return false }
        return true
    }

    static func digits(_ text: String) -> String {
        String(decoding: text.utf8.filter { !isSeparator($0) }, as: UTF8.self)
    }

    static func normalized(_ text: String) -> String {
        let bytes = Array(text.utf8)
        var result: [UInt8] = []
        var index = 0
        while index < bytes.count {
            if bytes[index] == UInt8(ascii: "%"), index + 2 < bytes.count,
                let high = hexValue(bytes[index + 1]), let low = hexValue(bytes[index + 2])
            {
                let byte = high << 4 | low
                if isUnreserved(byte) {
                    result.append(byte)
                } else {
                    result.append(contentsOf: bytes[index...(index + 2)])
                }
                index += 3
            } else {
                result.append(bytes[index])
                index += 1
            }
        }
        return String(decoding: result, as: UTF8.self).lowercased()
    }

    static func hexValue(_ byte: UInt8) -> UInt8? {
        switch byte {
        case 0x30...0x39: byte - 0x30
        case 0x41...0x46: byte - 0x41 + 10
        case 0x61...0x66: byte - 0x61 + 10
        default: nil
        }
    }
}
