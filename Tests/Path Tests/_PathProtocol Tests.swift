import Path
import Testing

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)

    @Suite
    struct `_PathProtocol Tests` {

        @Test
        func `checking takes a text validating takes`() {
            #expect(Path(checking: "/usr/bin")?.string == `Path Tests`.native("/usr/bin"))
        }

        @Test
        func `checking is nil for a text validating refuses`() {
            #expect(Path(checking: "") == nil)
            #expect(Path(checking: "a\nb") == nil)
        }

        @Test
        func `portable separates components with a slash on every platform`() {
            #expect(("Sources/A/File.swift" as Path).portable == "Sources/A/File.swift")
        }
    }

#endif
