#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path {

        @frozen public struct Components: Hashable {

            public let path: Path

            @inlinable
            public init(_ path: Path) {
                self.path = path
            }
        }
    }

    extension Path.Components: Swift.BidirectionalCollection {

        @inlinable
        public var startIndex: Int { _index(from: 0, separator: false) }

        @inlinable
        public var endIndex: Int { path.count }

        @inlinable
        public subscript(position: Int) -> Path {
            precondition(position >= 0 && position < path.count, "The position is an index of the components")
            return Path(path.content.extracting(position..<_index(from: position, separator: true)))
        }

        @inlinable
        public func index(after index: Int) -> Int {
            precondition(index >= 0 && index < path.count, "The position is an index of the components")
            return _index(from: _index(from: index, separator: true), separator: false)
        }

        @inlinable
        public func index(before index: Int) -> Int {
            precondition(index > 0 && index <= path.count, "The position is past the start of the components")
            return _index(before: _index(before: index, separator: false), separator: true)
        }
    }

    extension Path.Components {

        @inlinable
        internal func _isSeparator(at index: Int) -> Bool? {
            let content = path.content
            guard index >= 0, index < content.count else { return nil }
            #if os(Windows)
                return content[index] == 0x2F || content[index] == 0x5C
            #else
                return content[index] == 0x2F
            #endif
        }

        @inlinable
        internal func _index(from start: Int, separator: Bool) -> Int {
            var index = start
            while _isSeparator(at: index) == !separator { index += 1 }
            return index
        }

        @inlinable
        internal func _index(before end: Int, separator: Bool) -> Int {
            var index = end
            while index > 0, _isSeparator(at: index - 1) == !separator { index -= 1 }
            return index
        }
    }

#endif
