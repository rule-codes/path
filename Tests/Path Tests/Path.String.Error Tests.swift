import Path
import Testing

extension `Path Tests` {
    @Suite
    struct `String Error` {}
}

extension `Path Tests`.`String Error` {
    typealias Failure = Path.String.Error<Path.Error>

    @Test
    func `An error is either the body's or the conversion's`() {
        #expect(Failure.body(.empty).body == .empty)
        #expect(Failure.body(.empty).conversion == nil)
        #expect(Failure.conversion(.interiorNUL(index: 1)).conversion == .interiorNUL(index: 1))
        #expect(Failure.conversion(.interiorNUL(index: 1)).body == nil)
    }

    @Test
    func `Mapping changes the body's error and keeps the conversion's`() {
        #expect(Failure.body(.empty).map { _ in Path.Stem.Error.empty } == .body(.empty))
        #expect(Failure.conversion(.interiorNUL(index: 1)).map { _ in Path.Stem.Error.empty } == .conversion(.interiorNUL(index: 1)))
    }
}
