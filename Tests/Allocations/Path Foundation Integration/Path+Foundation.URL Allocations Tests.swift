#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Path_Foundation_Integration
    import Testing

    extension Allocations {

        // CEILING: Foundation takes a path as a string, one allocation, and its URL makes two of its own.
        @Test
        func `Foundation.URL.init(_:) makes the string that Foundation reads`() {
            let path: Path = "/Users/a/Letters/Rekening maart.pdf"
            Self.record("Foundation.URL.init(_:)", expected: 3) {
                Benchmark.consume(Foundation.URL(path))
            }
        }

        // CEILING: Foundation gives a URL's path as a string, one allocation, and the path owns its units: one more.
        @Test
        func `Path.init(_:) owns its units, read from Foundation's string`() {
            let url = Foundation.URL(filePath: "/Users/a/Letters/Rekening maart.pdf")
            Self.record("Path.init(_:)", expected: 2) {
                do throws(Path.Error) {
                    Benchmark.consume(try Path(url))
                } catch {}
            }
        }
    }
#endif
