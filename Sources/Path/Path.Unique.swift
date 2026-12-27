#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import String

    extension Path {

        @frozen
        @safe
        public struct Unique: ~Copyable {

            @usableFromInline
            internal var _base: UnsafeMutablePointer<Char>

            @usableFromInline
            internal var _count: Int

            @usableFromInline
            internal var _capacity: Int

            @inlinable
            @unsafe
            internal init(_base base: UnsafeMutablePointer<Char>, count: Int, capacity: Int) {
                unsafe self._base = base
                self._count = count
                self._capacity = capacity
            }

            deinit {
                unsafe _base.deallocate()
            }
        }
    }

    extension Path.Unique: _PathProtocol {

        @inlinable
        @unsafe
        public init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void) {
            let count = Int(bitPattern: count)
            precondition(count >= 0 && count < Int.max, "A path and its terminator fit in memory")
            let base = UnsafeMutablePointer<Path.Char>.allocate(capacity: count + 1)
            unsafe body(base)
            unsafe base[count] = String::String.terminator
            unsafe self.init(_base: base, count: count, capacity: count)
        }

        @inlinable
        public var count: Int { _count }

        @inlinable
        public var view: Path.Borrowed {
            @_lifetime(borrow self) borrowing get {
                let view = unsafe Path.Borrowed(UnsafePointer(_base), count: Cardinal(UInt(bitPattern: _count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

    extension Path.Unique {

        @inlinable
        @unsafe
        public init(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Cardinal) {
            let count = Int(bitPattern: count)
            precondition(
                unsafe count >= 0 && pointer[count] == String::String.terminator,
                "An adopted buffer ends in a terminator"
            )
            unsafe self.init(_base: pointer, count: count, capacity: count)
        }

        @unsafe
        @inlinable
        public consuming func take() -> (pointer: UnsafeMutablePointer<Path.Char>, count: Int) {
            let result = unsafe (_base, _count)
            discard self
            return unsafe result
        }

        @inlinable
        public borrowing func shared() -> Path {
            Path(copying: view)
        }
    }

    extension Path.Unique {

        @inlinable
        public mutating func push(_ suffix: borrowing Path.Borrowed, separator: Path.Char?) {
            let gap = separator == nil ? 0 : 1
            let start = _count + gap
            let total = start + suffix.count
            if total > _capacity {
                let capacity = Swift::max(total, _capacity &* 2)
                let base = UnsafeMutablePointer<Path.Char>.allocate(capacity: capacity + 1)
                unsafe base.moveInitialize(from: _base, count: _count)
                unsafe _base.deallocate()
                unsafe _base = base
                _capacity = capacity
            }
            if let separator {
                unsafe _base[_count] = separator
            }
            unsafe (_base + start)._fill(from: suffix.pointer, count: suffix.count)
            _count = total
            unsafe _base[_count] = String::String.terminator
        }

        @inlinable
        public mutating func truncate(to count: Cardinal) {
            _count = Swift::min(Int(clamping: count), _count)
            unsafe _base[_count] = String::String.terminator
        }
    }

#endif
