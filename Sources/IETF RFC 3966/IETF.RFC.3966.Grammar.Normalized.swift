extension IETF.RFC.`3966`.Grammar {
    struct Normalized: Swift.Sequence, Swift.IteratorProtocol {
        var bytes: String.UTF8View.Iterator
        var escape: (high: UInt8, low: UInt8)?
        var low: UInt8?

        init(_ text: String) {
            self.bytes = text.utf8.makeIterator()
        }
    }
}

extension IETF.RFC.`3966`.Grammar.Normalized {
    typealias Grammar = IETF.RFC.`3966`.Grammar

    mutating func next() -> UInt8? {
        if let (high, low) = escape {
            self.escape = nil
            self.low = low
            return Grammar.lowered(high)
        }
        if let last = low {
            self.low = nil
            return Grammar.lowered(last)
        }
        guard let byte = bytes.next() else { return nil }
        guard byte == UInt8(ascii: "%"), let high = bytes.next(), let low = bytes.next() else { return Grammar.lowered(byte) }
        if let decoded = Grammar.decoded(high, low), Grammar.isUnreserved(decoded) { return Grammar.lowered(decoded) }
        self.escape = (high, low)
        return byte
    }
}
