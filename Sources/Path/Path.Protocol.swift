#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public protocol _PathProtocol: ~Copyable {

        @unsafe
        init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void)

        var count: Int { get }

        var view: Path.Borrowed { @_lifetime(borrow self) borrowing get }
    }

    extension Path {

        public typealias `Protocol` = _PathProtocol
    }

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import Ordinal
    public import String

    extension UnsafeMutablePointer where Pointee == Path.Char {

        @inlinable
        @unsafe
        internal func _fill(from source: UnsafePointer<Path.Char>, count: Int) {
            unsafe initialize(from: source, count: count)
        }
    }

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        @unsafe
        internal init(_count count: Int, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void) {
            unsafe self.init(count: Cardinal(UInt(bitPattern: count)), initializingWith: body)
        }

        @inlinable
        public init(copying view: borrowing Path.Borrowed) {
            let pointer = unsafe view.pointer
            let count = view.count
            unsafe self.init(_count: count) { unsafe $0._fill(from: pointer, count: count) }
        }

        @inlinable
        public init(_ span: Swift::Span<Path.Char>) {
            unsafe self.init(_count: span.count) { base in
                span.withUnsafeBufferPointer { units in
                    if let source = units.baseAddress { unsafe base._fill(from: source, count: units.count) }
                }
            }
        }

        @inlinable
        public static func joining(
            _ prefix: borrowing Path.Borrowed,
            separator: Path.Char?,
            _ suffix: borrowing Path.Borrowed
        ) -> Self {
            let gap = separator == nil ? 0 : 1
            let prefixPointer = unsafe prefix.pointer
            let prefixCount = prefix.count
            let suffixPointer = unsafe suffix.pointer
            let suffixCount = suffix.count
            return unsafe Self(_count: prefixCount + gap + suffixCount) { base in
                unsafe base._fill(from: prefixPointer, count: prefixCount)
                if let separator {
                    unsafe base[prefixCount] = separator
                }
                unsafe (base + prefixCount + gap)._fill(from: suffixPointer, count: suffixCount)
            }
        }

        @inlinable
        public borrowing func prefix(_ count: Cardinal) -> Self {
            Self(content.extracting(first: Int(clamping: count)))
        }

        @inlinable
        public borrowing func suffix(from start: Ordinal) -> Self? {
            let content = content
            guard let start = Int(exactly: start), start <= content.count else { return nil }
            return Self(content.extracting(droppingFirst: start))
        }
    }

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public var content: Swift::Span<Path.Char> {
            @_lifetime(borrow self) borrowing get {
                let span = unsafe Swift::Span<Path.Char>(_unsafeStart: view.pointer, count: view.count)
                return unsafe _overrideLifetime(span, borrowing: self)
            }
        }

        @inlinable
        public borrowing func isEqual<Other: _PathProtocol & ~Copyable>(to other: borrowing Other) -> Bool {
            let count = view.count
            guard count == other.view.count else { return false }
            let lhs = unsafe view.pointer
            let rhs = unsafe other.view.pointer
            return !(0..<count).contains { unsafe lhs[$0] != rhs[$0] }
        }

        @inlinable
        public borrowing func combine(into hasher: inout Hasher) {
            let units = unsafe UnsafeBufferPointer(start: view.pointer, count: view.count)
            hasher.combine(units.count)
            unsafe hasher.combine(bytes: UnsafeRawBufferPointer(units))
        }
    }

#endif
