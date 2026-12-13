#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public protocol _PathProtocol: ~Copyable {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void)

        var count: Int { get }

        var view: Path.Borrowed { @_lifetime(borrow self) borrowing get }
    }

    extension Path {

        public typealias `Protocol` = _PathProtocol
    }

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import Ordinal
    public import String

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public init(copying view: borrowing Path.Borrowed) {
            let pointer = unsafe view.pointer
            let count = view.count
            unsafe self.init(count: Cardinal(UInt(count))) { unsafe $0.initialize(from: pointer, count: count) }
        }

        @inlinable
        public init(_ span: Swift::Span<Path.Char>) {
            unsafe self.init(count: Cardinal(UInt(span.count))) { base in
                for index in span.indices {
                    unsafe base[index] = span[index]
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
            return unsafe Self(count: Cardinal(UInt(prefixCount + gap + suffixCount))) { base in
                unsafe base.initialize(from: prefixPointer, count: prefixCount)
                if let separator {
                    unsafe base[prefixCount] = separator
                }
                unsafe (base + prefixCount + gap).initialize(from: suffixPointer, count: suffixCount)
            }
        }

        @inlinable
        public borrowing func prefix(_ count: Cardinal) -> Self {
            let units = count
            let count = Int(bitPattern: count)
            precondition(count >= 0 && count <= view.count, "Path.prefix: count out of range")
            let pointer = unsafe view.pointer
            return unsafe Self(count: units) { unsafe $0.initialize(from: pointer, count: count) }
        }

        @inlinable
        public borrowing func suffix(from start: Ordinal) -> Self {
            let start = Int(bitPattern: start)
            precondition(start >= 0 && start <= view.count, "Path.suffix: start out of range")
            let pointer = unsafe view.pointer + start
            let count = view.count - start
            return unsafe Self(count: Cardinal(UInt(count))) { unsafe $0.initialize(from: pointer, count: count) }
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
        public borrowing func unit(at index: Ordinal) -> Path.Char {
            let index = Int(bitPattern: index)
            precondition(index >= 0 && index < view.count, "Path.unit(at:): index out of range")
            return unsafe view.pointer[index]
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
            let count = view.count
            hasher.combine(count)
            unsafe hasher.combine(
                bytes: UnsafeRawBufferPointer(
                    start: view.pointer,
                    count: count * MemoryLayout<Path.Char>.stride
                )
            )
        }
    }

#endif
