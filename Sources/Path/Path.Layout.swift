#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Ordinal

    extension Path {

        @frozen
        public struct Layout: ~Escapable {

            public let units: Swift::Span<Path.Char>

            public let style: Style

            public let kind: Root.Kind?

            public let rootEnd: Ordinal

            @inlinable
            @_lifetime(copy units)
            public init(_ units: Swift::Span<Path.Char>, style: Style = .native) {
                let windows = style == .windows
                let verbatim =
                    windows && units.count >= 4 && units[0] == 0x5C && units[1] == 0x5C && units[2] == 0x3F
                    && units[3] == 0x5C
                var length = 0
                var kind: Path.Root.Kind?
                func separates(_ unit: Path.Char) -> Bool {
                    unit == 0x5C || (!verbatim && unit == 0x2F)
                }
                if !windows {
                    if units.count > 0, units[0] == 0x2F { (kind, length) = (.directory, 1) }
                } else if verbatim {
                    kind = .verbatim
                    let unc =
                        units.count >= 8 && units[4] | 0x20 == 0x75 && units[5] | 0x20 == 0x6E
                        && units[6] | 0x20 == 0x63 && units[7] == 0x5C
                    length = unc ? 8 : 4
                    var parts = unc ? 2 : 1
                    while parts > 0 {
                        while length < units.count, !separates(units[length]) { length += 1 }
                        parts -= 1
                        if length < units.count { length += 1 }
                    }
                } else if units.count >= 2, separates(units[0]), separates(units[1]) {
                    kind = .share
                    length = 2
                    var parts = 2
                    while parts > 0 {
                        while length < units.count, !separates(units[length]) { length += 1 }
                        parts -= 1
                        if length < units.count { length += 1 }
                    }
                } else if units.count >= 2, units[1] == 0x3A, units[0] | 0x20 >= 0x61, units[0] | 0x20 <= 0x7A {
                    let rooted = units.count > 2 && separates(units[2])
                    (kind, length) = rooted ? (.drive, 3) : (.driveRelative, 2)
                } else if units.count > 0, separates(units[0]) {
                    (kind, length) = (.directory, 1)
                }
                self.units = units
                self.style = style
                self.kind = kind
                self.rootEnd = Ordinal(UInt(length))
            }

            @inlinable
            @_lifetime(copy units)
            public init(rootless units: Swift::Span<Path.Char>, style: Style = .native) {
                self.units = units
                self.style = style
                self.kind = nil
                self.rootEnd = 0
            }
        }
    }

    extension Path.Layout {

        @inlinable
        internal var _rootLength: Int { Int(bitPattern: rootEnd) }

        @inlinable
        public func component(from position: Ordinal) -> Swift::Range<Ordinal>? {
            guard let start = Int(exactly: position), let range = _component(from: start) else { return nil }
            return Self._positions(range)
        }

        @inlinable
        public func component(before position: Ordinal) -> Swift::Range<Ordinal>? {
            let end = Int(bitPattern: Swift.min(position, Ordinal(UInt(units.count))))
            guard let range = _component(before: end) else { return nil }
            return Self._positions(range)
        }

        @inlinable
        internal static func _positions(_ range: Swift::Range<Int>) -> Swift::Range<Ordinal> {
            Ordinal(UInt(range.lowerBound))..<Ordinal(UInt(range.upperBound))
        }

        @inlinable
        internal func _component(from position: Int) -> Swift::Range<Int>? {
            var start = Swift.max(position, _rootLength)
            while start < units.count, _separates(units[start]) { start += 1 }
            guard start < units.count else { return nil }
            var end = start
            while end < units.count, !_separates(units[end]) { end += 1 }
            return start..<end
        }

        @inlinable
        internal func _component(before position: Int) -> Swift::Range<Int>? {
            let root = _rootLength
            var end = position
            while end > root, _separates(units[end - 1]) { end -= 1 }
            guard end > root else { return nil }
            var start = end
            while start > root, !_separates(units[start - 1]) { start -= 1 }
            return start..<end
        }

        @inlinable
        internal func _unit(at index: Int) -> Path.Char? {
            index >= 0 && index < units.count ? units[index] : nil
        }

        @inlinable
        internal var _separator: Path.Char { style == .windows ? 0x5C : 0x2F }

        @inlinable
        internal func _separates(_ unit: Path.Char) -> Bool {
            guard style == .windows else { return unit == 0x2F }
            return unit == 0x5C || (kind != .verbatim && unit == 0x2F)
        }

        @inlinable
        internal var _isAnchored: Bool {
            switch kind {
            case .none, .driveRelative: false
            case .directory, .drive, .share, .verbatim: true
            }
        }

        @inlinable
        internal func _rootUnit(at index: Int) -> Path.Char {
            let unit = units[index]
            return style == .windows && kind != .verbatim && unit == 0x2F ? 0x5C : unit
        }

        @inlinable
        internal func _unit(of range: Swift::Range<Int>, at offset: Int) -> Path.Char {
            units[range.lowerBound + offset]
        }

        @inlinable
        internal func _isCurrent(_ range: Swift::Range<Int>) -> Bool {
            range.count == 1 && _unit(of: range, at: 0) == 0x2E
        }

        @inlinable
        internal func _isParent(_ range: Swift::Range<Int>) -> Bool {
            range.count == 2 && _unit(of: range, at: 0) == 0x2E && _unit(of: range, at: 1) == 0x2E
        }

        @inlinable
        internal func _isDrive(_ range: Swift::Range<Int>) -> Bool {
            range.count >= 2 && _unit(of: range, at: 1) == 0x3A
        }

        @inlinable
        internal func _equal(_ range: Swift::Range<Int>, _ other: borrowing Self, _ otherRange: Swift::Range<Int>) -> Bool {
            guard range.count == otherRange.count else { return false }
            for offset in 0..<range.count
            where _unit(of: range, at: offset) != other._unit(of: otherRange, at: offset) {
                return false
            }
            return true
        }

        @inlinable
        internal func _emit(_ range: Swift::Range<Int>, after written: inout Bool, to put: (Path.Char) -> Void) {
            if written { put(_separator) }
            var index = range.upperBound
            while index > range.lowerBound {
                index -= 1
                put(units[index])
            }
            written = true
        }

        @inlinable
        internal func _emitRoot(after written: Bool, to put: (Path.Char) -> Void) {
            let length = _rootLength
            guard length > 0 else { return }
            if written, kind != .driveRelative, _rootUnit(at: length - 1) != _separator { put(_separator) }
            var index = length
            while index > 0 {
                index -= 1
                put(_rootUnit(at: index))
            }
        }

        @inlinable
        public var resolvedWalk: Walk { Walk(from: units.count, resolves: true, skipsCurrent: true) }

        @inlinable
        internal var _walk: Walk { Walk(from: units.count, resolves: false, skipsCurrent: false) }

        @inlinable
        internal var _normalizedWalk: Walk {
            Walk(from: units.count, resolves: kind != .verbatim, skipsCurrent: kind != .verbatim)
        }

        @inlinable
        internal func _count(_ walk: Walk) -> Int {
            var walk = walk
            var count = 0
            while walk.next(in: self) != nil { count += 1 }
            return count
        }

        @inlinable
        internal func _emitDot(
            isRooted: Bool,
            startsWithDrive: Bool,
            after written: inout Bool,
            to put: (Path.Char) -> Void
        ) {
            let drifted = style == .windows && !isRooted && startsWithDrive
            guard drifted || (!isRooted && !written) else { return }
            if written { put(_separator) }
            put(0x2E)
            written = true
        }

        @inlinable
        internal func _emitNormalized(to put: (Path.Char) -> Void) {
            var walk = _normalizedWalk
            var written = false
            var startsWithDrive = false
            while let range = walk.next(in: self) {
                _emit(range, after: &written, to: put)
                startsWithDrive = _isDrive(range)
            }
            _emitDot(isRooted: kind != nil, startsWithDrive: startsWithDrive, after: &written, to: put)
            _emitRoot(after: written, to: put)
        }

        @inlinable
        internal func _hasSameRoot(as other: borrowing Self) -> Bool {
            guard kind == other.kind else { return false }
            var count = _rootLength
            var otherCount = other._rootLength
            if kind == .share || kind == .verbatim {
                if count > 0, _rootUnit(at: count - 1) == _separator { count -= 1 }
                if otherCount > 0, other._rootUnit(at: otherCount - 1) == _separator { otherCount -= 1 }
            }
            guard count == otherCount else { return false }
            while count > 0 {
                count -= 1
                if _folded(_rootUnit(at: count)) != _folded(other._rootUnit(at: count)) { return false }
            }
            return true
        }

        @inlinable
        internal func _folded(_ unit: Path.Char) -> Path.Char {
            style == .windows && unit >= 0x41 && unit <= 0x5A ? unit | 0x20 : unit
        }
    }

#endif
