#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public init?(checking string: Swift::String) {
            do throws(Path.Error) {
                try self.init(validating: string)
            } catch {
                return nil
            }
        }
    }

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import String

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        internal var _lexemes: Path.Lexemes {
            let units = unsafe Array(UnsafeBufferPointer(start: view.pointer, count: view.count))
            return Path.Lexemes(units, style: .native)
        }

        @inlinable
        public var root: Path.Root? {
            let lexemes = _lexemes
            guard let kind = lexemes.kind else { return nil }
            return Path.Root(kind: kind, path: Path(lexemes.root.span))
        }

        @inlinable
        public var rootless: Self? {
            var lexemes = _lexemes
            (lexemes.kind, lexemes.root) = (nil, [])
            let units = lexemes.units
            return units.isEmpty ? nil : Self(units.span)
        }

        @inlinable
        public var normalized: Self { Self(_lexemes.normalized.units.span) }

        @inlinable
        public var isNormalized: Bool {
            let normal = _lexemes.normalized.units
            return unsafe normal.elementsEqual(UnsafeBufferPointer(start: view.pointer, count: view.count))
        }

        @inlinable
        public borrowing func appending<Other: _PathProtocol & ~Copyable>(
            contained other: borrowing Other
        ) throws(Path.Containment.Error) -> Self {
            Self(try _lexemes.contained(other._lexemes).units.span)
        }

        @inlinable
        public borrowing func hasSuffix<Other: _PathProtocol & ~Copyable>(_ other: borrowing Other) -> Bool {
            _lexemes.hasSuffix(other._lexemes)
        }

        @inlinable
        public borrowing func replacing<Other: _PathProtocol & ~Copyable>(
            components range: Swift::Range<Ordinal>,
            with replacement: borrowing Other
        ) -> Self? {
            let other = replacement._lexemes
            precondition(other.kind == nil, "A replacement is a path without a root")
            return _replacing(range, with: other.components)
        }

        @inlinable
        public borrowing func inserting<Other: _PathProtocol & ~Copyable>(
            _ other: borrowing Other,
            at position: Ordinal
        ) -> Self? {
            replacing(components: position..<position, with: other)
        }

        @inlinable
        public borrowing func removing(components range: Swift::Range<Ordinal>) -> Self? {
            _replacing(range, with: [])
        }

        @inlinable
        internal borrowing func _replacing(_ range: Swift::Range<Ordinal>, with other: [[Path.Char]]) -> Self? {
            var lexemes = _lexemes
            let bounds = Int(bitPattern: range.lowerBound)..<Int(bitPattern: range.upperBound)
            lexemes.components.replaceSubrange(bounds, with: other)
            let units = lexemes.units
            return units.isEmpty ? nil : Self(units.span)
        }

        @inlinable
        public borrowing func route<Other: _PathProtocol & ~Copyable>(from base: borrowing Other) -> Self? {
            _lexemes.route(from: base._lexemes).map { Self($0.units.span) }
        }
    }

#endif
