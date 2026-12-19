#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import String
    public import Tagged

    extension Tagged where Underlying == Path.Unique, Tag: ~Copyable & ~Escapable {

        @inlinable
        @unsafe
        public init(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Cardinal) {
            unsafe self.init(_unchecked: Path.Unique(adopting: pointer, count: count))
        }

        @inlinable
        public init(copying view: borrowing String::String.Borrowed) {
            self.init(_unchecked: Path.Unique(copying: view))
        }

        @inlinable
        public var count: Int { underlying.count }

        @unsafe
        @inlinable
        public consuming func take() -> (pointer: UnsafeMutablePointer<Path.Char>, count: Int) {
            unsafe self.map { (path: consuming Path.Unique) in unsafe path.take() }.underlying
        }
    }

#endif
