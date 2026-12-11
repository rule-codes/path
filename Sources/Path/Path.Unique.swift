#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import String

    extension Path {

        @frozen
        @safe
        // swift-linter:disable:next unchecked sendable without reason
        // REASON: the path owns `_base` alone: it is `~Copyable`, so one value at a time reaches the buffer,
        // and a value sent to another thread takes the buffer with it.
        public struct Unique: ~Copyable, @unchecked Sendable {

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
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void) {
            let count = Int(bitPattern: count)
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
                let view = unsafe Path.Borrowed(UnsafePointer(_base), count: Cardinal(UInt(_count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

    extension Path.Unique {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public init(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Cardinal) {
            let count = Int(bitPattern: count)
            #if DEBUG
                precondition(
                    unsafe pointer[count] == String::String.terminator,
                    "Path.Unique: adopted buffer must be null-terminated"
                )
            #endif
            unsafe self.init(_base: pointer, count: count, capacity: count)
        }

        @unsafe
        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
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
            let total = _count + gap + suffix.count
            if total > _capacity {
                let capacity = Swift::max(total, _capacity * 2)
                let base = UnsafeMutablePointer<Path.Char>.allocate(capacity: capacity + 1)
                unsafe base.moveInitialize(from: _base, count: _count)
                unsafe _base.deallocate()
                unsafe _base = base
                _capacity = capacity
            }
            if let separator {
                unsafe _base[_count] = separator
            }
            unsafe (_base + _count + gap).initialize(from: suffix.pointer, count: suffix.count)
            _count = total
            unsafe _base[_count] = String::String.terminator
        }

        @inlinable
        public mutating func truncate(to count: Cardinal) {
            let count = Int(bitPattern: count)
            precondition(count >= 0 && count <= _count, "Path.Unique.truncate: count out of range")
            _count = count
            unsafe _base[_count] = String::String.terminator
        }
    }

    extension Path.Unique {

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: Unique.init(adopting: $0, count: Cardinal(UInt($1)))")
        @inlinable
        public init<Count: BinaryInteger>(adopting pointer: UnsafeMutablePointer<Path.Char>, count: Count) {
            unsafe self.init(adopting: pointer, count: Cardinal(UInt(count)))
        }

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: truncate(to: Cardinal(UInt($0)))")
        @inlinable
        public mutating func truncate<Count: BinaryInteger>(to count: Count) {
            truncate(to: Cardinal(UInt(count)))
        }
    }

#endif
