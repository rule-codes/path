#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    extension Path {

        @usableFromInline
        internal struct Lexemes: Hashable {

            @usableFromInline var style: Style

            @usableFromInline var kind: Root.Kind?

            @usableFromInline var root: [Char]

            @usableFromInline var components: [[Char]]

            @usableFromInline
            internal init(style: Style, kind: Root.Kind?, root: [Char], components: [[Char]]) {
                self.style = style
                self.kind = kind
                self.root = root
                self.components = components
            }
        }
    }

    extension Path.Lexemes {

        @usableFromInline
        internal init(_ units: [Path.Char], style: Path.Style) {
            let windows = style == .windows
            let verbatim = windows && units.starts(with: [0x5C, 0x5C, 0x3F, 0x5C])
            func isSeparator(_ unit: Path.Char) -> Bool {
                windows ? unit == 0x5C || (!verbatim && unit == 0x2F) : unit == 0x2F
            }
            func end(from start: Int) -> Int {
                var index = start
                while index < units.count, !isSeparator(units[index]) { index += 1 }
                return index
            }
            func isDrive(at start: Int) -> Bool {
                guard units.count >= start + 2, units[start + 1] == 0x3A else { return false }
                let letter = units[start] | 0x20
                return letter >= 0x61 && letter <= 0x7A
            }
            var length = 0
            var kind: Path.Root.Kind?
            if !windows {
                if units.first == 0x2F { (kind, length) = (.directory, 1) }
            } else if verbatim {
                kind = .verbatim
                let unc =
                    units.count >= 8 && units[4] | 0x20 == 0x75 && units[5] | 0x20 == 0x6E
                    && units[6] | 0x20 == 0x63 && units[7] == 0x5C
                length = unc ? end(from: Swift.min(end(from: 8) + 1, units.count)) : end(from: 4)
                if length < units.count { length += 1 }
            } else if units.count >= 2, isSeparator(units[0]), isSeparator(units[1]) {
                kind = .share
                length = end(from: Swift.min(end(from: 2) + 1, units.count))
                if length < units.count { length += 1 }
            } else if isDrive(at: 0) {
                let rooted = units.count > 2 && isSeparator(units[2])
                (kind, length) = rooted ? (.drive, 3) : (.driveRelative, 2)
            } else if let first = units.first, isSeparator(first) {
                (kind, length) = (.directory, 1)
            }
            var components: [[Path.Char]] = []
            var start = length
            while start < units.count {
                let stop = end(from: start)
                if stop > start { components.append(Array(units[start..<stop])) }
                start = stop + 1
            }
            let root = units[..<length].map { windows && !verbatim && $0 == 0x2F ? 0x5C : $0 }
            self.init(style: style, kind: kind, root: root, components: components)
        }

        @usableFromInline
        internal var separator: Path.Char { style == .windows ? 0x5C : 0x2F }

        @usableFromInline
        internal var isAnchored: Bool {
            switch kind {
            case .none, .driveRelative: false
            case .directory, .drive, .share, .verbatim: true
            }
        }

        @usableFromInline
        internal var units: [Path.Char] {
            var result = root
            let open = result.isEmpty || result.last == separator || kind == .driveRelative
            if !open, !components.isEmpty { result.append(separator) }
            for (index, component) in components.enumerated() {
                if index > 0 { result.append(separator) }
                result.append(contentsOf: component)
            }
            return result
        }

        @usableFromInline
        internal var normalized: Self {
            var result = self
            if kind != .verbatim {
                var stack: [[Path.Char]] = []
                stack.reserveCapacity(components.count)
                for component in components where component != [0x2E] {
                    if component != [0x2E, 0x2E] {
                        stack.append(component)
                    } else if let last = stack.last, last != [0x2E, 0x2E] {
                        stack.removeLast()
                    } else if !isAnchored {
                        stack.append(component)
                    }
                }
                result.components = stack
            }
            let drifted =
                style == .windows && kind == nil
                && result.components.first.map { $0.count >= 2 && $0[1] == 0x3A } == true
            if drifted || (result.root.isEmpty && result.components.isEmpty) {
                result.components.insert([0x2E], at: 0)
            }
            return result
        }

        @usableFromInline
        internal func contained(_ other: Self) throws(Path.Containment.Error) -> Self {
            guard other.kind == nil else { throw .rooted }
            var stack: [[Path.Char]] = []
            stack.reserveCapacity(other.components.count)
            for component in other.components where component != [0x2E] {
                if component == [0x2E, 0x2E] {
                    guard stack.popLast() != nil else { throw .escapes }
                    continue
                }
                if style == .windows {
                    let trimmable = component.allSatisfy { $0 == 0x2E || $0 == 0x20 }
                    let drive = component.count >= 2 && component[1] == 0x3A
                    guard !trimmable, !drive else { throw .escapes }
                }
                stack.append(component)
            }
            var result = self
            result.components += stack
            return result
        }

        @usableFromInline
        internal func hasSameRoot(as other: Self) -> Bool {
            func folded(_ units: [Path.Char]) -> [Path.Char] {
                guard style == .windows else { return units }
                var result = units.map { $0 >= 0x41 && $0 <= 0x5A ? $0 | 0x20 : $0 }
                if result.last == separator, kind == .share || kind == .verbatim { result.removeLast() }
                return result
            }
            return kind == other.kind && folded(root) == folded(other.root)
        }

        @usableFromInline
        internal func hasSuffix(_ other: Self) -> Bool {
            if other.kind != nil { return hasSameRoot(as: other) && components == other.components }
            return components.count >= other.components.count
                && Array(components.suffix(other.components.count)) == other.components
        }

        @usableFromInline
        internal func route(from base: Self) -> Self? {
            guard hasSameRoot(as: base) else { return nil }
            let target = normalized.components.filter { $0 != [0x2E] }
            let origin = base.normalized.components.filter { $0 != [0x2E] }
            var shared = 0
            while shared < target.count, shared < origin.count, target[shared] == origin[shared] { shared += 1 }
            let climbed = origin[shared...]
            guard !climbed.contains([0x2E, 0x2E]) else { return nil }
            var components = [[Path.Char]](repeating: [0x2E, 0x2E], count: climbed.count)
            components += target[shared...]
            return Self(style: style, kind: nil, root: [], components: components).normalized
        }
    }

#endif
