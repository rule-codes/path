#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import String

    extension Path {

        public enum String {}
    }

    extension Path {

        @inlinable
        public static var scope: String.Scope { String.Scope() }
    }

    @inlinable
    @unsafe
    internal func _allocateBuffer<S: StringProtocol>(
        _ string: S,
        index: Int
    ) throws(Path.String.Conversion.Error) -> (base: UnsafeMutablePointer<Path.Char>, count: Int) {
        #if os(Windows)
            let units = string.utf16
        #else
            let units = string.utf8
        #endif

        var count = 0
        for unit in units {
            if unit == 0 {
                throw .interiorNUL(index: index)
            }
            count += 1
        }

        let buffer = UnsafeMutablePointer<Path.Char>.allocate(capacity: count + 1)
        var i = 0
        for unit in units {
            unsafe buffer[i] = unit
            i += 1
        }
        unsafe buffer[i] = 0
        return unsafe (buffer, count)
    }

    @inlinable
    @unsafe
    internal func _allocateBuffer<S: StringProtocol, Body: Swift::Error>(
        _ string: S,
        index: Int,
        body: Body.Type
    ) throws(Path.String.Error<Body>) -> (base: UnsafeMutablePointer<Path.Char>, count: Int) {
        do throws(Path.String.Conversion.Error) {
            return try unsafe _allocateBuffer(string, index: index)
        } catch {
            throw .conversion(error)
        }
    }

    @inlinable
    @unsafe
    @_lifetime(borrow base)
    internal func _view(_ base: UnsafePointer<Path.Char>, count: Int) -> Path.Borrowed {
        unsafe Path.Borrowed(base, count: Cardinal(UInt(bitPattern: count)))
    }

    @inlinable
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

    @inlinable
    @unsafe
    internal func _allocateTerminatedArray<Body: Swift::Error>(
        _ strings: [some StringProtocol],
        offset: Int,
        body: Body.Type
    ) throws(Path.String.Error<Body>) -> UnsafeMutablePointer<UnsafePointer<Path.Char>?> {
        do throws(Path.String.Conversion.Error) {
            return try unsafe _allocateTerminatedArray(strings, offset: offset)
        } catch {
            throw .conversion(error)
        }
    }

    @inlinable
    @unsafe
    internal func _deallocateTerminatedArray(_ pointers: UnsafeMutablePointer<UnsafePointer<Path.Char>?>) {
        unsafe UnsafeMutableRawPointer(pointers).deallocate()
    }

#endif
