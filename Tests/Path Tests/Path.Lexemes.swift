#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)
    import Path

    extension Path {

        struct Lexemes: Equatable {
            let style: Style
            let units: [Path.Char]

            init(_ units: [Path.Char], style: Style) {
                self.units = units
                self.style = style
            }
        }
    }

    extension Path.Lexemes {

        private var path: Path { Path(units.span) }

        private func held(_ path: borrowing Path) -> Self {
            let span = path.content
            return Self((0..<span.count).map { span[$0] }, style: style)
        }

        var kind: Path.Root.Kind? { path.root(style: style)?.kind }

        var root: [Path.Char] { path.root(style: style).map { held($0.path).units } ?? [] }

        var components: [[Path.Char]] {
            let path = path
            let layout = path.layout(style: style)
            var components: [[Path.Char]] = []
            var position = layout.rootEnd
            while let range = layout.component(from: position) {
                components.append(Array(units[Int(bitPattern: range.lowerBound)..<Int(bitPattern: range.upperBound)]))
                position = range.upperBound
            }
            return components
        }

        var normalized: Self { held(path.normalized(style: style)) }

        func contained(_ other: Self) throws(Path.Containment.Error) -> Self {
            held(try path.appending(contained: other.path, style: style))
        }

        func hasSuffix(_ other: Self) -> Bool { path.hasSuffix(other.path, style: style) }

        func route(from base: Self) -> Self? { path.route(from: base.path, style: style).map { held($0) } }
    }
#endif
