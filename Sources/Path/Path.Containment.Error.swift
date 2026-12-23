#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path.Containment {

        // UNFROZEN: another way to leave a base may join.
        public enum Error: Swift::Error, Equatable, Hashable {

            case rooted

            case escapes
        }
    }

#endif
