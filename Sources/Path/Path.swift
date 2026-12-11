#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import String

    @frozen
    @safe
    // swift-linter:disable:next unchecked sendable without reason
    // REASON: `_storage` is a `ManagedBuffer`, a class, which is not `Sendable`. Its header and elements are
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
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Char>) -> Void) {
            let count = Int(bitPattern: count)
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
                let view = unsafe Borrowed(base, count: Cardinal(UInt(_storage.header)))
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

#if !hasFeature(Embedded) && PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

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

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    extension Path: ExpressibleByStringLiteral {

        @inlinable
        public init(stringLiteral value: Swift::String) {
            do throws(Path.Error) {
                try self.init(validating: value)
            } catch {
                preconditionFailure("Invalid path literal: \(value) (\(error))")
            }
            #if os(Windows)
                if !Self.verbatim(self) {
                    let source = self
                    self = unsafe Path(count: Cardinal(UInt(source.count))) { base in
                        let units = source.content
                        for index in units.indices {
                            unsafe base[index] = units[index] == 0x2F ? 0x5C : units[index]
                        }
                    }
                }
            #endif
        }

        #if os(Windows)
            @usableFromInline
            static func verbatim(_ path: Path) -> Bool {
                let content = path.content
                return content.count >= 4
                    && content[0] == 0x5C && content[1] == 0x5C && content[2] == 0x3F && content[3] == 0x5C
            }
        #endif
    }

    extension Path: ExpressibleByStringInterpolation {}

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))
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
