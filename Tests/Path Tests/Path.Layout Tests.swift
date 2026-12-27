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

        @Test(arguments: [
            ("/a//bc/", Path.Style.posix, [4..<6, 1..<2] as [Swift.Range<Ordinal>]),
            ("/", .posix, []),
            ("C:\\a/b", .windows, [5..<6, 3..<4]),
        ])
        func `gives the components before a position, last first`(
            text: Swift.String,
            style: Path.Style,
            components: [Swift.Range<Ordinal>]
        ) throws {
            #if !os(Windows)
                let path = try Path(validating: text)
                let layout = path.layout(style: style)
                var found: [Swift.Range<Ordinal>] = []
                var position = Ordinal(UInt(layout.units.count))
                while let component = layout.component(before: position) {
                    found.append(component)
                    position = component.lowerBound
                }
                #expect(found == components)
            #endif
        }

        @Test
        func `a position past the end has no component after it, and the last one before it`() throws {
            let path = try Path(validating: "a/bc")
            let layout = path.layout()
            let far = Ordinal(UInt.max)
            #expect(layout.component(from: 4) == nil)
            #expect(layout.component(from: far) == nil)
            #expect(layout.component(before: far) == 2..<4)
        }

        @Test
        func `takes units that hold no root as components from the start`() throws {
            #if !os(Windows)
                let path = try Path(validating: "C:\\a")
                let layout = Path.Layout(rootless: path.layout(style: .windows).units, style: .windows)
                #expect(layout.rootEnd == 0)
                #expect(layout.component(from: 0) == 0..<2)
            #endif
        }
    }
#endif
