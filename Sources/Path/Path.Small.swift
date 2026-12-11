#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows))

    public import Cardinal
    public import String

    extension Path {

        @frozen
        @safe
        public struct Small<let capacity: Int>: Sendable {

            @usableFromInline
            internal var _inline: InlineArray<capacity, Char>

            @usableFromInline
            internal var _count: Int

            @usableFromInline
            internal var _spill: Path?
        }
    }

    extension Path.Small: _PathProtocol {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: a C call takes the terminated buffer this writes, or hands back the one it allocated; the pointer is the point, and span gives the safe form.
        public init(count: Cardinal, initializingWith body: (UnsafeMutablePointer<Path.Char>) -> Void) {
            let units = count
            let count = Int(bitPattern: count)
            var inline = InlineArray<capacity, Path.Char>(repeating: String::String.terminator)
            if count < capacity {
                var units = inline.mutableSpan
                units.withUnsafeMutableBufferPointer { buffer in
                    guard let base = buffer.baseAddress else { return }
                    unsafe body(base)
                }
                self._spill = nil
            } else {
                self._spill = unsafe Path(count: units, initializingWith: body)
            }
            self._inline = inline
            self._count = count
        }

        @inlinable
        public var count: Int { _count }

        @inlinable
        public var view: Path.Borrowed {
            @_lifetime(borrow self) borrowing get {
                if let spill = _spill {
                    let pointer = unsafe spill._storage.withUnsafeMutablePointerToElements { unsafe UnsafePointer($0) }
                    let view = unsafe Path.Borrowed(pointer, count: Cardinal(UInt(_count)))
                    return unsafe _overrideLifetime(view, borrowing: self)
                }
                let pointer = _inline.span.withUnsafeBufferPointer { buffer in
                    guard let base = buffer.baseAddress else {
                        preconditionFailure("Path.Small: inline storage always holds the NUL")
                    }
                    return unsafe base
                }
                let view = unsafe Path.Borrowed(pointer, count: Cardinal(UInt(_count)))
                return unsafe _overrideLifetime(view, borrowing: self)
            }
        }
    }

    extension Path.Small: Hashable {

        @inlinable
        public static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.isEqual(to: rhs)
        }

        @inlinable
        public func hash(into hasher: inout Hasher) {
            combine(into: &hasher)
        }
    }

    extension Path.Small: CustomStringConvertible, CustomDebugStringConvertible {

        public var description: Swift::String { string }

        public var debugDescription: Swift::String { "Path.Small(\"\(string)\")" }
    }

#endif
