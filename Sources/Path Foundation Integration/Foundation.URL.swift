#if canImport(Foundation)

    public import Foundation
    public import Path

    extension Foundation.URL {

        public init(_ path: Path) {
            self.init(filePath: path.string)
        }
    }

#endif
