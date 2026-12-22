import Path
import Testing

extension `Path Tests` {
    @Suite
    struct Text {}
}

extension `Path Tests`.Text {
    @Test
    func `A path is written as its text, and named as a path for debugging`() {
        let path: Path = "a.txt"
        #expect(path.description == "a.txt")
        #expect(path.debugDescription == #"Path("a.txt")"#)
        #expect(Swift.String(path) == "a.txt")
    }

    @Test
    func `A small path is written as its text, inline and spilled`() throws {
        for text in ["a", "abcdefgh"] {
            let path = try Path.Small<4>(validating: text)
            #expect(path.description == text)
            #expect(path.debugDescription == "Path.Small(\"\(text)\")")
        }
    }

    @Test
    func `A stem and an extension are named as such for debugging`() {
        let stem: Path.Stem = "a"
        let suffix: Path.Extension = "txt"
        #expect(stem.debugDescription == #"Path.Stem("a")"#)
        #expect(suffix.debugDescription == #"Path.Extension("txt")"#)
    }
}
