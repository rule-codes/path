#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path {

        @frozen
        public struct Root: Hashable, Sendable {

            public let kind: Kind

            public let path: Path

            @inlinable
            public init(kind: Kind, path: Path) {
                self.kind = kind
                self.path = path
            }
        }
    }

#endif
