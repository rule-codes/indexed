public import Index
public import Ordinal

extension Swift::UnsafeMutableRawPointer {

    @inlinable
    public func advanced<Tag: ~Copyable & ~Escapable>(
        by index: Index::Index<Tag>
    ) -> Self {
        // WHY: this is the raw-pointer integration of a typed index: the pointer is the caller's, and the
        // index's position becomes its byte offset.
        unsafe self.advanced(by: Int(bitPattern: index))
    }
}
