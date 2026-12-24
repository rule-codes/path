#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Error

    extension Path.Canonical {

        @frozen public enum Error: Swift::Error, Equatable {

            case path(Path.Resolution.Error)

            case platform(Error::Error)
        }
    }

    extension Path.Canonical.Error: CustomStringConvertible {

        public var description: Swift::String {
            var result = "path canonicalization: "
            result.reserveCapacity(64)
            switch self {
            case .path(let e): result += e.description
            case .platform(let e): result += e.description
            }
            return result
        }
    }

#endif
