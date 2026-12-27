import IETF_RFC_3966
import Testing

extension IETF.RFC.`3966`.URI {
    @Suite
    struct Test {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }
}

extension IETF.RFC.`3966`.URI.Test {
    static func uri(_ text: String) throws(IETF.RFC.`3966`.Error) -> IETF.RFC.`3966`.URI {
        try IETF.RFC.`3966`.URI(text)
    }

    static func refuses(_ text: String) -> IETF.RFC.`3966`.Error? {
        do throws(IETF.RFC.`3966`.Error) {
            _ = try IETF.RFC.`3966`.URI(text)
            return nil
        } catch {
            return error
        }
    }
}

extension IETF.RFC.`3966`.URI.Test.Unit {

    @Test
    func `6 global number in the United States`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:+1-201-555-0123")
        guard case .global(let global) = uri.number else {
            Issue.record("not a global number")
            return
        }
        #expect(global.number.country.value == 1)
        #expect(global.number.nationalSignificantNumber == "2015550123")
        #expect(global.description == "+1-201-555-0123")
        #expect(uri.description == "tel:+1-201-555-0123")
    }

    @Test
    func `6 local number in a domain context`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com")
        guard case .local(let local) = uri.number else {
            Issue.record("not a local number")
            return
        }
        #expect(local.description == "7042")
        #expect(local.context == .domain("example.com"))
        #expect(uri.description == "tel:7042;phone-context=example.com")
    }

    @Test
    func `6 local number in a global number context`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:863-1234;phone-context=+1-914-555")
        guard case .local(let local) = uri.number else {
            Issue.record("not a local number")
            return
        }
        #expect(local.description == "863-1234")
        #expect(local.context == .global("+1-914-555"))
        #expect(uri.description == "tel:863-1234;phone-context=+1-914-555")
    }

    @Test
    func `9 local number in a city domain`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:1234;phone-context=munich.example.com")
        #expect(uri.description == "tel:1234;phone-context=munich.example.com")
    }

    @Test
    func `a domain context may hold a hyphen inside a label`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:1234;phone-context=bad-toelz.example.com")
        #expect(uri.description == "tel:1234;phone-context=bad-toelz.example.com")
    }
}

extension IETF.RFC.`3966`.URI.Test.Unit {

    @Test
    func `local number without phone-context is refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:7042") == .missingPhoneContext)
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:863-1234;ext=1") == .missingPhoneContext)
    }

    @Test
    func `separators are ignored in comparison`() throws {
        let written = try IETF.RFC.`3966`.URI.Test.uri("tel:+1-201-555-0123")
        let plain = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123")
        let dotted = try IETF.RFC.`3966`.URI.Test.uri("tel:+1.(201).555.0123")
        #expect(written == plain)
        #expect(written == dotted)
        #expect(written.hashValue == plain.hashValue)
        #expect(written.description != plain.description)

        let local = try IETF.RFC.`3966`.URI.Test.uri("tel:863-1234;phone-context=+1-914-555")
        let localPlain = try IETF.RFC.`3966`.URI.Test.uri("tel:8631234;phone-context=+1914555")
        #expect(local == localPlain)
        #expect(local.hashValue == localPlain.hashValue)

        let ext = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;ext=12-34")
        let extPlain = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;ext=1234")
        #expect(ext == extPlain)
    }

    @Test
    func `different digits are not equal`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123")
                != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550124")
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com")
                != IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.org")
        )
    }

    @Test
    func `ext is kept on a round trip`() throws {
        let text = "tel:+1-201-555-0123;ext=1234"
        let uri = try IETF.RFC.`3966`.URI.Test.uri(text)
        #expect(uri.extension == "1234")
        #expect(uri.description == text)
        #expect(try IETF.RFC.`3966`.URI.Test.uri(uri.description) == uri)

        let local = "tel:7042;ext=5-6;phone-context=example.com"
        #expect(try IETF.RFC.`3966`.URI.Test.uri(local).description == local)
    }

    @Test
    func `isub is kept on a round trip`() throws {
        let text = "tel:+358-555-1234567;isub=1411%20b"
        let uri = try IETF.RFC.`3966`.URI.Test.uri(text)
        #expect(uri.subaddress == "1411%20b")
        #expect(uri.description == text)
    }

    @Test
    func `other parameters are kept as written`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;Tgrp=TG-1;m-Flag;x=%41b")
        #expect(uri.parameters.map(\.name) == ["Tgrp", "m-Flag", "x"])
        #expect(uri.parameters.map(\.value) == ["TG-1", nil, "%41b"])
        #expect(uri.parameters[1].isMandatory)
        #expect(!uri.parameters[0].isMandatory)
        #expect(uri.description == "tel:+12015550123;m-Flag;Tgrp=TG-1;x=%41b")
    }

    @Test
    func `parameters are written in the order of section 3`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:7042;b=2;phone-context=example.com;a=1;ext=9")
        #expect(uri.description == "tel:7042;ext=9;phone-context=example.com;a=1;b=2")
    }

    @Test
    func `parameter order does not count in comparison`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;a=1;b=2")
                == IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;b=2;a=1")
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;a=1")
                != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;a=1;b=2")
        )
    }

    @Test
    func `comparison is case-insensitive`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("TEL:7042;PHONE-CONTEXT=Example.COM;Foo=Bar")
                == IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com;foo=bar")
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:a1b;phone-context=example.com")
                == IETF.RFC.`3966`.URI.Test.uri("tel:A1B;phone-context=example.com")
        )
    }

    @Test
    func `an escaped unreserved character equals the character`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;x=%41b")
                == IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;x=ab")
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=%41b")
                == IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=ab")
        )
    }

    @Test
    func `equal URIs with parameters in another order and case hash the same`() throws {
        let written = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=%41b;Foo=%41b;flag")
        let other = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=ab;flag;foo=AB")
        #expect(written == other)
        #expect(written.hashValue == other.hashValue)
    }

    @Test
    func `a parameter is written as it stands in a URI`() throws {
        #expect(try IETF.RFC.`3966`.Parameter("Tgrp", value: "TG-1").description == ";Tgrp=TG-1")
        #expect(try IETF.RFC.`3966`.Parameter("m-Flag").description == ";m-Flag")
    }

    @Test
    func `URI is made from an E.164 number`() throws {
        let number = try ITU.T.E.`164`.Number("+31 (0)20 123 4567")
        let uri = IETF.RFC.`3966`.URI(number)
        #expect(uri.description == "tel:+31201234567")
        #expect(try IETF.RFC.`3966`.URI.Test.uri("tel:+31-20-123-4567") == uri)
    }

    @Test
    func `URI is made from its parts`() throws {
        let uri = try IETF.RFC.`3966`.URI(
            .local(.init("911", context: .init("+1"))),
            extension: "2",
            parameters: [.init("foo", value: "bar")]
        )
        #expect(uri.description == "tel:911;ext=2;phone-context=+1;foo=bar")
        #expect(try IETF.RFC.`3966`.URI.Test.uri(uri.description) == uri)
    }
}

extension IETF.RFC.`3966`.URI.Test.`Edge Case` {

    @Test
    func `scheme is required`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("+12015550123") == .scheme)
        #expect(IETF.RFC.`3966`.URI.Test.refuses("sip:+12015550123") == .scheme)
    }

    @Test
    func `spaces are refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+1 201 555 0123") == .number("+1 201 555 0123"))
    }

    @Test
    func `global number must be an E.164 number`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+0123") == .e164(.countryCode))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+1234567890123456") == .e164(.length(16)))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+--") == .number("+--"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+1-201-555-012A") == .number("+1-201-555-012A"))
    }

    @Test
    func `trunk prefix in brackets is a digit, not left out`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:+31(0)201234567")
        guard case .global(let global) = uri.number else {
            Issue.record("not a global number")
            return
        }
        #expect(global.number.nationalSignificantNumber == "0201234567")
    }

    @Test
    func `phone-context on a global number is refused`() {
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;phone-context=example.com")
                == .phoneContextOnGlobalNumber
        )
    }

    @Test
    func `bad phone-context is refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=") == .phoneContext(""))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context") == .phoneContext(""))
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=example.1com")
                == .phoneContext("example.1com")
        )
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=-a.com") == .phoneContext("-a.com")
        )
    }

    @Test
    func `domain context compares with or without a final dot`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com.")
                == IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com")
        )
    }

    @Test
    func `ext and isub together are refused`() {
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;ext=1;isub=2") == .extensionAndSubaddress
        )
    }

    @Test
    func `repeated parameters are refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;ext=1;EXT=2") == .repeatedParameter("EXT"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;a=1;A=2") == .repeatedParameter("A"))
    }

    @Test
    func `bad parameters are refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;") == .parameter(""))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;a=") == .parameter("a"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;a=%4") == .parameter("a"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;a b=1") == .parameter("a b=1"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;ext=1a") == .extension("1a"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;ext") == .extension(""))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;isub=a b") == .subaddress("a b"))
    }

    @Test
    func `reserved names are refused as other parameters`() {
        #expect(throws: IETF.RFC.`3966`.Error.parameter("Ext")) {
            try IETF.RFC.`3966`.Parameter("Ext", value: "1")
        }
    }

    @Test
    func `local number may hold star, hash and hex digits`() throws {
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:*21#;phone-context=example.com")
        #expect(uri.description == "tel:*21#;phone-context=example.com")
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:--;phone-context=example.com") == .number("--"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:12g;phone-context=example.com") == .number("12g"))
    }
}

extension IETF.RFC.`3966`.URI.Test.Unit {

    @Test
    func `the scheme and the names ext, isub and phone-context are read in any case and written in lower case`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("TEL:+12015550123;EXT=1").description == "tel:+12015550123;ext=1"
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("Tel:+12015550123;ISUB=a").description == "tel:+12015550123;isub=a"
        )
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:7042;Phone-Context=example.com").description
                == "tel:7042;phone-context=example.com"
        )
    }

    @Test
    func `a global number phone-context is a prefix and is not checked as an E.164 number`() throws {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+0123") == .e164(.countryCode))
        let uri = try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=+0-12")
        #expect(uri.description == "tel:7042;phone-context=+0-12")
    }
}

extension IETF.RFC.`3966`.URI.Test.Unit {

    @Test(arguments: ["[", "]", "/", ":", "&", "+", "$"])
    func `a parameter value may hold each character of param-unreserved`(_ character: String) throws {
        let text = "tel:+12015550123;x=a\(character)b"
        #expect(try IETF.RFC.`3966`.URI.Test.uri(text).description == text)
    }

    @Test(arguments: ["/", "?", ":", "@", "&", "=", "+", "$", ","])
    func `a subaddress may hold each reserved character but the semicolon`(_ character: String) throws {
        let text = "tel:+12015550123;isub=a\(character)b"
        #expect(try IETF.RFC.`3966`.URI.Test.uri(text).subaddress == "a\(character)b")
    }

    @Test
    func `an escaped reserved character is not the character, and its hex digits have no case`() throws {
        let escaped = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=a%2Fb")
        let lower = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=a%2fb")
        #expect(escaped == lower)
        #expect(escaped.hashValue == lower.hashValue)
        #expect(try escaped != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=a/b"))
        #expect(try escaped != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=a%3Fb"))
        #expect(try escaped != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=a%2F"))
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=%00a")
                != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=%00b")
        )
    }

    @Test(arguments: [("%30", "0"), ("%39", "9"), ("%4a", "J"), ("%4F", "O"), ("%5A", "z"), ("%6f", "o"), ("%7E", "~")])
    func `an escape of an unreserved character equals the character`(_ escape: String, _ character: String) throws {
        let escaped = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;x=\(escape)")
        let plain = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;x=\(character)")
        #expect(escaped == plain)
        #expect(escaped.hashValue == plain.hashValue)
    }

    @Test
    func `equal domain contexts and equal extensions hash the same`() throws {
        let domain = try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=Example.com.")
        #expect(try domain.hashValue == IETF.RFC.`3966`.URI.Test.uri("tel:70-42;phone-context=example.COM").hashValue)
        let ext = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;ext=12-34")
        #expect(try ext.hashValue == IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;ext=1234").hashValue)
    }

    @Test
    func `different values hash differently`() throws {
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:7042;phone-context=example.com").hashValue
                != IETF.RFC.`3966`.URI.Test.uri("tel:7043;phone-context=example.com").hashValue
        )
        #expect(
            try IETF.RFC.`3966`.Parameter("ab", value: "c").hashValue
                != IETF.RFC.`3966`.Parameter("a", value: "bc").hashValue
        )
    }

    @Test
    func `a part that only one URI has makes the two differ`() throws {
        let plain = try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123")
        #expect(try plain != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;ext=1"))
        #expect(try plain != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;isub=1"))
        #expect(
            try IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;a")
                != IETF.RFC.`3966`.URI.Test.uri("tel:+12015550123;a=1")
        )
    }

    @Test
    func `a domain context is never equal to a global number context`() {
        #expect(IETF.RFC.`3966`.Number.Local.Context.domain("+1") != .global("+1"))
    }
}

extension IETF.RFC.`3966`.URI.Test.`Edge Case` {

    @Test
    func `the scheme alone has an empty number`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:") == .number(""))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:;ext=1") == .number(""))
    }

    @Test(arguments: ["0", "9", "A", "F", "a", "f"])
    func `the first and last hex digit of each range can be dialled and can stand in an escape`(_ digit: String) throws {
        let number = "tel:\(digit);phone-context=example.com"
        #expect(try IETF.RFC.`3966`.URI.Test.uri(number).description == number)
        let escape = "tel:+12015550123;x=%\(digit)\(digit)"
        #expect(try IETF.RFC.`3966`.URI.Test.uri(escape).description == escape)
    }

    @Test(arguments: ["/", ":", "@", "G", "`", "g"])
    func `the characters beside the hex digits are neither dialled nor part of an escape`(_ character: String) {
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:\(character);phone-context=example.com") == .number(character)
        )
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;x=%\(character)1") == .parameter("x"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;x=%1\(character)") == .parameter("x"))
    }

    @Test
    func `characters outside the grammar of a value are refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;x=a?b") == .parameter("x"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;isub=a[b") == .subaddress("a[b"))
    }

    @Test
    func `isub without a value and a second isub or phone-context are refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;isub") == .subaddress(""))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:+12015550123;isub=1;ISUB=2") == .repeatedParameter("ISUB"))
        #expect(
            IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=a.com;Phone-Context=b.com")
                == .repeatedParameter("Phone-Context")
        )
    }

    @Test
    func `a phone-context with an empty label or a prefix without a digit is refused`() {
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=a..com") == .phoneContext("a..com"))
        #expect(IETF.RFC.`3966`.URI.Test.refuses("tel:7042;phone-context=+--") == .phoneContext("+--"))
    }

    @Test
    func `parts that break the grammar are refused when they are made`() throws {
        #expect(throws: IETF.RFC.`3966`.Error.number("12015550123")) {
            try IETF.RFC.`3966`.Number.Global("12015550123")
        }
        #expect(throws: IETF.RFC.`3966`.Error.number("7 0")) {
            try IETF.RFC.`3966`.Number.Local("7 0", context: .init("example.com"))
        }
        #expect(throws: IETF.RFC.`3966`.Error.parameter("a b")) {
            try IETF.RFC.`3966`.Parameter("a b")
        }
        let parameters = try [IETF.RFC.`3966`.Parameter("a", value: "1"), .init("b"), .init("A", value: "2")]
        #expect(throws: IETF.RFC.`3966`.Error.repeatedParameter("A")) {
            try IETF.RFC.`3966`.URI(.global(.init("+12015550123")), parameters: parameters)
        }
    }
}
