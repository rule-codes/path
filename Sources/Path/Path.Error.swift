#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import String

    extension Path {

        // UNFROZEN: a list of validation failures that grows as validation does.
        public enum Error: Swift::Error, Equatable, Hashable {

            case empty

            case containsControlCharacters

            case containsInteriorNUL
        }
    }

    extension Path.Error: CustomStringConvertible {

        public var description: Swift::String {
            switch self {
            case .empty: return "Path is empty"
            case .containsControlCharacters: return "Path contains control characters"
            case .containsInteriorNUL: return "Path contains interior NUL"
            }
        }
    }

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public init(validating string: Swift::String) throws(Path.Error) {
            guard !string.isEmpty else { throw .empty }
            #if os(Windows)
                let units = string.utf16
            #else
                let units = string.utf8
            #endif
            for unit in units {
                if unit == 0 { throw .containsInteriorNUL }
                if unit < 0x20 || unit == 0x7F { throw .containsControlCharacters }
            }
            #if os(Windows)
                let verbatim = units.starts(with: [0x5C, 0x5C, 0x3F, 0x5C] as [UInt16])
                unsafe self.init(count: Cardinal(UInt(units.count))) { base in
                    var index = 0
                    for unit in units {
                        unsafe base[index] = !verbatim && unit == 0x2F ? 0x5C : unit
                        index += 1
                    }
                }
            #else
                unsafe self.init(count: Cardinal(UInt(units.count))) { base in
                    var index = 0
                    for unit in units {
                        unsafe base[index] = unit
                        index += 1
                    }
                }
            #endif
        }

        @inlinable
        public var string: Swift::String {
            let buffer = unsafe UnsafeBufferPointer(start: view.pointer, count: view.count)
            return unsafe Swift::String(decoding: buffer, as: Path.Codec.self)
        }

        @inlinable
        public var portable: Swift::String {
            #if os(Windows)
                Swift::String(string.map { $0 == "\\" ? "/" : $0 })
            #else
                string
            #endif
        }
    }

    extension Swift::String {

        @inlinable
        public init<P: _PathProtocol & ~Copyable>(_ path: borrowing P) {
            self = path.string
        }
    }

    extension Path: CustomStringConvertible, CustomDebugStringConvertible {

        public var description: Swift::String { string }

        public var debugDescription: Swift::String { "Path(\"\(string)\")" }
    }

#endif
