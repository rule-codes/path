#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Path
    import Testing

    @Suite
    struct `Path.Style Tests` {

        #if !os(Windows)
            @Test
            func `reads a Windows path on another system when the style says so`() throws {
                let path: Path = "C:/a/./b/../c"
                #expect(path.normalized(style: .windows) == "C:\\a\\c")
                #expect(path.normalized == "C:/a/c")
                #expect(path.root(style: .windows)?.kind == .drive)
                #expect(path.root == nil)
                #expect(path.rootless(style: .windows) == "a\\.\\b\\..\\c")
                #expect(!path.isNormalized(style: .windows))
                #expect(("C:\\a\\c" as Path).isNormalized(style: .windows))
                #expect(path.hasSuffix("..\\c" as Path, style: .windows))
                #expect(!path.hasSuffix("..\\c" as Path))
                #expect(try path.removing(components: 1..<4, style: .windows) == "C:\\a\\c")
                #expect(try path.inserting("x" as Path, at: 0, style: .windows) == "C:\\x\\a\\.\\b\\..\\c")
                #expect(("c:\\a\\b" as Path).route(from: "C:\\a\\d" as Path, style: .windows) == "..\\b")
                #expect(throws: Path.Containment.Error.escapes) {
                    try ("base" as Path).appending(contained: "..\\x" as Path, style: .windows)
                }
                #expect(try ("base" as Path).appending(contained: "x\\y" as Path, style: .windows) == "base\\x\\y")
            }

            @Test
            func `puts a separator after a share that has none`() throws {
                let share: Path = "\\\\server\\share"
                #expect(try share.inserting("a" as Path, at: 0, style: .windows) == "\\\\server\\share\\a")
            }

            @Test
            func `a rooted suffix has the same root, whatever the case of its letters`() {
                let path: Path = "C:\\a"
                #expect(path.hasSuffix("c:/a" as Path, style: .windows))
                #expect(!path.hasSuffix("D:\\a" as Path, style: .windows))
                #expect(!("a" as Path).hasSuffix("/a" as Path))
                #expect(("\\\\S\\h" as Path).hasSuffix("//s/H/" as Path, style: .windows))
                #expect(!("\\\\s\\h" as Path).hasSuffix("\\\\s\\hh" as Path, style: .windows))
            }

            @Test
            func `a verbatim path keeps its parent components on both sides of a route`() {
                let path: Path = "\\\\?\\C:\\a\\..\\b"
                #expect(path.route(from: "\\\\?\\C:\\a\\.." as Path, style: .windows) == "b")
            }
        #endif
    }
#endif
