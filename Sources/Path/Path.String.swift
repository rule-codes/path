#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    extension Path {

        @frozen public enum String {}
    }

    extension Path {

        @inlinable
        public static var scope: String.Scope { String.Scope() }
    }

    @usableFromInline
    @unsafe
    internal func _allocateBuffer<S: StringProtocol>(
        _ string: S,
        index: Int,
        count: inout Int
    ) throws(Path.String.Conversion.Error) -> UnsafeMutablePointer<Path.Char> {
        let s = Swift::String(string)
        #if os(Windows)
            let units = s.utf16
        #else
            let units = s.utf8
        #endif

        var measured = 0
        for unit in units {
            if unit == 0 {
                throw .interiorNUL(index: index)
            }
            measured += 1
        }

        count = measured
        let bufferCapacity = measured + 1
        let buffer = UnsafeMutablePointer<Path.Char>.allocate(capacity: bufferCapacity)
        var i = 0
        for unit in units {
            unsafe buffer[i] = unit
            i += 1
        }
        unsafe buffer[i] = 0
        return unsafe buffer
    }

#endif
