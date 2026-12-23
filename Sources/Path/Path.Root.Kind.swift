#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))
    extension Path.Root {

        // UNFROZEN: another form of root may join.
        public enum Kind: Hashable, Sendable {
            case directory
            case drive
            case driveRelative
            case share
            case verbatim
        }
    }
#endif
