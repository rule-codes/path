#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    extension Path {

        /// A path's components, in order, without separators.
        ///
        /// A separator is `/`, and on Windows also `\`. A drive (`C:`) is a component like any other.
        public struct Components: Sendable {

            public let path: Path

            @inlinable
            public init(_ path: Path) {
                self.path = path
            }
        }
    }

    extension Path.Components: Swift.BidirectionalCollection {

        @inlinable
        public var startIndex: Int { _firstNonSeparator(from: 0) }

        @inlinable
        public var endIndex: Int { path.count }

        @inlinable
        public subscript(position: Int) -> Path {
            let end = _firstSeparator(from: position) ?? endIndex
            return Path(path.content.extracting(position..<end))
        }

        @inlinable
        public func index(after index: Int) -> Int {
            let end = _firstSeparator(from: index) ?? endIndex
            return _firstNonSeparator(from: end)
        }

        @inlinable
        public func index(before index: Int) -> Int {
            let end = _lastNonSeparator(before: index)
            return _lastSeparator(before: end).map { $0 + 1 } ?? 0
        }
    }

    extension Path.Components {

        @inlinable
        internal static func _isSeparator(_ unit: Path.Char) -> Bool {
            #if os(Windows)
                return unit == 0x2F || unit == 0x5C
            #else
                return unit == 0x2F
            #endif
        }

        @inlinable
        internal func _firstSeparator(from start: Int) -> Int? {
            let content = path.content
            var index = start
            while index < content.count {
                if Self._isSeparator(content[index]) { return index }
                index += 1
            }
            return nil
        }

        @inlinable
        internal func _firstNonSeparator(from start: Int) -> Int {
            let content = path.content
            var index = start
            while index < content.count {
                if !Self._isSeparator(content[index]) { return index }
                index += 1
            }
            return content.count
        }

        @inlinable
        internal func _lastSeparator(before end: Int) -> Int? {
            let content = path.content
            var index = end - 1
            while index >= 0 {
                if Self._isSeparator(content[index]) { return index }
                index -= 1
            }
            return nil
        }

        /// The end of the last component that ends at or before `end`: the index after its last unit.
        @inlinable
        internal func _lastNonSeparator(before end: Int) -> Int {
            let content = path.content
            var index = end - 1
            while index >= 0 {
                if !Self._isSeparator(content[index]) { return index + 1 }
                index -= 1
            }
            return 0
        }
    }

#endif
