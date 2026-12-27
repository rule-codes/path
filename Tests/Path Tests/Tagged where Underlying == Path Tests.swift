#if (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))
    import Path
    import String
    import Tagged
    import Testing

    extension `Path Tests` {
        @Suite
        struct Tagged {

            fileprivate enum Fixture {}
        }
    }

    extension `Path Tests`.Tagged {

        @Test
        func `copying a string view preserves the path length`() throws {
            let string = try String(ascii: "swift")
            let path = Tagged::Tagged<Fixture, Path>(copying: string.view)

            #expect(path.count == 5)
        }

        @Test
        func `a tagged path holds the units of a span`() {
            let source: Path = "swift"
            #expect(Tagged::Tagged<Fixture, Path>(source.content).underlying == source)
        }

        @Test
        func `tagged namespace forwards Path namespaces`() {
            let _: Tagged::Tagged<Fixture, Path>.Error.Type = Path.Error.self
            let _: Tagged::Tagged<Fixture, Path>.String.Type = Path.String.self
            let _: Tagged::Tagged<Fixture, Path>.Resolution.Type = Path.Resolution.self
            let _: Tagged::Tagged<Fixture, Path>.Canonical.Type = Path.Canonical.self
            let _: Path.String.Scope = Tagged::Tagged<Fixture, Path>.scope
        }

        @Test
        func `take transfers the tagged path buffer`() throws {
            let string = try String(ascii: "path")
            let path = Tagged::Tagged<Fixture, Path.Unique>(copying: string.view)
            #expect(path.count == 4)
            let (pointer, count) = unsafe path.take()
            defer { unsafe pointer.deallocate() }

            #expect(count == 4)
        }
    }

#endif
