public import Index
public import Ordinal

extension Swift::UnsafeMutableRawPointer {

    @inlinable
    public func advanced<Tag: ~Copyable & ~Escapable>(
        by index: Index::Index<Tag>
    ) -> Self {
        // SAFETY: the pointer is the caller's; the index's position becomes its byte offset.
        unsafe self.advanced(by: Int(bitPattern: index))
    }
}
