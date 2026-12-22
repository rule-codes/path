#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path.Extension {

        // UNFROZEN: a list of validation failures that grows as validation does.
        public enum Error: Swift::Error, Equatable {

            case empty

            case containsDot

            case containsPathSeparator

            case containsControlCharacters
        }
    }

    extension Path.Extension.Error: CustomStringConvertible {
        public var description: Swift::String {
            switch self {
            case .empty:
                return "Extension is empty"

            case .containsDot:
                return "Extension contains dot"

            case .containsPathSeparator:
                return "Extension contains path separator"

            case .containsControlCharacters:
                return "Extension contains control characters"
            }
        }
    }

#endif
