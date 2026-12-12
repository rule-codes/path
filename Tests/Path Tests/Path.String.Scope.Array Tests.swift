import Path
import Testing

extension `Path Tests` {
    @Suite
    struct `String Scope Array` {}
}

extension `Path Tests`.`String Scope Array` {
    @Test
    func `Terminated array holds each string, terminated, and ends in nil`() throws {
        let strings = try unsafe Path.scope.array(["/bin/sh", "", "-c"]) { pointers in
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
}
