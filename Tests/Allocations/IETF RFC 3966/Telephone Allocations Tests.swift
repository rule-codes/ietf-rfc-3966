#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3966
    import Testing

    extension Allocations {
        static func hashed(_ value: some Hashable) -> Int {
            var hasher = Hasher()
            value.hash(into: &hasher)
            return hasher.finalize()
        }

        static func telephoneContext(_ text: some StringProtocol) throws(IETF.RFC.`3966`.Error) -> IETF.RFC.`3966`.Number.Local.Context {
            try IETF.RFC.`3966`.Number.Local.Context(text)
        }

        @Test
        func `Global numbers are made, compared and hashed`() throws {
            let e164 = try ITU.T.E.`164`.Number("+31201234567")
            let global = try IETF.RFC.`3966`.Number.Global("+31201234567")
            let number = IETF.RFC.`3966`.Number.global(global)
            Self.record("IETF.RFC.`3966`.Number.Global.init(_: ITU.T.E.`164`.Number)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3966`.Number.Global(e164))
            }
            Self.record("IETF.RFC.`3966`.Number.Global.init(_: some StringProtocol)", expected: 7) {
                do {
                    Benchmark.consume(try IETF.RFC.`3966`.Number.Global("+31201234567"))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.Number.Global.==(_:_:)", expected: 0) { Benchmark.consume(global == global) }
            Self.record("IETF.RFC.`3966`.Number.Global.hash(into:)", expected: 0) { Benchmark.consume(Self.hashed(global)) }
            Self.record("IETF.RFC.`3966`.Number.description", expected: 0) { Benchmark.consume(number.description) }
        }

        @Test
        func `Local numbers are made, compared and hashed`() throws {
            let context = try Self.telephoneContext("example.com")
            let local = try IETF.RFC.`3966`.Number.Local("7042", context: context)
            Self.record("IETF.RFC.`3966`.Number.Local.Context.init(_:)", expected: 2) {
                do {
                    Benchmark.consume(try Self.telephoneContext("example.com"))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.Number.Local.init(_:context:)", expected: 0) {
                do {
                    Benchmark.consume(try IETF.RFC.`3966`.Number.Local("7042", context: context))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.Number.Local.==(_:_:)", expected: 0) { Benchmark.consume(local == local) }
            Self.record("IETF.RFC.`3966`.Number.Local.hash(into:)", expected: 0) { Benchmark.consume(Self.hashed(local)) }
        }

        @Test
        func `Parameters are made, compared, hashed and written`() throws {
            let parameter = try IETF.RFC.`3966`.Parameter("m-foo", value: "bar")
            Self.record("IETF.RFC.`3966`.Parameter.init(_:value:)", expected: 0) {
                do {
                    Benchmark.consume(try IETF.RFC.`3966`.Parameter("m-foo", value: "bar"))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.Parameter.==(_:_:)", expected: 0) { Benchmark.consume(parameter == parameter) }
            Self.record("IETF.RFC.`3966`.Parameter.hash(into:)", expected: 0) { Benchmark.consume(Self.hashed(parameter)) }
            Self.record("IETF.RFC.`3966`.Parameter.isMandatory", expected: 0) { Benchmark.consume(parameter.isMandatory) }
            Self.record("IETF.RFC.`3966`.Parameter.description", expected: 1) { Benchmark.consume(parameter.description) }
        }

        @Test
        func `URIs are made, compared, hashed and written`() throws {
            let e164 = try ITU.T.E.`164`.Number("+31201234567")
            let uri = try IETF.RFC.`3966`.URI("tel:7042;phone-context=example.com;foo=bar")
            Self.record("IETF.RFC.`3966`.URI.init(_: ITU.T.E.`164`.Number)", expected: 0) {
                Benchmark.consume(IETF.RFC.`3966`.URI(e164))
            }
            Self.record("IETF.RFC.`3966`.URI.init(_: some StringProtocol)", expected: 6) {
                do {
                    Benchmark.consume(try IETF.RFC.`3966`.URI("tel:7042;phone-context=example.com;foo=bar"))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.URI.init(_:extension:subaddress:parameters:)", expected: 0) {
                do {
                    Benchmark.consume(try IETF.RFC.`3966`.URI(uri.number, extension: "12", parameters: uri.parameters))
                } catch {}
            }
            Self.record("IETF.RFC.`3966`.URI.==(_:_:)", expected: 0) { Benchmark.consume(uri == uri) }
            Self.record("IETF.RFC.`3966`.URI.hash(into:)", expected: 0) { Benchmark.consume(Self.hashed(uri)) }
            Self.record("IETF.RFC.`3966`.URI.description", expected: 1) { Benchmark.consume(uri.description) }
        }
    }
#endif
