import Path
import String
import Testing

extension `Path Tests` {
    @Suite
    struct `String Scope` {}
}

extension `Path Tests`.`String Scope` {
    @Test
    func `Each string reaches the body in its place`() throws {
        #expect(try Path.scope("a") { $0.count } == 1)
        #expect(try Path.scope("a", "bb") { [$0.count, $1.count] } == [1, 2])
        #expect(try Path.scope("a", "bb", "ccc") { [$0.count, $1.count, $2.count] } == [1, 2, 3])
    }

    @Test
    func `An interior NUL is named by the string that holds it`() {
        #expect(throws: Path.String.Conversion.Error.interiorNUL(index: 2)) {
            try Path.scope("a", "b", "c\0") { _, _, _ in () }
        }
        #expect(throws: Path.String.Error<Path.Error>.conversion(.interiorNUL(index: 1))) {
            try Path.scope("a", "b\0") { (_: borrowing Path.Borrowed, _: borrowing Path.Borrowed) throws(Path.Error) in throw .empty }
        }
    }

    @Test
    func `An interior NUL is told apart from every body's error`() {
        #expect(throws: Path.String.Error<Path.Error>.conversion(.interiorNUL(index: 0))) {
            try Path.scope("a\0") { (_: borrowing Path.Borrowed) throws(Path.Error) in throw .empty }
        }
        #expect(throws: Path.String.Error<Path.Error>.conversion(.interiorNUL(index: 0))) {
            try Path.scope("a\0") { (_: borrowing Path.Borrowed) throws(Path.String.Error<Path.Error>) in throw .body(.empty) }
        }
        #expect(throws: Path.String.Error<Path.Error>.conversion(.interiorNUL(index: 2))) {
            try Path.scope("a", "b", "c\0") {
                (_: borrowing Path.Borrowed, _: borrowing Path.Borrowed, _: borrowing Path.Borrowed) throws(Path.Error) in throw .empty
            }
        }
    }

    @Test
    func `A body's error comes out as the body's`() {
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try Path.scope("a") { (_: borrowing Path.Borrowed) throws(Path.Error) in throw .empty }
        }
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try Path.scope("a", "b") { (_: borrowing Path.Borrowed, _: borrowing Path.Borrowed) throws(Path.Error) in throw .empty }
        }
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try Path.scope("a", "b", "c") {
                (_: borrowing Path.Borrowed, _: borrowing Path.Borrowed, _: borrowing Path.Borrowed) throws(Path.Error) in throw .empty
            }
        }
    }

    @Test
    func `A scope inside a scope throws one error, not a wrapped one`() {
        #expect(throws: Path.String.Error<Path.Error>.body(.empty)) {
            try Path.scope("a") { (_: borrowing Path.Borrowed) throws(Path.String.Error<Path.Error>) in
                try Path.scope("b") { (_: borrowing Path.Borrowed) throws(Path.Error) in throw .empty }
            }
        }
    }
}
