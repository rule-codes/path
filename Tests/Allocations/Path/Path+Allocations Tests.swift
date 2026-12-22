#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import Ordinal
    import Path
    import Testing

    extension Allocations {

        // CEILING: A path owns its units: making one is one allocation.
        @Test
        func `Path.init(stringLiteral:) owns its units`() {
            Self.record("Path.init(stringLiteral:)", expected: 1) {
                Benchmark.consume(Path(stringLiteral: "/usr/local/bin"))
            }
        }

        // CEILING: Validating a string makes the path that owns its units: one allocation.
        @Test
        func `_PathProtocol.init(validating:) owns its units`() {
            Self.record("_PathProtocol.init(validating:)", expected: 1) {
                do throws(Path.Error) {
                    Benchmark.consume(try Path(validating: "/usr/local/bin"))
                } catch {}
            }
        }

        // CEILING: A component is a path of its own: one allocation.
        @Test
        func `Path.Components.subscript(_:) makes a path`() {
            let components = Path.Components("/usr/local/bin")
            let index = components.startIndex
            Self.record("Path.Components.subscript(_:)", expected: 1) {
                Benchmark.consume(components[index])
            }
        }

        // CEILING: A scope copies each string into a terminated path: one allocation per string.
        @Test
        func `Path.String.Scope.callAsFunction(_:_:) copies its string`() {
            Self.record("Path.String.Scope.callAsFunction(_:_:)", expected: 1) {
                do {
                    Benchmark.consume(try Path.scope("/usr/local/bin") { path in path.count })
                } catch {}
            }
        }

        @Test
        func `Path.String.Scope.callAsFunction(_:_:_:) copies its two strings`() {
            Self.record("Path.String.Scope.callAsFunction(_:_:_:)", expected: 2) {
                do {
                    Benchmark.consume(try Path.scope("/usr/local/bin", "/tmp") { a, b in a.count + b.count })
                } catch {}
            }
        }

        @Test
        func `Path.String.Scope.callAsFunction(_:_:_:_:) copies its three strings`() {
            Self.record("Path.String.Scope.callAsFunction(_:_:_:_:)", expected: 3) {
                do {
                    Benchmark.consume(
                        try Path.scope("/usr/local/bin", "/tmp", "/var") { a, b, c in a.count + b.count + c.count }
                    )
                } catch {}
            }
        }

        // CEILING: A body that throws the scope's own error gets the same copy: one allocation.
        @Test
        func `Path.String.Scope.callAsFunction with a body that throws the scope's error copies its string`() {
            Self.record(
                "Path.String.Scope.callAsFunction(_: S, _: (borrowing Path.Borrowed) throws(Path.String.Error<NestedBody>) -> R)",
                expected: 1
            ) {
                do throws(Path.String.Error<Path.Error>) {
                    Benchmark.consume(
                        try Path.scope("/usr/local/bin") { path throws(Path.String.Error<Path.Error>) in path.count }
                    )
                } catch {}
            }
        }

        // CEILING: An array scope copies its strings and their terminated pointer array into one allocation.
        @Test
        func `Path.String.Scope.Array.callAsFunction(_:_:) makes one block`() {
            let strings = ["/bin/sh", "-c", "true"]
            Self.record("Path.String.Scope.Array.callAsFunction(_:_:)", expected: 1) {
                do {
                    Benchmark.consume(try unsafe Path.scope.array(strings) { pointers in unsafe pointers[0] != nil })
                } catch {}
            }
        }

        @Test
        func `Path.String.Scope.Array.callAsFunction(_:_:_:) makes one block per array`() {
            let arguments = ["/bin/sh", "-c", "true"]
            let environment = ["PATH=/usr/bin"]
            Self.record("Path.String.Scope.Array.callAsFunction(_:_:_:)", expected: 2) {
                do {
                    Benchmark.consume(
                        try unsafe Path.scope.array(arguments, environment) { a, b in
                            unsafe a[0] != nil && b[0] != nil
                        }
                    )
                } catch {}
            }
        }

        // CEILING: A body that throws the scope's own error gets the same blocks: one allocation per array.
        @Test
        func `Path.String.Scope.Array.callAsFunction with a body that throws the scope's error makes one block`() {
            let strings = ["/bin/sh", "-c", "true"]
            Self.record(
                "Path.String.Scope.Array.callAsFunction(_: [S], _: (UnsafePointer<UnsafePointer<Path.Char>?>) throws(Path.String.Error<E>) -> R)",
                expected: 1
            ) {
                do throws(Path.String.Error<Path.Error>) {
                    Benchmark.consume(
                        try unsafe Path.scope.array(strings) { pointers throws(Path.String.Error<Path.Error>) in
                            unsafe pointers[0] != nil
                        }
                    )
                } catch {}
            }
        }

        @Test
        func `Path.String.Scope.Array.callAsFunction with a body that throws the scope's error makes one block per array`() {
            let arguments = ["/bin/sh", "-c", "true"]
            let environment = ["PATH=/usr/bin"]
            Self.record(
                "Path.String.Scope.Array.callAsFunction(_: [S1], _: [S2], _: (UnsafePointer<UnsafePointer<Path.Char>?>, UnsafePointer<UnsafePointer<Path.Char>?>) throws(Path.String.Error<E>) -> R)",
                expected: 2
            ) {
                do throws(Path.String.Error<Path.Error>) {
                    Benchmark.consume(
                        try unsafe Path.scope.array(arguments, environment) { a, b throws(Path.String.Error<Path.Error>) in
                            unsafe a[0] != nil && b[0] != nil
                        }
                    )
                } catch {}
            }
        }

        // CEILING: A prefix, a suffix and a unique path each own their units: one allocation.
        @Test
        func `_PathProtocol.prefix(_:) makes a path`() {
            let path: Path = "/usr/local/bin"
            Self.record("_PathProtocol.prefix(_:)", expected: 1) {
                Benchmark.consume(path.prefix(4 as Cardinal))
            }
        }

        @Test
        func `_PathProtocol.suffix(from:) makes a path`() {
            let path: Path = "/usr/local/bin"
            Self.record("_PathProtocol.suffix(from:)", expected: 1) {
                Benchmark.consume(path.suffix(from: 5 as Ordinal))
            }
        }

        @Test
        func `Path.Unique.init(count:initializingWith:) owns its units`() {
            Self.record("Path.Unique.init(count:initializingWith:)", expected: 1) {
                Benchmark.consume(Path.Unique(count: 4) { _ in })
            }
        }

        // SAFETY: made once and only read after: no test mutates it, so no access races.
        nonisolated(unsafe) static let uniquePath = Path.Unique(count: 4) { _ in }

        // CEILING: Sharing a unique path copies its units into a path: one allocation.
        @Test
        func `Path.Unique.shared() makes a path`() {
            Self.record("Path.Unique.shared()", expected: 1) {
                Benchmark.consume(Self.uniquePath.shared())
            }
        }
    }
#endif
