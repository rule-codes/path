#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import String

    @frozen
    @safe
    // SAFETY: `_storage` is a `ManagedBuffer`, a class, which is not `Sendable`. Its header and elements are
    // written once, in `init(count:initializingWith:)`, before the path is visible, and never again.
    public struct Path: @unchecked Sendable {

        @usableFromInline
        internal let _storage: ManagedBuffer<Int, Char>
    }

    extension Path {

        public typealias Char = String::String.Char

        public typealias Codec = String::String.Codec
    }

    extension Path: _PathProtocol {

        @inlinable
        @unsafe
        public init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Char>) -> Void) {
            let count = Int(bitPattern: count)
            precondition(count >= 0 && count < Int.max, "A path and its terminator fit in memory")
            let storage = ManagedBuffer<Int, Char>.create(minimumCapacity: count + 1) { _ in count }
            unsafe storage.withUnsafeMutablePointerToElements { base in
                unsafe body(base)
                unsafe base[count] = String::String.terminator
            }
            self._storage = storage
        }

        @inlinable
        public var count: Int { _storage.header }

        @inlinable
        public var view: Borrowed {
            @_lifetime(borrow self) borrowing get {
                let base = unsafe _storage.withUnsafeMutablePointerToElements { unsafe UnsafePointer($0) }
                let view = unsafe Borrowed(base, count: Cardinal(UInt(bitPattern: count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

    extension Path: Hashable {

        @inlinable
        public static func == (lhs: Path, rhs: Path) -> Bool {
            lhs._storage === rhs._storage || lhs.isEqual(to: rhs)
        }

        @inlinable
        public func hash(into hasher: inout Hasher) {
            combine(into: &hasher)
        }
    }

#endif

#if !hasFeature(Embedded) && PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path: Swift::Codable {

        public init(from decoder: any Swift::Decoder) throws {
            try self.init(validating: try decoder.singleValueContainer().decode(Swift::String.self))
        }

        public func encode(to encoder: any Swift::Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(string)
        }
    }

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path: ExpressibleByStringLiteral {

        @inlinable
        public init(stringLiteral value: Swift::String) {
            do throws(Path.Error) {
                try self.init(validating: value)
            } catch {
                preconditionFailure()
            }
        }
    }

    extension Path: ExpressibleByStringInterpolation {}

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))
    extension Path {

        public static func sanitized(from source: Swift::String) -> Swift::String {
            var sanitized = ""
            sanitized.reserveCapacity(source.count)
            for character in source {
                if character.isLetter || character.isNumber
                    || character == "_" || character == "-" || character == "."
                {
                    sanitized.append(character)
                } else {
                    sanitized.append("_")
                }
            }
            return sanitized
        }
    }

#endif
