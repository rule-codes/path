#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path.Layout {

        @frozen
        @usableFromInline
        internal struct Walk {

            @usableFromInline var cursor: Int

            @usableFromInline let resolves: Bool

            @usableFromInline let skipsCurrent: Bool

            @usableFromInline var climbs: Int

            @usableFromInline var parent: Swift::Range<Int>

            @inlinable
            internal init(from cursor: Int, resolves: Bool, skipsCurrent: Bool) {
                self.cursor = cursor
                self.resolves = resolves
                self.skipsCurrent = skipsCurrent
                self.climbs = 0
                self.parent = 0..<0
            }
        }
    }

    extension Path.Layout.Walk {

        @inlinable
        internal mutating func next(in layout: borrowing Path.Layout) -> Swift::Range<Int>? {
            while let range = layout._component(before: cursor) {
                cursor = range.lowerBound
                if skipsCurrent, layout._isCurrent(range) { continue }
                if resolves {
                    if layout._isParent(range) {
                        climbs += 1
                        parent = range
                        continue
                    }
                    if climbs > 0 {
                        climbs -= 1
                        continue
                    }
                }
                return range
            }
            guard climbs > 0, !layout._isAnchored else { return nil }
            climbs -= 1
            return parent
        }
    }

#endif
