#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Path
    import Testing

    @Suite
    struct `Path.Layout Tests` {

        @Test(arguments: [
            ("/a//bc/", Path.Style.posix, 1 as Ordinal, [1..<2, 4..<6] as [Swift.Range<Ordinal>]),
            ("a", .posix, 0, [0..<1]),
            ("/", .posix, 1, []),
            ("C:\\a/b", .windows, 3, [3..<4, 5..<6]),
            ("\\\\s\\h\\a", .windows, 6, [6..<7]),
            ("\\\\?\\C:\\a/b", .windows, 7, [7..<10]),
        ])
        func `says where the root ends and each component begins`(
            text: Swift.String,
            style: Path.Style,
            rootEnd: Ordinal,
            components: [Swift.Range<Ordinal>]
        ) throws {
            #if !os(Windows)
                let path = try Path(validating: text)
                let layout = path.layout(style: style)
                var found: [Swift.Range<Ordinal>] = []
                var position = layout.rootEnd
                while let component = layout.component(from: position) {
                    found.append(component)
                    position = component.upperBound
                }
                #expect(layout.rootEnd == rootEnd)
                #expect(found == components)
            #endif
        }
    }
#endif
