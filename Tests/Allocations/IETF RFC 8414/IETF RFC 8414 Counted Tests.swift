#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8414
    import Testing

    extension Allocations {
        static let text: [UInt8] = Array(
            #"""
            {"issuer":"https://server.example.com","authorization_endpoint":"https://server.example.com/authorize","token_endpoint":"https://server.example.com/token","token_endpoint_auth_methods_supported":["client_secret_basic","private_key_jwt"],"jwks_uri":"https://server.example.com/jwks.json","scopes_supported":["openid","profile","offline_access"],"response_types_supported":["code","code token"],"service_documentation":"http://server.example.com/service_documentation.html"}
            """#.utf8
        )
        static let issuer = "https://server.example.com"
        static let endpoint = IETF.RFC.`8414`.Metadata.Endpoint.Values(
            authorization: "https://server.example.com/authorize",
            token: "https://server.example.com/token"
        )
        static let scopes = ["openid", "profile", "offline_access"]
        static let response = IETF.RFC.`8414`.Metadata.Response.Values(types: ["code", "code token"])
        static let grants = ["authorization_code", "refresh_token"]
        static let object: IETF.RFC.`8259`.Object = [
            "issuer": "https://server.example.com",
            "token_endpoint": "https://server.example.com/token",
            "response_types_supported": ["code", "code token"],
        ]
        static let metadata = decoded()
        static let list = metadata.scopes
        static let other = metadata.response.types

        static func decoded() -> IETF.RFC.`8414`.Metadata {
            do throws(IETF.RFC.`8414`.Error) {
                return try IETF.RFC.`8414`.Metadata(decoding: text)
            } catch {
                preconditionFailure("the counted metadata does not decode: \(error)")
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata.init(decoding:)`() {
            Self.record("IETF.RFC.`8414`.Metadata.init(decoding: [UInt8])", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata(decoding: Self.text))
                } catch {}
            }
            Self.record("IETF.RFC.`8414`.Metadata.init(decoding: Span<UInt8>)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata(decoding: Self.text.span))
                } catch {}
            }
            Self.record("IETF.RFC.`8414`.Metadata.init(decoding:from:)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata(decoding: Self.text, from: Self.issuer))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata.init(issuer:)`() {
            Self.record("IETF.RFC.`8414`.Metadata.init(issuer:endpoint:jwks:scopes:response:grants:authentication:challenge:)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(
                        try IETF.RFC.`8414`.Metadata(
                            issuer: Self.issuer,
                            endpoint: Self.endpoint,
                            scopes: Self.scopes,
                            response: Self.response,
                            grants: Self.grants
                        )
                    )
                } catch {}
            }
            Self.record("IETF.RFC.`8414`.Metadata.init(issuer:endpoint:jwks:scopes:response:grants:authentication:challenge:)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata(issuer: Self.issuer, response: Self.response))
                } catch {}
            }
            Self.record("IETF.RFC.`8414`.Metadata.init(json:)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata(json: Self.object))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata encoded and location`() {
            Self.record("IETF.RFC.`8414`.Metadata.encoded()", expected: 1) {
                Benchmark.consume(Self.metadata.encoded())
            }
            Self.record("IETF.RFC.`8414`.Metadata.location", expected: 1) {
                Benchmark.consume(Self.metadata.location)
            }
            Self.record("IETF.RFC.`8414`.Metadata.location(of:suffix:)", expected: 1) {
                do throws(IETF.RFC.`8414`.Error) {
                    Benchmark.consume(try IETF.RFC.`8414`.Metadata.location(of: Self.issuer))
                } catch {}
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata parameters`() {
            Self.record("IETF.RFC.`8414`.Metadata.issuer", expected: 1) { Benchmark.consume(Self.metadata.issuer) }
            Self.record("IETF.RFC.`8414`.Metadata.jwks", expected: 1) { Benchmark.consume(Self.metadata.jwks) }
            Self.record("IETF.RFC.`8414`.Metadata.scopes", expected: 0) { Benchmark.consume(Self.metadata.scopes) }
            Self.record("IETF.RFC.`8414`.Metadata.grants", expected: 0) { Benchmark.consume(Self.metadata.grants) }
            Self.record("IETF.RFC.`8414`.Metadata.authentication", expected: 0) {
                Benchmark.consume(Self.metadata.authentication)
            }
            Self.record("IETF.RFC.`8414`.Metadata.challenge", expected: 0) { Benchmark.consume(Self.metadata.challenge) }
            Self.record("IETF.RFC.`8414`.Metadata.endpoint", expected: 0) { Benchmark.consume(Self.metadata.endpoint) }
            Self.record("IETF.RFC.`8414`.Metadata.response", expected: 0) { Benchmark.consume(Self.metadata.response) }
            Self.record("IETF.RFC.`8414`.Metadata.supported", expected: 0) { Benchmark.consume(Self.metadata.supported) }
        }

        @Test
        func `IETF.RFC.8414.Metadata.Endpoint parameters`() {
            Self.record("IETF.RFC.`8414`.Metadata.Endpoint.authorization", expected: 1) {
                Benchmark.consume(Self.metadata.endpoint.authorization)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Endpoint.token", expected: 1) {
                Benchmark.consume(Self.metadata.endpoint.token)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Endpoint.registration", expected: 1) {
                Benchmark.consume(Self.metadata.endpoint.registration)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Endpoint.revocation", expected: 1) {
                Benchmark.consume(Self.metadata.endpoint.revocation)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Endpoint.introspection", expected: 1) {
                Benchmark.consume(Self.metadata.endpoint.introspection)
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata lists`() {
            Self.record("IETF.RFC.`8414`.Metadata.Response.types", expected: 0) {
                Benchmark.consume(Self.metadata.response.types)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Response.modes", expected: 0) {
                Benchmark.consume(Self.metadata.response.modes)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Supported.modes", expected: 0) {
                Benchmark.consume(Self.metadata.supported.modes)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Supported.grants", expected: 0) {
                Benchmark.consume(Self.metadata.supported.grants)
            }
            Self.record("IETF.RFC.`8414`.Metadata.Supported.methods", expected: 0) {
                Benchmark.consume(Self.metadata.supported.methods)
            }
        }

        @Test
        func `IETF.RFC.8414.Metadata.List`() {
            Self.record("IETF.RFC.`8414`.Metadata.List.makeIterator()", expected: 0) {
                Benchmark.consume(Self.list.makeIterator())
            }
            Self.record("IETF.RFC.`8414`.Metadata.List.Iterator.next()", expected: 1) {
                var iterator = Self.list.makeIterator()
                Benchmark.consume(iterator.next())
            }
            Self.record("IETF.RFC.`8414`.Metadata.List.count", expected: 0) { Benchmark.consume(Self.list.count) }
            Self.record("IETF.RFC.`8414`.Metadata.List.isEmpty", expected: 0) { Benchmark.consume(Self.list.isEmpty) }
            Self.record("IETF.RFC.`8414`.Metadata.List.==(_:_:)", expected: 0) {
                Benchmark.consume(Self.list == Self.other)
            }
            Self.record("IETF.RFC.`8414`.Metadata.List.contains(_:)", expected: 0) {
                Benchmark.consume(Self.list.contains("offline_access"))
            }
        }
    }
#endif
