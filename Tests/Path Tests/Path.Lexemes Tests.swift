#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Testing

    @testable import Path

    @Suite
    struct `Path.Lexemes Tests` {

        private static func read(_ text: String, _ style: Path.Style = .posix) -> Path.Lexemes {
            #if os(Windows)
                Path.Lexemes(Array(text.utf16), style: style)
            #else
                Path.Lexemes(Array(text.utf8), style: style)
            #endif
        }

        private static func text(_ lexemes: Path.Lexemes) -> String {
            String(decoding: lexemes.units, as: Path.Codec.self)
        }

        @Test(arguments: [
            ("/", "/"), ("//a///b//", "/a/b"), ("a/./b/.", "a/b"), ("a/b/..", "a"), ("a/..", "."),
            ("../a", "../a"), ("a/../../b", "../b"), ("/..", "/"), ("/../../a", "/a"), (".", "."),
            ("./", "."), ("...", "..."), ("a\\..", "a\\.."),
        ])
        func `normalizes POSIX text, and twice as once`(input: String, expected: String) {
            let once = Self.read(input).normalized
            #expect(Self.text(once) == expected)
            #expect(Self.text(Self.read(Self.text(once)).normalized) == expected)
        }

        @Test
        func `an empty path has no root and no component`() {
            let empty = Self.read("")
            #expect(empty.kind == nil && empty.components.isEmpty)
            #expect(Self.text(empty.normalized) == ".")
            #expect(empty.hasSuffix(empty))
            #expect(Self.read("a").route(from: empty).map(Self.text) == "a")
        }

        @Test(arguments: [
            ("C:\\a", Path.Root.Kind.drive, "C:\\", 1),
            ("C:/a/b", .drive, "C:\\", 2),
            ("C:a", .driveRelative, "C:", 1),
            ("\\a", .directory, "\\", 1),
            ("\\\\server\\share\\a", .share, "\\\\server\\share\\", 1),
            ("//server/share", .share, "\\\\server\\share", 0),
            ("\\\\?\\C:\\a\\..", .verbatim, "\\\\?\\C:\\", 2),
            ("\\\\?\\UNC\\s\\h\\a", .verbatim, "\\\\?\\UNC\\s\\h\\", 1),
        ])
        func `reads each Windows root`(input: String, kind: Path.Root.Kind, root: String, count: Int) {
            let lexemes = Self.read(input, .windows)
            #expect(lexemes.kind == kind)
            #expect(String(decoding: lexemes.root, as: Path.Codec.self) == root)
            #expect(lexemes.components.count == count)
        }

        @Test(arguments: [
            ("C:\\a\\..\\..", "C:\\"), ("C:..\\a", "C:..\\a"), ("\\\\s\\h\\..\\a", "\\\\s\\h\\a"),
            ("\\\\?\\C:\\a\\..", "\\\\?\\C:\\a\\.."), ("a\\..\\c:x", ".\\c:x"), ("a/b\\..", "a"),
        ])
        func `normalizes Windows text, and twice as once`(input: String, expected: String) {
            let once = Self.read(input, .windows).normalized
            #expect(Self.text(once) == expected)
            #expect(Self.text(Self.read(expected, .windows).normalized) == expected)
        }

        @Test(arguments: [("x/y", "/base/x/y"), ("x/../y/", "/base/y"), (".", "/base"), ("a/..", "/base")])
        func `joins what stays below the base`(input: String, expected: String) throws {
            #expect(Self.text(try Self.read("/base").contained(Self.read(input))) == expected)
        }

        @Test(arguments: [
            ("..", Path.Style.posix, Path.Containment.Error.escapes),
            ("a/../../b", .posix, .escapes),
            ("/etc", .posix, .rooted),
            ("a\\..\\../x", .windows, .escapes),
            ("..\\x", .windows, .escapes),
            (".. \\x", .windows, .escapes),
            ("C:x", .windows, .rooted),
            ("a\\c:x", .windows, .escapes),
            ("\\x", .windows, .rooted),
        ])
        func `refuses what leaves the base`(input: String, style: Path.Style, error: Path.Containment.Error) {
            #expect(throws: error) { try Self.read("base", style).contained(Self.read(input, style)) }
        }

        @Test(arguments: [
            ("/a/b/c", "/a/d", "../b/c"), ("/a", "/a/b/c", "../.."), ("/a/b", "/a/b/", "."),
            ("/", "/a", ".."), ("a/b", "c", "../a/b"), ("../a", "../b", "../a"),
        ])
        func `leads from a base to a target`(target: String, base: String, expected: String) throws {
            let route = try #require(Self.read(target).route(from: Self.read(base)))
            #expect(Self.text(route) == expected)
            let joined = Self.text(Self.read(base)) + "/" + Self.text(route)
            #expect(Self.read(joined).normalized == Self.read(target).normalized)
        }

        @Test
        func `has no route between roots, or from above where the two part`() {
            #expect(Self.read("/a").route(from: Self.read("a")) == nil)
            #expect(Self.read("a").route(from: Self.read("../b")) == nil)
            #expect(Self.read("C:\\a", .windows).route(from: Self.read("D:\\a", .windows)) == nil)
            #expect(Self.read("C:\\a", .windows).route(from: Self.read("c:\\b", .windows)) != nil)
        }

        @Test
        func `ends with components, and a rooted suffix is the whole path`() {
            let path: Path = "/usr/local/lib"
            #expect(path.hasSuffix("local/lib" as Path))
            #expect(!path.hasSuffix("cal/lib" as Path))
            #expect(path.hasSuffix("/usr/local/lib" as Path))
            #expect(!path.hasSuffix("/local/lib" as Path))
        }

        #if !os(Windows)
            @Test
            func `gives the root and the path without it`() {
                let path: Path = "/a/b"
                #expect(path.root == Path.Root(kind: .directory, path: "/"))
                #expect(path.rootless == "a/b")
                #expect(("/" as Path).rootless == nil)
                #expect(("a" as Path).root == nil)
            }

            @Test
            func `says whether a path is normalized`() {
                #expect(("a//b/../c" as Path).normalized == "a/c")
                #expect(("/a/c" as Path).isNormalized)
                #expect(!("/a/c/" as Path).isNormalized)
                #expect(unsafe !Path(count: 0) { _ in }.isNormalized)
            }

            @Test
            func `replaces, inserts and removes components after the root`() throws {
                let path: Path = "/a/b/c"
                #expect(try path.replacing(components: 1..<2, with: "x/y" as Path) == "/a/x/y/c")
                #expect(try path.inserting("x" as Path, at: 0) == "/x/a/b/c")
                #expect(try path.inserting("x" as Path, at: 3) == "/a/b/c/x")
                #expect(try path.removing(components: 2..<3) == "/a/b")
                #expect(try path.removing(components: 0..<3) == "/")
                #expect(try ("a" as Path).removing(components: 0..<1) == nil)
            }

            @Test
            func `refuses a replacement with a root, and components the path does not have`() throws {
                let path: Path = "/a/b"
                #expect(throws: Path.Components.Error.rooted) { try path.replacing(components: 0..<1, with: "/x" as Path) }
                #expect(throws: Path.Components.Error.rooted) { try path.inserting("/x" as Path, at: 0) }
                #expect(throws: Path.Components.Error.outside) { try path.inserting("x" as Path, at: 3) }
                #expect(throws: Path.Components.Error.outside) { try path.removing(components: 1..<3) }
                #expect(throws: Path.Components.Error.outside) { try path.removing(components: 0..<Ordinal(UInt.max)) }
            }

            @Test
            func `appends a contained path to a path`() throws {
                let base: Path = "/srv/"
                #expect(try base.appending(contained: "a/b" as Path) == "/srv/a/b")
                #expect(throws: Path.Containment.Error.escapes) { try base.appending(contained: "../a" as Path) }
                #expect(("/a/b" as Path).route(from: "/a/c" as Path) == "../b")
            }
        #endif
    }
#endif
