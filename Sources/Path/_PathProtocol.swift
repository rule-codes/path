#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        public init?(checking string: Swift::String) {
            do throws(Path.Error) {
                try self.init(validating: string)
            } catch {
                return nil
            }
        }
    }

#endif

#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Cardinal
    public import Ordinal

    extension _PathProtocol where Self: ~Copyable {

        @inlinable
        @_lifetime(borrow self)
        public borrowing func layout(style: Path.Style = .native) -> Path.Layout {
            let layout = Path.Layout(content, style: style)
            return unsafe _overrideLifetime(layout, borrowing: self)
        }

        @inlinable
        internal static func _emitted(_ emit: ((Path.Char) -> Void) -> Void) -> Self {
            var count = 0
            emit { _ in count += 1 }
            return unsafe Self(count: Cardinal(UInt(count))) { base in
                var position = count
                emit { unit in
                    position -= 1
                    unsafe base[position] = unit
                }
            }
        }

        @inlinable
        public var root: Path.Root? { root(style: .native) }

        @inlinable
        public borrowing func root(style: Path.Style) -> Path.Root? {
            let layout = layout(style: style)
            guard let kind = layout.kind else { return nil }
            return Path.Root(kind: kind, path: Path._emitted { put in layout._emitRoot(after: false, to: put) })
        }

        @inlinable
        public var rootless: Self? { rootless(style: .native) }

        @inlinable
        public borrowing func rootless(style: Path.Style) -> Self? {
            let layout = layout(style: style)
            guard layout.component(from: layout.rootEnd) != nil else { return nil }
            return Self._emitted { put in
                var walk = layout._walk
                var written = false
                while let range = walk.next(in: layout) { layout._emit(range, after: &written, to: put) }
            }
        }

        @inlinable
        public var normalized: Self { normalized(style: .native) }

        @inlinable
        public borrowing func normalized(style: Path.Style) -> Self {
            let layout = layout(style: style)
            return Self._emitted { put in layout._emitNormalized(to: put) }
        }

        @inlinable
        public var isNormalized: Bool { isNormalized(style: .native) }

        @inlinable
        public borrowing func isNormalized(style: Path.Style) -> Bool {
            let layout = layout(style: style)
            var position = layout.units.count
            var matches = true
            layout._emitNormalized { unit in
                position -= 1
                if position < 0 {
                    matches = false
                } else if layout.units[position] != unit {
                    matches = false
                }
            }
            return matches && position == 0
        }

        @inlinable
        public borrowing func appending<Other: _PathProtocol & ~Copyable>(
            contained other: borrowing Other,
            style: Path.Style = .native
        ) throws(Path.Containment.Error) -> Self {
            let base = layout(style: style)
            let added = other.layout(style: style)
            guard added.kind == nil else { throw .rooted }
            var depth = 0
            var position = added.rootEnd
            while let component = added.component(from: position) {
                position = component.upperBound
                let range = Int(bitPattern: component.lowerBound)..<Int(bitPattern: component.upperBound)
                if added._isCurrent(range) { continue }
                if added._isParent(range) {
                    guard depth > 0 else { throw .escapes }
                    depth -= 1
                    continue
                }
                if style == .windows {
                    var trimmable = true
                    for index in range where added.units[index] != 0x2E && added.units[index] != 0x20 {
                        trimmable = false
                    }
                    guard !trimmable, !added._isDrive(range) else { throw .escapes }
                }
                depth += 1
            }
            return Self._emitted { put in
                var written = false
                var walk = Path.Layout.Walk(from: added.units.count, resolves: true, skipsCurrent: true)
                while let range = walk.next(in: added) { added._emit(range, after: &written, to: put) }
                var kept = base._walk
                while let range = kept.next(in: base) { base._emit(range, after: &written, to: put) }
                base._emitRoot(after: written, to: put)
            }
        }

        @inlinable
        public borrowing func hasSuffix<Other: _PathProtocol & ~Copyable>(
            _ other: borrowing Other,
            style: Path.Style = .native
        ) -> Bool {
            let whole = layout(style: style)
            let suffix = other.layout(style: style)
            if suffix.kind != nil, !whole._hasSameRoot(as: suffix) { return false }
            var mine = whole._walk
            var theirs = suffix._walk
            while let expected = theirs.next(in: suffix) {
                guard let range = mine.next(in: whole), whole._equal(range, suffix, expected) else { return false }
            }
            return suffix.kind == nil || mine.next(in: whole) == nil
        }

        @inlinable
        public borrowing func replacing<Other: _PathProtocol & ~Copyable>(
            components range: Swift::Range<Ordinal>,
            with replacement: borrowing Other,
            style: Path.Style = .native
        ) -> Self? {
            let other = replacement.layout(style: style)
            precondition(other.kind == nil, "A replacement is a path without a root")
            return _replacing(range, with: other, style: style)
        }

        @inlinable
        public borrowing func inserting<Other: _PathProtocol & ~Copyable>(
            _ other: borrowing Other,
            at position: Ordinal,
            style: Path.Style = .native
        ) -> Self? {
            replacing(components: position..<position, with: other, style: style)
        }

        @inlinable
        public borrowing func removing(
            components range: Swift::Range<Ordinal>,
            style: Path.Style = .native
        ) -> Self? {
            _replacing(range, with: Path.Layout(Swift::Span<Path.Char>(), style: style), style: style)
        }

        @inlinable
        internal borrowing func _replacing(
            _ range: Swift::Range<Ordinal>,
            with other: borrowing Path.Layout,
            style: Path.Style
        ) -> Self? {
            let layout = layout(style: style)
            let lower = Int(bitPattern: range.lowerBound)
            let upper = Int(bitPattern: range.upperBound)
            let count = layout._count(layout._walk)
            precondition(lower >= 0 && upper <= count, "The components to replace are within the path")
            if layout.rootEnd == 0, count == upper - lower, other.component(from: other.rootEnd) == nil {
                return nil
            }
            return Self._emitted { put in
                var written = false
                var walk = layout._walk
                var index = count
                while index > upper, let component = walk.next(in: layout) {
                    layout._emit(component, after: &written, to: put)
                    index -= 1
                }
                var replacement = other._walk
                while let component = replacement.next(in: other) {
                    other._emit(component, after: &written, to: put)
                }
                while index > lower, walk.next(in: layout) != nil { index -= 1 }
                while let component = walk.next(in: layout) { layout._emit(component, after: &written, to: put) }
                layout._emitRoot(after: written, to: put)
            }
        }

        @inlinable
        public borrowing func route<Other: _PathProtocol & ~Copyable>(
            from base: borrowing Other,
            style: Path.Style = .native
        ) -> Self? {
            let target = layout(style: style)
            let origin = base.layout(style: style)
            guard target._hasSameRoot(as: origin) else { return nil }
            let targets = Path.Layout.Walk(
                from: target.units.count,
                resolves: target.kind != .verbatim,
                skipsCurrent: true
            )
            let origins = Path.Layout.Walk(
                from: origin.units.count,
                resolves: origin.kind != .verbatim,
                skipsCurrent: true
            )
            let targetCount = target._count(targets)
            let originCount = origin._count(origins)
            var shared = Swift.min(targetCount, originCount)
            var highestParent = -1
            var ahead = targets
            var behind = origins
            var index = Swift.max(targetCount, originCount)
            while index > 0 {
                index -= 1
                let mine = index < targetCount ? ahead.next(in: target) : nil
                let theirs = index < originCount ? behind.next(in: origin) : nil
                if let theirs, highestParent < 0, origin._isParent(theirs) { highestParent = index }
                guard let mine, let theirs else { continue }
                if !target._equal(mine, origin, theirs) { shared = index }
            }
            guard highestParent < shared else { return nil }
            return Self._emitted { put in
                var written = false
                var startsWithDrive = false
                let climbed = originCount - shared
                var climbs = climbed
                var walk = targets
                var index = targetCount
                while index > shared, let range = walk.next(in: target) {
                    index -= 1
                    if target._isParent(range) {
                        climbs += 1
                    } else if climbs > climbed {
                        climbs -= 1
                    } else {
                        target._emit(range, after: &written, to: put)
                        startsWithDrive = target._isDrive(range)
                    }
                }
                while climbs > 0 {
                    climbs -= 1
                    if written { put(target._separator) }
                    put(0x2E)
                    put(0x2E)
                    written = true
                    startsWithDrive = false
                }
                target._emitDot(isRooted: false, startsWithDrive: startsWithDrive, after: &written, to: put)
            }
        }
    }

#endif
