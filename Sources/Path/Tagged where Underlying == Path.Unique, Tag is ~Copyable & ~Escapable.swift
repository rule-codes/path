#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import String
    public import Tagged

    extension Tagged where Underlying == Path.Unique, Tag: ~Copyable & ~Escapable {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public init(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Cardinal) {
            unsafe self.init(_unchecked: Path.Unique(adopting: pointer, count: count))
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: Tagged.init(adopting: $0, count: Cardinal(UInt($1)))")
        @inlinable
        public init<Count: BinaryInteger>(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Count) {
            unsafe self.init(adopting: pointer, count: Cardinal(UInt(count)))
        }

        @inlinable
        public init(copying view: borrowing String::String.Borrowed) {
            self.init(_unchecked: Path.Unique(copying: view))
        }

        @inlinable
        public var count: Int { underlying.count }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public consuming func take() -> (pointer: UnsafeMutablePointer<Path.Char>, count: Int) {
            unsafe self.map { (path: consuming Path.Unique) in unsafe path.take() }.underlying
        }
    }

#endif
