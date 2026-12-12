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
            let pointers: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers = _allocateTerminatedArray(strings, offset: 0)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers) }
            do throws(E) {
                return try unsafe body(UnsafePointer(pointers))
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
            let pointers: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers = _allocateTerminatedArray(strings, offset: 0)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers) }
            return try unsafe body(UnsafePointer(pointers))
        }

        @inlinable
        @unsafe
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call such as execve takes a terminated array of terminated paths; the pointer is the point.
        public func callAsFunction<S: StringProtocol, R: ~Copyable>(
            _ strings: [S],
            _ body: (UnsafePointer<UnsafePointer<Path.Char>?>) -> R
        ) throws(Path.String.Conversion.Error) -> R {
            let pointers = try unsafe _allocateTerminatedArray(strings, offset: 0)
            defer { unsafe _deallocateTerminatedArray(pointers) }
            return unsafe body(UnsafePointer(pointers))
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
            let pointers1: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers1 = _allocateTerminatedArray(strings1, offset: 0)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers1) }
            let pointers2: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers2 = _allocateTerminatedArray(strings2, offset: strings1.count)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers2) }
            do throws(E) {
                return try unsafe body(UnsafePointer(pointers1), UnsafePointer(pointers2))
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
            let pointers1: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers1 = _allocateTerminatedArray(strings1, offset: 0)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers1) }
            let pointers2: UnsafeMutablePointer<UnsafePointer<Path.Char>?>
            do throws(Path.String.Conversion.Error) {
                try unsafe pointers2 = _allocateTerminatedArray(strings2, offset: strings1.count)
            } catch {
                throw .conversion(error)
            }
            defer { unsafe _deallocateTerminatedArray(pointers2) }
            return try unsafe body(UnsafePointer(pointers1), UnsafePointer(pointers2))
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
            let pointers1 = try unsafe _allocateTerminatedArray(strings1, offset: 0)
            defer { unsafe _deallocateTerminatedArray(pointers1) }
            let pointers2 = try unsafe _allocateTerminatedArray(strings2, offset: strings1.count)
            defer { unsafe _deallocateTerminatedArray(pointers2) }
            return unsafe body(UnsafePointer(pointers1), UnsafePointer(pointers2))
        }
    }
#endif
