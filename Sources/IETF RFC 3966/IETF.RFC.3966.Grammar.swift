extension IETF.RFC.`3966` {
    enum Grammar {}
}

extension IETF.RFC.`3966`.Grammar {

    static func isDigit(_ byte: UInt8) -> Bool { 0x30...0x39 ~= byte }

    static func isAlpha(_ byte: UInt8) -> Bool { 0x41...0x5A ~= byte || 0x61...0x7A ~= byte }

    static func isAlphanum(_ byte: UInt8) -> Bool { isAlpha(byte) || isDigit(byte) }

    static func isHex(_ byte: UInt8) -> Bool { hexValue(byte) != nil }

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
        guard !text.utf8.isEmpty else { return false }
        var bytes = text.utf8.makeIterator()
        while let byte = bytes.next() {
            if byte == UInt8(ascii: "%") {
                guard let high = bytes.next(), let low = bytes.next(), decoded(high, low) != nil else { return false }
            } else {
                guard isAllowed(byte) else { return false }
            }
        }
        return true
    }

    static func isGlobalDigits(_ text: String) -> Bool {
        guard text.utf8.first == UInt8(ascii: "+") else { return false }
        let rest = text.utf8.dropFirst()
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
        var labels = text.utf8.split(separator: UInt8(ascii: "."), omittingEmptySubsequences: false)
        if labels.count > 1, labels.last?.isEmpty == true { labels.removeLast() }
        guard let top = labels.last, let first = top.first, isAlpha(first) else { return false }
        return labels.allSatisfy { label in
            guard let first = label.first, let last = label.last else { return false }
            return isAlphanum(first) && isAlphanum(last)
                && label.allSatisfy { isAlphanum($0) || $0 == UInt8(ascii: "-") }
        }
    }

    static func digits(_ text: String) -> String {
        String(decoding: text.utf8.filter { !isSeparator($0) }, as: UTF8.self)
    }

    static func lowered(_ byte: UInt8) -> UInt8 {
        0x41...0x5A ~= byte ? byte | 0x20 : byte
    }

    static func digitKey(_ text: String) -> some Swift.Sequence<UInt8> {
        text.utf8.lazy.filter { !isSeparator($0) }.map(lowered)
    }

    static func loweredKey(_ text: some StringProtocol) -> some Swift.Sequence<UInt8> {
        text.utf8.lazy.map(lowered)
    }

    static func hash(_ key: some Swift.Sequence<UInt8>, into hasher: inout Hasher) {
        var count = 0
        for byte in key {
            hasher.combine(byte)
            count += 1
        }
        hasher.combine(count)
    }

    static func decoded(_ high: UInt8, _ low: UInt8) -> UInt8? {
        guard let high = hexValue(high), let low = hexValue(low) else { return nil }
        return high << 4 | low
    }

    static func hexValue(_ byte: UInt8) -> UInt8? {
        if byte >= 0x30, byte <= 0x39 { return byte - 0x30 }
        if byte >= 0x41, byte <= 0x46 { return byte - 0x41 + 10 }
        if byte >= 0x61, byte <= 0x66 { return byte - 0x61 + 10 }
        return nil
    }
}
