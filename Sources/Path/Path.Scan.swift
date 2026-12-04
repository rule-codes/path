#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Ordinal

    extension Path {

        public enum Scan {}
    }

    extension Path.Scan {

        /// The position of the last separator in `bytes`: the last code unit that is `primary`, or `alt`
        /// when one is given. `nil` when `bytes` holds neither.
        @inlinable
        public static func last(
            in bytes: Swift::Span<Path.Char>,
            primary: Path.Char,
            alt: Path.Char? = nil
        ) -> Ordinal? {
            var i = bytes.count
            while i > 0 {
                i -= 1
                let b = bytes[i]
                if b == primary {
                    return Ordinal(UInt(i))
                }
                if let alt, b == alt {
                    return Ordinal(UInt(i))
                }
            }
            return nil
        }
    }

    extension Path.Scan {

        @available(
            *,
            deprecated,
            message: "last(in:primary:alt:) returns the position as an Ordinal; where an Int is needed, convert it with Int(bitPattern:)"
        )
        @inlinable
        public static func lastSeparatorIndex(
            in bytes: Swift::Span<Path.Char>,
            primary: Path.Char,
            alt: Path.Char? = nil
        ) -> Int? {
            last(in: bytes, primary: primary, alt: alt).map { Int(bitPattern: $0) }
        }
    }

#endif
