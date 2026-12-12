#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Error

    @available(*, deprecated, message: "rewrite: Error::Error")
    public typealias PathPlatformError = Error::Error

    extension Path.Canonical {

        @frozen public enum Error: Swift::Error, Sendable {

            case path(Path.Resolution.Error)

            case platform(Error::Error)
        }
    }

    extension Path.Canonical.Error: Equatable {

        public static func == (lhs: Self, rhs: Self) -> Bool {
            switch (lhs, rhs) {
            case (.path(let l), .path(let r)): return l == r
            case (.platform(let l), .platform(let r)): return l == r
            default: return false
            }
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
