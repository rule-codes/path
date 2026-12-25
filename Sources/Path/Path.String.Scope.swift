#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import String

    extension Path.String {

        @frozen public struct Scope: Hashable {

            @inlinable
            public init() {}
        }
    }

    extension Path.String.Scope {

        @_disfavoredOverload
        @inlinable
        public func callAsFunction<S: StringProtocol, E: Swift::Error, R: ~Copyable>(
            _ string: S,
            _ body: (borrowing Path.Borrowed) throws(E) -> R
        ) throws(Path.String.Error<E>) -> R {
            var count = 0
            let buffer: UnsafeMutablePointer<Path.Char>
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer = _allocateBuffer(string, index: 0, count: &count)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer.deallocate() }
            let view = unsafe Path.Borrowed(UnsafePointer(buffer), count: Cardinal(UInt(count)))
            do throws(E) {
                return try body(view)
            } catch {
                throw .body(error)
            }
        }

        @inlinable
        public func callAsFunction<S: StringProtocol, NestedBody: Swift::Error, R: ~Copyable>(
            _ string: S,
            _ body: (borrowing Path.Borrowed) throws(Path.String.Error<NestedBody>) -> R
        ) throws(Path.String.Error<NestedBody>) -> R {
            var count = 0
            let buffer: UnsafeMutablePointer<Path.Char>
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer = _allocateBuffer(string, index: 0, count: &count)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer.deallocate() }
            let view = unsafe Path.Borrowed(UnsafePointer(buffer), count: Cardinal(UInt(count)))
            return try body(view)
        }

        @inlinable
        public func callAsFunction<S: StringProtocol, R: ~Copyable>(
            _ string: S,
            _ body: (borrowing Path.Borrowed) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            var count = 0
            let buffer = try unsafe _allocateBuffer(string, index: 0, count: &count)
            defer { unsafe buffer.deallocate() }
            let view = unsafe Path.Borrowed(UnsafePointer(buffer), count: Cardinal(UInt(count)))
            return body(view)
        }
    }

    extension Path.String.Scope {

        @_disfavoredOverload
        @inlinable
        public func callAsFunction<
            S1: StringProtocol,
            S2: StringProtocol,
            E: Swift::Error,
            R: ~Copyable
        >(
            _ string1: S1,
            _ string2: S2,
            _ body: (borrowing Path.Borrowed, borrowing Path.Borrowed) throws(E) -> R
        ) throws(Path.String.Error<E>) -> R {
            var count1 = 0
            var count2 = 0
            let buffer1: UnsafeMutablePointer<Path.Char>
            let buffer2: UnsafeMutablePointer<Path.Char>
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer1 = _allocateBuffer(string1, index: 0, count: &count1)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer1.deallocate() }
            let view1 = unsafe Path.Borrowed(UnsafePointer(buffer1), count: Cardinal(UInt(count1)))
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer2 = _allocateBuffer(string2, index: 1, count: &count2)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer2.deallocate() }
            let view2 = unsafe Path.Borrowed(UnsafePointer(buffer2), count: Cardinal(UInt(count2)))
            do throws(E) {
                return try body(view1, view2)
            } catch {
                throw .body(error)
            }
        }

        @inlinable
        public func callAsFunction<S1: StringProtocol, S2: StringProtocol, R: ~Copyable>(
            _ string1: S1,
            _ string2: S2,
            _ body: (borrowing Path.Borrowed, borrowing Path.Borrowed) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            var count1 = 0
            var count2 = 0
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0, count: &count1)
            defer { unsafe buffer1.deallocate() }
            let view1 = unsafe Path.Borrowed(UnsafePointer(buffer1), count: Cardinal(UInt(count1)))
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1, count: &count2)
            defer { unsafe buffer2.deallocate() }
            let view2 = unsafe Path.Borrowed(UnsafePointer(buffer2), count: Cardinal(UInt(count2)))
            return body(view1, view2)
        }
    }

    extension Path.String.Scope {

        @_disfavoredOverload
        @inlinable
        public func callAsFunction<
            S1: StringProtocol,
            S2: StringProtocol,
            S3: StringProtocol,
            E: Swift::Error,
            R: ~Copyable
        >(
            _ string1: S1,
            _ string2: S2,
            _ string3: S3,
            _ body: (borrowing Path.Borrowed, borrowing Path.Borrowed, borrowing Path.Borrowed)
                throws(E) -> R
        ) throws(Path.String.Error<E>) -> R {
            var count1 = 0
            var count2 = 0
            var count3 = 0
            let buffer1: UnsafeMutablePointer<Path.Char>
            let buffer2: UnsafeMutablePointer<Path.Char>
            let buffer3: UnsafeMutablePointer<Path.Char>
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer1 = _allocateBuffer(string1, index: 0, count: &count1)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer1.deallocate() }
            let view1 = unsafe Path.Borrowed(UnsafePointer(buffer1), count: Cardinal(UInt(count1)))
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer2 = _allocateBuffer(string2, index: 1, count: &count2)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer2.deallocate() }
            let view2 = unsafe Path.Borrowed(UnsafePointer(buffer2), count: Cardinal(UInt(count2)))
            do throws(Path.String.Conversion.Error) {
                try unsafe buffer3 = _allocateBuffer(string3, index: 2, count: &count3)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe buffer3.deallocate() }
            let view3 = unsafe Path.Borrowed(UnsafePointer(buffer3), count: Cardinal(UInt(count3)))
            do throws(E) {
                return try body(view1, view2, view3)
            } catch {
                throw .body(error)
            }
        }

        @inlinable
        public func callAsFunction<
            S1: StringProtocol,
            S2: StringProtocol,
            S3: StringProtocol,
            R: ~Copyable
        >(
            _ string1: S1,
            _ string2: S2,
            _ string3: S3,
            _ body: (borrowing Path.Borrowed, borrowing Path.Borrowed, borrowing Path.Borrowed) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            var count1 = 0
            var count2 = 0
            var count3 = 0
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0, count: &count1)
            defer { unsafe buffer1.deallocate() }
            let view1 = unsafe Path.Borrowed(UnsafePointer(buffer1), count: Cardinal(UInt(count1)))
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1, count: &count2)
            defer { unsafe buffer2.deallocate() }
            let view2 = unsafe Path.Borrowed(UnsafePointer(buffer2), count: Cardinal(UInt(count2)))
            let buffer3 = try unsafe _allocateBuffer(string3, index: 2, count: &count3)
            defer { unsafe buffer3.deallocate() }
            let view3 = unsafe Path.Borrowed(UnsafePointer(buffer3), count: Cardinal(UInt(count3)))
            return body(view1, view2, view3)
        }
    }

    extension Path.String.Scope {

        @inlinable
        public var array: Array { Array() }
    }
#endif
