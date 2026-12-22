#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path.Resolution {

        // UNFROZEN: a list of platform failure kinds that grows as more are told apart.
        public enum Error: Swift::Error, Equatable, Hashable {

            case notFound

            case exists

            case isDirectory

            case notDirectory

            case notEmpty

            case loop

            case crossDevice

            case nameTooLong
        }
    }

    extension Path.Resolution.Error: CustomStringConvertible {

        public var description: Swift::String {
            switch self {
            case .notFound: return "not found"
            case .exists: return "already exists"
            case .isDirectory: return "is a directory"
            case .notDirectory: return "not a directory"
            case .notEmpty: return "directory not empty"
            case .loop: return "too many symbolic links"
            case .crossDevice: return "cross-device link"
            case .nameTooLong: return "name too long"
            }
        }
    }

#endif
