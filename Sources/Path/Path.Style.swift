#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path {

        @frozen
        public struct Style: Hashable, Sendable {

            @usableFromInline
            internal let isWindows: Bool

            @inlinable
            internal init(isWindows: Bool) {
                self.isWindows = isWindows
            }
        }
    }

    extension Path.Style {

        @inlinable
        public static var posix: Self { Self(isWindows: false) }

        @inlinable
        public static var windows: Self { Self(isWindows: true) }

        @inlinable
        public static var native: Self {
            #if os(Windows)
                .windows
            #else
                .posix
            #endif
        }
    }

#endif
