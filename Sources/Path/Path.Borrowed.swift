#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    internal import String
    public import Ownership

    extension Path: Ownership.Borrow.`Protocol` {}

    extension Path {

        @safe
        public struct Borrowed: ~Copyable, ~Escapable {

            @unsafe
            public let pointer: UnsafePointer<Char>

            public let count: Int

            @inlinable
            @_lifetime(borrow pointer)
            public init(_ pointer: UnsafePointer<Path.Char>, count: Cardinal) {
                #if DEBUG
                    unsafe Self.debugValidateTermination(pointer)
                #endif
                unsafe (self.pointer = pointer)
                self.count = Int(bitPattern: count)
            }
        }
    }

    extension Path.Borrowed {

        @_disfavoredOverload
        @available(*, deprecated, message: "rewrite: Borrowed.init($0, count: Cardinal(UInt($1)))")
        @inlinable
        @_lifetime(borrow pointer)
        public init<Count: BinaryInteger>(_ pointer: UnsafePointer<Path.Char>, count: Count) {
            unsafe self.init(pointer, count: Cardinal(UInt(count)))
        }
    }

    #if DEBUG
        extension Path.Borrowed {

            @usableFromInline
            internal static let maxDebugScanLength = 16 * 1024 * 1024

            @unsafe
            @usableFromInline
            internal static func debugValidateTermination(_ pointer: UnsafePointer<Path.Char>) {
                var current = unsafe pointer
                var scanned = 0
                while scanned < maxDebugScanLength {
                    if unsafe current.pointee == 0 {
                        return
                    }
                    unsafe (current = current.successor())
                    scanned += 1
                }
                assertionFailure(
                    "Path.Borrowed: pointer does not appear to be null-terminated within \(maxDebugScanLength) code units"
                )
            }
        }
    #endif

    extension Path.Borrowed {

        @unsafe
        @inlinable
        public borrowing func withUnsafePointer<R: ~Copyable, E: Swift::Error>(
            _ body: (UnsafePointer<Path.Char>) throws(E) -> R
        ) throws(E) -> R {
            try unsafe body(pointer)
        }

        @inlinable
        public var span: Swift::Span<Path.Char> {
            @_lifetime(copy self) borrowing get {
                let span = unsafe Span(_unsafeStart: pointer, count: count)
                return unsafe _overrideLifetime(span, copying: self)
            }
        }
    }

#endif
