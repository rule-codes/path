#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Path
    import Testing

    @Suite
    struct `Path.Layout.Walk Tests` {

        #if !os(Windows)
            @Test(arguments: [
                ("/usr/./local/lib/../share//foo/./bar.txt", "/usr/local/share/foo/bar.txt"),
                ("a/b/../../../c/..", ".."),
                ("../a/../..", "../.."),
            ])
            func `normalizes over positions, and knows its own result`(input: Swift.String, expected: Swift.String) throws {
                let path = try Path(validating: input)
                let normalized = path.normalized
                #expect(normalized.string == expected)
                #expect(normalized.isNormalized)
                #expect(!path.isNormalized)
            }

            @Test
            func `routes to and from a verbatim path, which keeps its parent components`() {
                let from: Path = "\\\\?\\C:\\"
                #expect(("\\\\?\\C:\\a\\..\\b" as Path).route(from: from, style: .windows) == "b")
                #expect(from.route(from: "\\\\?\\C:\\a\\..\\b" as Path, style: .windows) == nil)
            }

            @Test
            func `works the same on every store`() throws {
                let unique = try Path.Unique(validating: "/a/./b")
                let small = try Path.Small<4>(validating: "a/./b")
                let normalized = unique.normalized
                #expect(normalized.string == "/a/b")
                let ends = unique.hasSuffix(small)
                #expect(ends)
            }
        #endif
    }
#endif
