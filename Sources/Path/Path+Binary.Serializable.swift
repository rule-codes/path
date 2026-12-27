#if PATH_AVAILABLE && (os(macOS) || os(iOS) || os(tvOS) || os(watchOS) || os(visionOS) || os(Linux) || os(Android) || os(OpenBSD) || os(Windows) || os(WASI))

    public import Binary

    extension Path: Binary.Serializable {

        @inlinable
        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ path: borrowing Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            let units = path.content
            buffer.reserveCapacity(Int(clamping: UInt(buffer.count) + UInt(units.bytes.byteCount)))
            for index in units.indices {
                units[index].bytes(into: &buffer, endianness: .little)
            }
        }
    }

#endif
