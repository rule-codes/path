import Path
import Testing

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)

    extension `Path Tests` {
        @Suite
        struct Components {}
    }

    extension `Path Tests`.Components {

        @Test
        func `components skip every separator, both ways`() throws {
            let components = Path.Components(try Path(validating: "/usr//local/bin/"))
            #expect(components.map(\.string) == ["usr", "local", "bin"])
            #expect(components.reversed().map(\.string) == ["bin", "local", "usr"])
            #expect(components.count == 3)
        }

        @Test
        func `the last component needs no separator after it, nor the first one before it`() throws {
            let components = Path.Components(try Path(validating: "usr/bin"))
            #expect(components.map(\.string) == ["usr", "bin"])
            #expect(components.reversed().map(\.string) == ["bin", "usr"])
        }

        @Test
        func `components are equal when their paths are, not when their names are`() throws {
            let components = Path.Components(try Path(validating: "usr/bin"))
            #expect(components == Path.Components(try Path(validating: "usr/bin")))
            #expect(components != Path.Components(try Path(validating: "usr//bin")))
        }

        @Test
        func `a root has no components`() throws {
            #expect(Path.Components(try Path(validating: "/")).isEmpty)
        }

        @Test
        func `the end is where the last component is found, and holds none itself`() throws {
            let components = Path.Components(try Path(validating: "a/b"))
            #expect(components.index(before: components.endIndex) == 2)
            #expect(components[2].string == "b")
            #expect(components.index(after: 2) == components.endIndex)
        }

        @Test
        func `a literal is a path`() {
            let path: Path = "a/b"
            #if os(Windows)
                #expect(path.string == "a\\b")
            #else
                #expect(path.string == "a/b")
            #endif
        }
    }

    #if os(Windows)
        extension `Path Tests`.Components {

            @Test
            func `a drive is a component and a backslash a separator`() {
                let path: Path = "C:\\Users/a"
                #expect(Path.Components(path).map(\.string) == ["C:", "Users", "a"])
            }

            @Test
            func `a verbatim literal keeps its slashes`() {
                let path: Path = "\\\\?\\C:/a"
                #expect(path.string == "\\\\?\\C:/a")
            }
        }
    #endif

#endif
