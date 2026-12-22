#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import String
    public import Tagged

    extension Tagged where Underlying == Path, Tag: ~Copyable & ~Escapable {

        public typealias Error = Path.Error

        public typealias String = Path.String

        public typealias Resolution = Path.Resolution

        public typealias Canonical = Path.Canonical
    }

    extension Tagged where Underlying == Path, Tag: ~Copyable & ~Escapable {

        @inlinable
        public static var scope: Path.String.Scope { Path.String.Scope() }
    }

    extension Tagged where Underlying == Path, Tag: ~Copyable & ~Escapable {

        @inlinable
        public init(copying view: borrowing String::String.Borrowed) {
            self.init(_unchecked: Path(copying: view))
        }

        @inlinable
        public init(_ span: Swift::Span<Path.Char>) {
            self.init(_unchecked: Path(span))
        }

        @inlinable
        public var count: Int { underlying.count }
    }

#endif
