#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public init?(checking string: Swift::String) {
            do throws(Path.Error) {
                try self.init(validating: string)
            } catch {
                return nil
            }
        }
    }

#endif
