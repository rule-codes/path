#if os(macOS) || os(Linux) || os(Windows)
    import Path
    import Testing

    @Suite
    struct `Path Precondition Tests` {

        @Test(arguments: [-1, 3])
        func `a component stands at a position of the path`(position: Int) async throws {
            let result = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [position = position as Int] in
                _ = Path.Components("a/b")[position]
            }
            Self.expect("The position is an index of the components", in: result.standardErrorContent)
        }

        @Test(arguments: [-1, 3])
        func `the next component is asked from a position of the path`(position: Int) async throws {
            let result = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [position = position as Int] in
                _ = Path.Components("a/b").index(after: position)
            }
            Self.expect("The position is an index of the components", in: result.standardErrorContent)
        }

        @Test(arguments: [0, 4])
        func `the component before is asked from past the start, and at most from the end`(position: Int) async throws {
            let result = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [position = position as Int] in
                _ = Path.Components("a/b").index(before: position)
            }
            Self.expect("The position is past the start of the components", in: result.standardErrorContent)
        }

        @Test(arguments: [UInt(Int.max), UInt(Int.max) + 1])
        func `a path has room for its terminator`(count: UInt) async throws {
            let shared = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [count = count as UInt] in
                _ = unsafe Path(count: Cardinal(count)) { _ in }
            }
            Self.expect("A path and its terminator fit in memory", in: shared.standardErrorContent)
            let unique = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [count = count as UInt] in
                _ = unsafe Path.Unique(count: Cardinal(count)) { _ in }.count
            }
            Self.expect("A path and its terminator fit in memory", in: unique.standardErrorContent)
            let small = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                [count = count as UInt] in
                _ = unsafe Path.Small<4>(count: Cardinal(count)) { _ in }
            }
            Self.expect("A path and its terminator fit in memory", in: small.standardErrorContent)
        }

        @Test
        func `an adopted buffer ends in a terminator`() async throws {
            let result = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
                let buffer = UnsafeMutablePointer<Path.Char>.allocate(capacity: 2)
                unsafe buffer.initialize(repeating: 0x61, count: 2)
                _ = unsafe Path.Unique(adopting: buffer, count: 1).count
            }
            Self.expect("An adopted buffer ends in a terminator", in: result.standardErrorContent)
        }

        @Test
        func `a literal is a valid path, stem or extension`() async {
            await #expect(processExitsWith: .failure) { _ = Path(stringLiteral: "") }
            await #expect(processExitsWith: .failure) { _ = Path.Stem(stringLiteral: "") }
            await #expect(processExitsWith: .failure) { _ = Path.Extension(stringLiteral: "") }
        }

        private static func expect(_ message: Swift.String, in output: [UInt8]) {
            #if DEBUG
                let text = Swift.String(decoding: output, as: UTF8.self)
                #expect(text.contains(message), "\(text)")
            #endif
        }
    }
#endif
