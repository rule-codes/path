#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import String
    public import Ownership

    extension Path: Ownership.Borrow.`Protocol` {}

    extension Path {

        public typealias Borrowed = String::String.Borrowed
    }

#endif
