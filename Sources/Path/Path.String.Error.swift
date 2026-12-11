#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))
    extension Path.String {

        @frozen public enum Error<Body: Swift::Error>: Swift::Error {

            case conversion(Conversion.Error)

            case body(Body)
        }
    }

    extension Path.String.Error: Sendable where Body: Sendable {}

    extension Path.String.Error: Equatable where Body: Equatable {}

    extension Path.String.Error {

        @inlinable
        public var body: Body? {
            if case .body(let e) = self { return e }
            return nil
        }

        @inlinable
        public var conversion: Path.String.Conversion.Error? {
            if case .conversion(let e) = self { return e }
            return nil
        }

        @inlinable
        public func map<NewBody: Swift::Error>(
            body transform: (Body) -> NewBody
        ) -> Path.String.Error<NewBody> {
            switch self {
            case .conversion(let e): return .conversion(e)
            case .body(let e): return .body(transform(e))
            }
        }

        @available(*, deprecated, renamed: "map(body:)")
        @inlinable
        public func mapBody<NewBody: Swift::Error>(
            _ transform: (Body) -> NewBody
        ) -> Path.String.Error<NewBody> {
            map(body: transform)
        }
    }
#endif
