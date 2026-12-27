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

        // CEILING: The next component is found in the units of the path: no allocation.
        @Test
        func `Path.Components.index(after:) reads the units where they are`() {
            let components = Path.Components("/usr/local/bin")
            let index = components.startIndex
            Self.record("Path.Components.index(after:)", expected: 0) {
                Benchmark.consume(components.index(after: index))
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

        // CEILING: An array scope copies each array's strings and their terminated pointer array into one allocation.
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

        // CEILING: Sharing a unique path copies its units into a path: one allocation.
        @Test
        func `Path.Unique.shared() makes a path`() {
            let path = Path.Unique(count: 4) { _ in }
            Self.record("Path.Unique.shared()", expected: 1) {
                Benchmark.consume(path.shared())
            }
        }

        // CEILING: A path made of units, of a view or of two views owns its units: one allocation.
        @Test
        func `_PathProtocol.init(_:) owns its units`() {
            let source: Path = "/usr/local/bin"
            Self.record("_PathProtocol.init(_:)", expected: 1) {
                Benchmark.consume(Path(source.content))
            }
        }

        @Test
        func `_PathProtocol.init(copying:) owns its units`() {
            let source: Path = "/usr/local/bin"
            Self.record("_PathProtocol.init(copying:)", expected: 1) {
                Benchmark.consume(Path(copying: source.view))
            }
        }

        @Test
        func `_PathProtocol.joining(_:separator:_:) makes a path`() {
            let source: Path = "/usr/local/bin"
            Self.record("_PathProtocol.joining(_:separator:_:)", expected: 1) {
                Benchmark.consume(Path.joining(source.view, separator: 0x2F, source.view))
            }
        }

        // CEILING: Each of these gives a new path, which owns its units: one allocation.
        @Test
        func `The path operations each make one path`() {
            let path: Path = "/usr/./local/bin"
            let other: Path = "a/b"
            let base: Path = "/usr/lib"
            Self.record("_PathProtocol.normalized", expected: 1) { Benchmark.consume(path.normalized) }
            Self.record("_PathProtocol.normalized(style:)", expected: 1) { Benchmark.consume(path.normalized(style: .posix)) }
            Self.record("_PathProtocol.rootless", expected: 1) { Benchmark.consume(path.rootless) }
            Self.record("_PathProtocol.rootless(style:)", expected: 1) { Benchmark.consume(path.rootless(style: .posix)) }
            Self.record("_PathProtocol.route(from:style:)", expected: 1) { Benchmark.consume(path.route(from: base)) }
            Self.record("_PathProtocol.init(checking:)", expected: 1) { Benchmark.consume(Path(checking: "/usr/local/bin")) }
            Self.record("_PathProtocol.appending(contained:style:)", expected: 1) {
                do throws(Path.Containment.Error) {
                    Benchmark.consume(try path.appending(contained: other))
                } catch {}
            }
            Self.record("_PathProtocol.replacing(components:with:style:)", expected: 1) {
                do throws(Path.Components.Error) {
                    Benchmark.consume(try path.replacing(components: 0..<1, with: other))
                } catch {}
            }
            Self.record("_PathProtocol.inserting(_:at:style:)", expected: 1) {
                do throws(Path.Components.Error) {
                    Benchmark.consume(try path.inserting(other, at: 0))
                } catch {}
            }
            Self.record("_PathProtocol.removing(components:style:)", expected: 1) {
                do throws(Path.Components.Error) {
                    Benchmark.consume(try path.removing(components: 0..<1))
                } catch {}
            }
        }

        // CEILING: The unique path is one allocation; a push past its room moves the units to a larger one.
        @Test
        func `Path.Unique.push(_:separator:) makes a larger buffer`() {
            let name: Path = "child"
            Self.record("Path.Unique.push(_:separator:)", expected: 2) {
                var path = Path.Unique(copying: name.view)
                path.push(name.view, separator: 0x2F)
                Benchmark.consume(path.count)
            }
        }

        // CEILING: Truncating, taking and adopting keep the buffer of the unique path, the one allocation here.
        @Test
        func `Path.Unique.truncate(to:), take() and init(adopting:count:) keep the buffer`() {
            let name: Path = "child"
            Self.record("Path.Unique.truncate(to:)", expected: 1) {
                var path = Path.Unique(copying: name.view)
                path.truncate(to: 2)
                Benchmark.consume(path.count)
            }
            Self.record("Path.Unique.init(adopting:count:)", expected: 1) {
                let (pointer, count) = unsafe Path.Unique(copying: name.view).take()
                let path = unsafe Path.Unique(adopting: pointer, count: Cardinal(UInt(count)))
                Benchmark.consume(path.count)
            }
        }

        @Test
        func `Path.Layout and its walk read the units where they are`() {
            let path: Path = "/usr/local/bin"
            Self.record("Path.Layout.component(from:)", expected: 0) {
                Benchmark.consume(path.layout().component(from: 0))
            }
            Self.record("Path.Layout.component(before:)", expected: 0) {
                Benchmark.consume(path.layout().component(before: 14))
            }
            Self.record("Path.Layout.Walk.component(in:)", expected: 0) {
                let layout = path.layout()
                var walk = layout.resolvedWalk
                Benchmark.consume(walk.component(in: layout))
            }
        }
    }
#endif
