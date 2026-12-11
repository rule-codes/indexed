public import Cardinal
public import Index
public import Ordinal

extension Swift::UnsafeRawBufferPointer {

    @inlinable
    // swift-linter:disable:next unsafe pointer in public signature
    // REASON: the declaration is the pointer's own initializer; the pointer is its subject, and no span can name an address.
    public init<Tag: ~Copyable & ~Escapable>(
        start: UnsafeRawPointer?,
        count: Index::Index<Tag>.Count
    ) {
        unsafe self.init(start: start, count: Int(bitPattern: count))
    }

    @inlinable
    public subscript<Tag: ~Copyable & ~Escapable>(
        _ index: Index::Index<Tag>
    ) -> UInt8 {
        unsafe self[Int(bitPattern: index)]
    }
}
