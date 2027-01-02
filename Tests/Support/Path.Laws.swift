#if (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    import Cardinal
    import String_Test_Support
    public import Path

    extension Path {
        public enum Laws {}
    }

    extension Path.Laws {

        public static func holds<Subject: Path.`Protocol` & ~Copyable>(_: Subject.Type, units: [Path.Char]) -> Bool {
            let subject = unsafe Subject(count: Cardinal(counting: units)) { base in
                for (offset, unit) in units.enumerated() {
                    unsafe (base + offset).initialize(to: unit)
                }
            }
            let content = subject.content
            guard subject.count == units.count, content.count == units.count else { return false }
            for offset in units.indices where content[offset] != units[offset] {
                return false
            }
            return true
        }
    }

#endif
