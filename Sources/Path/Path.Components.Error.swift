#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path.Components {

        // UNFROZEN: another way to refuse a replacement may join.
        public enum Error: Swift::Error, Equatable, Hashable {

            case rooted

            case outside
        }
    }

#endif
