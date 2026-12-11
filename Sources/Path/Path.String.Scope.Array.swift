#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))
    extension Path.String.Scope {

        @frozen public struct Array {

            @inlinable
            public init() {}
        }
    }

    extension Path.String.Scope.Array {

        @_disfavoredOverload
        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<S: StringProtocol, E: Swift::Error, R: ~Copyable>(
            _ strings: [S],
            _ body: (UnsafePointer<UnsafePointer<Path.Char>?>) throws(E) -> R
        ) throws(Path.String.Error<E>) -> R {
            var buffers: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers.reserveCapacity(strings.count)
            defer { for i in unsafe (0..<buffers.count) { unsafe buffers[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(string, index: index, count: &unusedCount)
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers.append(buffer)
            }

            let pointerArray = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings.count + 1
            )
            defer { unsafe pointerArray.deallocate() }

            for i in unsafe (0..<buffers.count) {
                unsafe pointerArray[i] = UnsafePointer(buffers[i])
            }
            unsafe pointerArray[strings.count] = nil

            do throws(E) {
                return try unsafe body(UnsafePointer(pointerArray))
            } catch {
                throw .body(error)
            }
        }

        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<S: StringProtocol, E: Swift::Error, R: ~Copyable>(
            _ strings: [S],
            _ body: (UnsafePointer<UnsafePointer<Path.Char>?>) throws(Path.String.Error<E>) -> R
        ) throws(Path.String.Error<E>) -> R {
            var buffers: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers.reserveCapacity(strings.count)
            defer { for i in unsafe (0..<buffers.count) { unsafe buffers[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(string, index: index, count: &unusedCount)
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers.append(buffer)
            }

            let pointerArray = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings.count + 1
            )
            defer { unsafe pointerArray.deallocate() }

            for i in unsafe (0..<buffers.count) {
                unsafe pointerArray[i] = UnsafePointer(buffers[i])
            }
            unsafe pointerArray[strings.count] = nil

            return try unsafe body(UnsafePointer(pointerArray))
        }

        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<S: StringProtocol, R: ~Copyable>(
            _ strings: [S],
            _ body: (UnsafePointer<UnsafePointer<Path.Char>?>) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            var buffers: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers.reserveCapacity(strings.count)
            defer { for i in unsafe (0..<buffers.count) { unsafe buffers[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings.enumerated() {
                let buffer = try unsafe _allocateBuffer(string, index: index, count: &unusedCount)
                unsafe buffers.append(buffer)
            }

            let pointerArray = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings.count + 1
            )
            defer { unsafe pointerArray.deallocate() }

            for i in unsafe (0..<buffers.count) {
                unsafe pointerArray[i] = UnsafePointer(buffers[i])
            }
            unsafe pointerArray[strings.count] = nil

            return unsafe body(UnsafePointer(pointerArray))
        }
    }

    extension Path.String.Scope.Array {

        @_disfavoredOverload
        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<
            S1: StringProtocol,
            S2: StringProtocol,
            E: Swift::Error,
            R: ~Copyable
        >(
            _ strings1: [S1],
            _ strings2: [S2],
            _ body: (
                UnsafePointer<UnsafePointer<Path.Char>?>, UnsafePointer<UnsafePointer<Path.Char>?>
            ) throws(E) -> R
        ) throws(Path.String.Error<E>) -> R {
            var buffers1: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers1.reserveCapacity(strings1.count)
            defer { for i in unsafe (0..<buffers1.count) { unsafe buffers1[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings1.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(string, index: index, count: &unusedCount)
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers1.append(buffer)
            }

            var buffers2: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers2.reserveCapacity(strings2.count)
            defer { for i in unsafe (0..<buffers2.count) { unsafe buffers2[i].deallocate() } }

            for (index, string) in strings2.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(
                        string,
                        index: strings1.count + index,
                        count: &unusedCount
                    )
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers2.append(buffer)
            }

            let pointerArray1 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings1.count + 1
            )
            defer { unsafe pointerArray1.deallocate() }

            let pointerArray2 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings2.count + 1
            )
            defer { unsafe pointerArray2.deallocate() }

            for i in unsafe (0..<buffers1.count) {
                unsafe pointerArray1[i] = UnsafePointer(buffers1[i])
            }
            unsafe pointerArray1[strings1.count] = nil

            for i in unsafe (0..<buffers2.count) {
                unsafe pointerArray2[i] = UnsafePointer(buffers2[i])
            }
            unsafe pointerArray2[strings2.count] = nil

            do throws(E) {
                return try unsafe body(UnsafePointer(pointerArray1), UnsafePointer(pointerArray2))
            } catch {
                throw .body(error)
            }
        }

        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<
            S1: StringProtocol,
            S2: StringProtocol,
            E: Swift::Error,
            R: ~Copyable
        >(
            _ strings1: [S1],
            _ strings2: [S2],
            _ body: (
                UnsafePointer<UnsafePointer<Path.Char>?>,
                UnsafePointer<UnsafePointer<Path.Char>?>
            ) throws(Path.String.Error<E>) -> R
        ) throws(Path.String.Error<E>) -> R {
            var buffers1: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers1.reserveCapacity(strings1.count)
            defer { for i in unsafe (0..<buffers1.count) { unsafe buffers1[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings1.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(string, index: index, count: &unusedCount)
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers1.append(buffer)
            }

            var buffers2: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers2.reserveCapacity(strings2.count)
            defer { for i in unsafe (0..<buffers2.count) { unsafe buffers2[i].deallocate() } }

            for (index, string) in strings2.enumerated() {
                let buffer: UnsafeMutablePointer<Path.Char>
                do throws(Path.String.Conversion.Error) {
                    try unsafe buffer = _allocateBuffer(
                        string,
                        index: strings1.count + index,
                        count: &unusedCount
                    )
                } catch {
                    throw .conversion(error)
                }
                unsafe buffers2.append(buffer)
            }

            let pointerArray1 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings1.count + 1
            )
            defer { unsafe pointerArray1.deallocate() }

            let pointerArray2 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings2.count + 1
            )
            defer { unsafe pointerArray2.deallocate() }

            for i in unsafe (0..<buffers1.count) {
                unsafe pointerArray1[i] = UnsafePointer(buffers1[i])
            }
            unsafe pointerArray1[strings1.count] = nil

            for i in unsafe (0..<buffers2.count) {
                unsafe pointerArray2[i] = UnsafePointer(buffers2[i])
            }
            unsafe pointerArray2[strings2.count] = nil

            return try unsafe body(UnsafePointer(pointerArray1), UnsafePointer(pointerArray2))
        }

        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<S1: StringProtocol, S2: StringProtocol, R: ~Copyable>(
            _ strings1: [S1],
            _ strings2: [S2],
            _ body: (
                UnsafePointer<UnsafePointer<Path.Char>?>, UnsafePointer<UnsafePointer<Path.Char>?>
            ) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            var buffers1: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers1.reserveCapacity(strings1.count)
            defer { for i in unsafe (0..<buffers1.count) { unsafe buffers1[i].deallocate() } }

            var unusedCount = 0
            for (index, string) in strings1.enumerated() {
                let buffer = try unsafe _allocateBuffer(string, index: index, count: &unusedCount)
                unsafe buffers1.append(buffer)
            }

            var buffers2: [UnsafeMutablePointer<Path.Char>] = unsafe []
            unsafe buffers2.reserveCapacity(strings2.count)
            defer { for i in unsafe (0..<buffers2.count) { unsafe buffers2[i].deallocate() } }

            for (index, string) in strings2.enumerated() {
                let buffer = try unsafe _allocateBuffer(
                    string,
                    index: strings1.count + index,
                    count: &unusedCount
                )
                unsafe buffers2.append(buffer)
            }

            let pointerArray1 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings1.count + 1
            )
            defer { unsafe pointerArray1.deallocate() }

            let pointerArray2 = UnsafeMutablePointer<UnsafePointer<Path.Char>?>.allocate(
                capacity: strings2.count + 1
            )
            defer { unsafe pointerArray2.deallocate() }

            for i in unsafe (0..<buffers1.count) {
                unsafe pointerArray1[i] = UnsafePointer(buffers1[i])
            }
            unsafe pointerArray1[strings1.count] = nil

            for i in unsafe (0..<buffers2.count) {
                unsafe pointerArray2[i] = UnsafePointer(buffers2[i])
            }
            unsafe pointerArray2[strings2.count] = nil

            return unsafe body(UnsafePointer(pointerArray1), UnsafePointer(pointerArray2))
        }
    }
#endif
