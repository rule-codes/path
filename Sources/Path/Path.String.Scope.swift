#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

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
            let buffer = try unsafe _allocateBuffer(string, index: 0, body: E.self)
            defer { unsafe buffer.base.deallocate() }
            let view = unsafe _view(UnsafePointer(buffer.base), count: buffer.count)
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
            let buffer = try unsafe _allocateBuffer(string, index: 0, body: NestedBody.self)
            defer { unsafe buffer.base.deallocate() }
            let view = unsafe _view(UnsafePointer(buffer.base), count: buffer.count)
            return try body(view)
        }

        @inlinable
        public func callAsFunction<S: StringProtocol, R: ~Copyable>(
            _ string: S,
            _ body: (borrowing Path.Borrowed) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            let buffer = try unsafe _allocateBuffer(string, index: 0)
            defer { unsafe buffer.base.deallocate() }
            let view = unsafe _view(UnsafePointer(buffer.base), count: buffer.count)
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
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0, body: E.self)
            defer { unsafe buffer1.base.deallocate() }
            let view1 = unsafe _view(UnsafePointer(buffer1.base), count: buffer1.count)
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1, body: E.self)
            defer { unsafe buffer2.base.deallocate() }
            let view2 = unsafe _view(UnsafePointer(buffer2.base), count: buffer2.count)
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
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0)
            defer { unsafe buffer1.base.deallocate() }
            let view1 = unsafe _view(UnsafePointer(buffer1.base), count: buffer1.count)
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1)
            defer { unsafe buffer2.base.deallocate() }
            let view2 = unsafe _view(UnsafePointer(buffer2.base), count: buffer2.count)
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
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0, body: E.self)
            defer { unsafe buffer1.base.deallocate() }
            let view1 = unsafe _view(UnsafePointer(buffer1.base), count: buffer1.count)
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1, body: E.self)
            defer { unsafe buffer2.base.deallocate() }
            let view2 = unsafe _view(UnsafePointer(buffer2.base), count: buffer2.count)
            let buffer3 = try unsafe _allocateBuffer(string3, index: 2, body: E.self)
            defer { unsafe buffer3.base.deallocate() }
            let view3 = unsafe _view(UnsafePointer(buffer3.base), count: buffer3.count)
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
            let buffer1 = try unsafe _allocateBuffer(string1, index: 0)
            defer { unsafe buffer1.base.deallocate() }
            let view1 = unsafe _view(UnsafePointer(buffer1.base), count: buffer1.count)
            let buffer2 = try unsafe _allocateBuffer(string2, index: 1)
            defer { unsafe buffer2.base.deallocate() }
            let view2 = unsafe _view(UnsafePointer(buffer2.base), count: buffer2.count)
            let buffer3 = try unsafe _allocateBuffer(string3, index: 2)
            defer { unsafe buffer3.base.deallocate() }
            let view3 = unsafe _view(UnsafePointer(buffer3.base), count: buffer3.count)
            return body(view1, view2, view3)
        }
    }

    extension Path.String.Scope {

        @inlinable
        public var array: Array { Array() }
    }
#endif
