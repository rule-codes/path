import Path
import Testing

@Suite
struct `Path.Resolution.Error Tests` {

    @Test(arguments: [
        (Path.Resolution.Error.notFound, "not found"),
        (.exists, "already exists"),
        (.isDirectory, "is a directory"),
        (.notDirectory, "not a directory"),
        (.notEmpty, "directory not empty"),
        (.loop, "too many symbolic links"),
        (.crossDevice, "cross-device link"),
        (.nameTooLong, "name too long"),
    ])
    func `Each failure is written in words`(error: Path.Resolution.Error, text: Swift.String) {
        #expect(error.description == text)
    }
}
