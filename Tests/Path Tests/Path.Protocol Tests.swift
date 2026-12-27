import Path
import String
import Testing

#if os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI)

    extension `Path Tests` {
        @Suite
        struct Conformance {}

        @Suite
        struct Unique {}

        @Suite
        struct Small {}

        #if os(Windows)
            static let separator: Path.Char = 0x5C
        #else
            static let separator: Path.Char = 0x2F
        #endif

        static func native(_ text: Swift.String) -> Swift.String {
            #if os(Windows)
                Swift.String(text.map { $0 == "/" ? "\\" : $0 })
            #else
                text
            #endif
        }
    }

    extension `Path Tests`.Conformance {

        @Test
        func `text round-trips through every store`() throws {
            let shared = try Path(validating: "/tmp/a b")
            let unique = try Path.Unique(validating: "/tmp/a b")
            let small = try Path.Small<256>(validating: "/tmp/a b")
            let spilled = try Path.Small<4>(validating: "/tmp/a b")
            #expect(shared.string == `Path Tests`.native("/tmp/a b"))
            #expect(unique.string == `Path Tests`.native("/tmp/a b"))
            #expect(small.string == `Path Tests`.native("/tmp/a b"))
            #expect(spilled.string == `Path Tests`.native("/tmp/a b"))
        }

        @Test
        func `text rejects empty, NUL and control characters`() throws {
            let texts: [(Swift.String, Path.Error)] = [
                ("", .empty),
                ("a\u{0}b", .containsInteriorNUL),
                ("a\nb", .containsControlCharacters),
                ("a\u{7F}", .containsControlCharacters),
            ]
            for (text, error) in texts {
                #expect(throws: error) { _ = try Path(validating: text) }
                #expect(throws: error) { _ = try Path.Unique(validating: text).count }
            }
        }

        @Test
        func `the view is NUL-terminated and counts code units`() throws {
            let path = try Path(validating: "/tmp/é")
            let view = path.view
            #expect(view.count == path.count)
            #expect(unsafe view.pointer[view.count] == 0)
            #if os(Windows)
                #expect(path.count == "/tmp/é".utf16.count)
            #else
                #expect(path.count == "/tmp/é".utf8.count)
            #endif
        }

        @Test
        func `a copy shares its storage and compares equal`() throws {
            let a = try Path(validating: "/usr/lib")
            let b = a
            #expect(a == b)
            #expect(a.hashValue == b.hashValue)
            let again = try Path(validating: "/usr/lib")
            #expect(Set([a, b, again]).count == 1)
            #expect(a.string != `Path Tests`.native("/usr/libx"))
        }

        @Test
        func `joining puts the separator between, when one is given`() throws {
            let a = try Path(validating: "/usr")
            let b = try Path(validating: "lib")
            #expect(Path.joining(a.view, separator: `Path Tests`.separator, b.view).string == `Path Tests`.native("/usr/lib"))
            #expect(Path.joining(a.view, separator: nil, b.view).string == `Path Tests`.native("/usrlib"))
        }

        @Test
        func `prefix and suffix copy code units`() throws {
            let path = try Path(validating: "/usr/lib")
            #expect(path.prefix(4).string == `Path Tests`.native("/usr"))
            #expect(path.suffix(from: 5)?.string == "lib")
        }

        @Test
        func `a prefix takes at most the whole path, and a suffix past the end is none`() throws {
            let path = try Path(validating: "/usr/lib")
            #expect(path.prefix(0).count == 0)
            #expect(path.prefix(8) == path)
            #expect(path.prefix(9) == path)
            #expect(path.prefix(.max) == path)
            #expect(path.suffix(from: 0) == path)
            #expect(path.suffix(from: 8)?.count == 0)
            #expect(path.suffix(from: 9) == nil)
            #expect(path.suffix(from: Ordinal(UInt.max)) == nil)
        }

        @Test
        func `a hash tells where one path ends and the next begins`() {
            func hash(_ first: Path, _ second: Path) -> Int {
                var hasher = Hasher()
                first.combine(into: &hasher)
                second.combine(into: &hasher)
                return hasher.finalize()
            }
            #expect(hash("ab", "c") != hash("a", "bc"))
        }

        @Test
        func `every store holds an empty path`() {
            #expect(unsafe Path(count: 0) { _ in }.string.isEmpty)
            #expect(unsafe Path.Small<4>(count: 0) { _ in }.string.isEmpty)
            #expect(unsafe Path.Small<0>(count: 0) { _ in }.string.isEmpty)
            let unique = unsafe Path.Unique(count: 0) { _ in }
            #expect(unique.string.isEmpty)
        }

        @Test
        func `text outside ASCII is kept, and only C0 controls and DEL are refused`() throws {
            for text in ["/tmp/é", "/tmp/\u{85}", "/tmp/\u{1F4C1}", "/tmp/\u{FF0F}"] {
                let path = try Path(validating: text)
                #expect(path.string == `Path Tests`.native(text))
                #if os(Windows)
                    #expect(path.count == text.utf16.count)
                #else
                    #expect(path.count == text.utf8.count)
                #endif
            }
            #expect(throws: Path.Error.containsControlCharacters) { _ = try Path(validating: "é\u{1F}") }
            #expect(throws: Path.Error.containsInteriorNUL) { _ = try Path(validating: "é\u{0}\n") }
        }

        @Test
        func `the last separator`() throws {
            let path = try Path(validating: "/usr/lib")
            #expect(path.content[4] == `Path Tests`.separator)
            #expect(Path.Scan.last(in: path.content, primary: `Path Tests`.separator) == 4)
            #expect(Path.Scan.last(in: path.content, primary: 0x5C, alt: 0x2F) == 4)
            #expect(Path.Scan.last(in: path.content, primary: 0x3A) == nil)
        }

        @Test
        func `combine feeds the same hash for every store`() throws {
            let shared = try Path(validating: "/a/b")
            let small = try Path.Small<8>(validating: "/a/b")
            var a = Hasher()
            var b = Hasher()
            shared.combine(into: &a)
            small.combine(into: &b)
            #expect(a.finalize() == b.finalize())
            #expect(shared.hashValue == small.hashValue)
        }

        @Test
        func `isEqual compares across stores`() throws {
            let shared = try Path(validating: "/a/b")
            let unique = try Path.Unique(validating: "/a/b")
            let small = try Path.Small<8>(validating: "/a/b")
            let sharedUnique = shared.isEqual(to: unique)
            let uniqueSmall = unique.isEqual(to: small)
            let smallShared = small.isEqual(to: shared)
            #expect(sharedUnique)
            #expect(uniqueSmall)
            #expect(smallShared)
        }
    }

    extension `Path Tests`.Conformance {

        @Test
        func `a literal and validating hold the same path`() throws {
            #expect(try Path(validating: "a/b") == Path("a/b"))
        }

        #if os(Windows)
            @Test
            func `validating turns a slash into a backslash`() throws {
                #expect(try Path(validating: "a/b").string == "a\\b")
            }

            @Test
            func `validating keeps the slash of a verbatim path`() throws {
                #expect(try Path(validating: "\\\\?\\C:/a").string == "\\\\?\\C:/a")
            }
        #endif
    }

    extension `Path Tests`.Unique {

        @Test
        func `push grows the buffer and truncate keeps it`() throws {
            var path = try Path.Unique(validating: "/root")
            let name = try Path(validating: "child")
            path.push(name.view, separator: `Path Tests`.separator)
            #expect(path.string == `Path Tests`.native("/root/child"))
            #expect(unsafe path.view.pointer[path.count] == 0)
            path.truncate(to: 5)
            #expect(path.string == `Path Tests`.native("/root"))
            path.push(name.view, separator: `Path Tests`.separator)
            path.push(name.view, separator: `Path Tests`.separator)
            #expect(path.string == `Path Tests`.native("/root/child/child"))
        }

        @Test
        func `push without a separator joins the units`() throws {
            var path = try Path.Unique(validating: "a")
            path.push(("b" as Path).view, separator: nil)
            #expect(path.string == "ab")
        }

        @Test
        func `push within the room keeps the buffer`() throws {
            var path = try Path.Unique(validating: "abcdef")
            let before = unsafe UInt(bitPattern: path.view.pointer)
            path.truncate(to: 3)
            path.push(("xyz" as Path).view, separator: nil)
            let after = unsafe UInt(bitPattern: path.view.pointer)
            #expect(before == after)
            #expect(path.string == "abcxyz")
        }

        @Test
        func `truncating to more than the path holds leaves it whole`() throws {
            var path = try Path.Unique(validating: "abc")
            path.truncate(to: 4)
            #expect(path.string == "abc")
            path.truncate(to: .max)
            #expect(path.string == "abc")
            path.truncate(to: 0)
            #expect(path.string.isEmpty)
        }

        @Test
        func `an empty buffer is adopted`() {
            let path = unsafe Path.Unique(count: 0) { _ in }
            let (pointer, count) = unsafe path.take()
            let again = unsafe Path.Unique(adopting: pointer, count: Cardinal(UInt(count)))
            #expect(again.string.isEmpty)
        }

        @Test
        func `take hands the buffer back, and adopting takes it again`() throws {
            let path = try Path.Unique(validating: "/x")
            let (pointer, count) = unsafe path.take()
            #expect(count == 2)
            let again = unsafe Path.Unique(adopting: pointer, count: Cardinal(UInt(count)))
            #expect(again.string == `Path Tests`.native("/x"))
            let shared = again.shared()
            #expect(shared.string == `Path Tests`.native("/x"))
        }
    }

    extension `Path Tests`.Small {

        @Test
        func `short paths stay inline, long ones spill`() throws {
            let short = try Path.Small<8>(validating: "/a/b")
            let long = try Path.Small<8>(validating: "/a/b/c/d/e")
            #expect(short.count == 4)
            #expect(long.count == 10)
            #expect(unsafe short.view.pointer[short.count] == 0)
            #expect(unsafe long.view.pointer[long.count] == 0)
            let shortAgain = try Path.Small<8>(validating: "/a/b")
            let longAgain = try Path.Small<8>(validating: "/a/b/c/d/e")
            #expect(short == shortAgain)
            #expect(long == longAgain)
        }

        @Test
        func `a path one short of capacity is inline; at capacity it spills`() throws {
            let inline = try Path.Small<4>(validating: "abc")
            let spilled = try Path.Small<4>(validating: "abcd")
            #expect(inline.string == "abc")
            #expect(spilled.string == "abcd")
        }
    }

#endif
