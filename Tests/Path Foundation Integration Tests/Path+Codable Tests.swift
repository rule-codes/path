import Foundation
import Path_Foundation_Integration
import Testing

extension `Path Tests` {
    @Suite struct Codable {}
}

extension `Path Tests`.Codable {
    @Test
    func `a path is coded as its text, and refused when the text is no path`() throws {
        let paths: [Path] = ["a", "b.txt"]
        let data = try JSONEncoder().encode(paths)
        #expect(String(decoding: data, as: UTF8.self) == #"["a","b.txt"]"#)
        #expect(try JSONDecoder().decode([Path].self, from: data) == paths)
        #expect(throws: Path.Error.empty) { try JSONDecoder().decode([Path].self, from: Data(#"[""]"#.utf8)) }
    }
}
