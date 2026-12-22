#if canImport(Foundation)

    public import Foundation
    public import Path

    extension Path {

        public init(_ url: Foundation.URL) throws(Path.Error) {
            #if os(Windows)
                let native = unsafe url.withUnsafeFileSystemRepresentation { unsafe $0.map { unsafe Swift.String(cString: $0) } }
                try self.init(validating: Self.folder(native ?? url.path(percentEncoded: false)))
            #else
                try self.init(validating: url.path)
            #endif
        }

        #if os(Windows)
            static func folder(_ string: Swift.String) -> Swift.String {
                var string = string
                while string.count > 1, let last = string.last, last == "/" || last == "\\",
                    string.dropLast().last != ":"
                {
                    string.removeLast()
                }
                return string
            }
        #endif
    }

#endif
