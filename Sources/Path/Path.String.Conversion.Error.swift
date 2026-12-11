#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))
    extension Path.String.Conversion {

        @frozen public enum Error: Swift::Error, Sendable, Equatable {

            case interiorNUL(index: Int)
        }
    }
#endif
