#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Path_Test_Support
    import Testing

    @Suite
    struct `Path.Laws Tests` {

        @Test
        func `a conforming path counts and shows exactly the code units it was made with`() {
            #expect(Path.Laws.holds(Path.self, units: []))
            #expect(Path.Laws.holds(Path.self, units: [0x2F, 0x61, 0x2F, 0x62]))
        }
    }
#endif
