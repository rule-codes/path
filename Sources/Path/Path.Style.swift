#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path {

        @frozen
        @usableFromInline
        internal enum Style: Hashable, Sendable {
            case posix
            case windows
        }
    }

    extension Path.Style {

        @inlinable
        internal static var native: Self {
            #if os(Windows)
                .windows
            #else
                .posix
            #endif
        }
    }

#endif
