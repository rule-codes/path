#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Ordinal

    extension Path {

        public enum Scan {}
    }

    extension Path.Scan {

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

#endif
