#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    extension Path {

        public enum String {}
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

    @usableFromInline
    @unsafe
    internal func _allocateTerminatedArray<S: StringProtocol>(
        _ strings: [S],
        offset: Int
    ) throws(Path.String.Conversion.Error) -> UnsafeMutablePointer<UnsafePointer<Path.Char>?> {
        var units = 0
        for (index, string) in strings.enumerated() {
            #if os(Windows)
                let view = string.utf16
            #else
                let view = string.utf8
            #endif
            for unit in view where unit == 0 {
                throw .interiorNUL(index: offset + index)
            }
            units += view.count + 1
        }
        let slots = strings.count + 1
        let pointerBytes = unsafe slots * MemoryLayout<UnsafePointer<Path.Char>?>.stride
        let raw = unsafe UnsafeMutableRawPointer.allocate(
            byteCount: pointerBytes + units * MemoryLayout<Path.Char>.stride,
            alignment: MemoryLayout<UnsafePointer<Path.Char>?>.alignment
        )
        let pointers = unsafe raw.bindMemory(to: UnsafePointer<Path.Char>?.self, capacity: slots)
        var next = unsafe (raw + pointerBytes).bindMemory(to: Path.Char.self, capacity: units)
        for (index, string) in strings.enumerated() {
            #if os(Windows)
                let view = string.utf16
            #else
                let view = string.utf8
            #endif
            unsafe pointers[index] = UnsafePointer(next)
            for unit in view {
                unsafe next.initialize(to: unit)
                unsafe next += 1
            }
            unsafe next.initialize(to: 0)
            unsafe next += 1
        }
        unsafe pointers[strings.count] = nil
        return unsafe pointers
    }

    @usableFromInline
    @unsafe
    internal func _deallocateTerminatedArray(_ pointers: UnsafeMutablePointer<UnsafePointer<Path.Char>?>) {
        unsafe UnsafeMutableRawPointer(pointers).deallocate()
    }

#endif
