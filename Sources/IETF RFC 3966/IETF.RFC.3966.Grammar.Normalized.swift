extension IETF.RFC.`3966`.Grammar {
    struct Normalized: Swift.Sequence, Swift.IteratorProtocol {
        var bytes: String.UTF8View.Iterator
        var pending: (UInt8, UInt8)?

        init(_ text: String) {
            self.bytes = text.utf8.makeIterator()
        }
    }
}

extension IETF.RFC.`3966`.Grammar.Normalized {
    typealias Grammar = IETF.RFC.`3966`.Grammar

    mutating func next() -> UInt8? {
        if let (high, low) = pending {
            pending = low == 0 ? nil : (low, 0)
            return Grammar.lowered(high)
        }
        guard let byte = bytes.next() else { return nil }
        guard byte == UInt8(ascii: "%") else { return Grammar.lowered(byte) }
        let high = bytes.next()
        let low = bytes.next()
        if let high, let low, let h = Grammar.hexValue(high), let l = Grammar.hexValue(low) {
            let decoded = h << 4 | l
            if Grammar.isUnreserved(decoded) { return Grammar.lowered(decoded) }
        }
        switch (high, low) {
        case (let high?, let low?): pending = (high, low)
        case (let high?, nil): pending = (high, 0)
        default: break
        }
        return byte
    }
}
