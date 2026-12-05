public import Index
public import Ordinal
public import Tagged

extension Indexed where Bound: ~Copyable {

    public struct Iterator: ~Copyable {
        @usableFromInline
        var current: Index

        @usableFromInline
        let end: Index

        @usableFromInline
        let transform: @Sendable (Index) -> Bound

        @inlinable
        package init(current: Index, end: Index, transform: @escaping @Sendable (Index) -> Bound) {
            self.current = current
            self.end = end
            self.transform = transform
        }
    }
}

extension Indexed.Iterator where Bound: ~Copyable {
    @inlinable
    public mutating func next() -> Bound? {
        guard current < end else { return nil }
        let result = transform(current)

        current += .one
        return result
    }
}

extension Indexed.Iterator: Swift::Sendable where Bound: Swift::Sendable {}

extension Indexed.Iterator: Swift::Copyable where Bound: Swift::Copyable {}

extension Indexed.Iterator: Swift::IteratorProtocol where Bound: Copyable {}
