import Path
import Testing

extension `Path Tests` {
    @Suite
    struct `String Scope Array` {}
}

extension `Path Tests`.`String Scope Array` {
    @Test
    func `Terminated array holds each string, terminated, and ends in nil`() throws {
        let strings = try unsafe Path.scope.array(["/bin/sh", "", "-c"], ["A=1"]) { pointers, _ in
            var strings: [Swift.String] = []
            var index = 0
            while let pointer = unsafe pointers[index] {
                var count = 0
                while unsafe pointer[count] != 0 { count += 1 }
                strings.append(
                    unsafe Swift.String(decoding: UnsafeBufferPointer(start: pointer, count: count), as: Path.Codec.self)
                )
                index += 1
            }
            return strings
        }
        #expect(strings == ["/bin/sh", "", "-c"])
    }

    @Test
    func `Second array continues the index of an interior NUL`() {
        #expect(throws: Path.String.Conversion.Error.interiorNUL(index: 2)) {
            try unsafe Path.scope.array(["a", "b"], ["c\0"]) { _, _ in () }
        }
    }

    @Test
    func `A body's error is told apart from a string that cannot be converted`() {
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try unsafe Path.scope.array(["a"], ["b"]) { _, _ throws(Path.Error) in throw .empty }
        }
        #expect(throws: Path.String.Error<Path.Error>.conversion(.interiorNUL(index: 1))) {
            try unsafe Path.scope.array(["a"], ["b\0"]) { _, _ throws(Path.Error) in throw .empty }
        }
    }

    @Test
    func `A body that throws the scope's own error is not wrapped again`() {
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try unsafe Path.scope.array(["a"], ["b"]) { _, _ throws(Path.String.Error<Path.Error>) in throw .body(.empty) }
        }
    }
}
