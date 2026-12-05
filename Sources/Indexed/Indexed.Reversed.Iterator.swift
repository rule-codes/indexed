public import Ordinal
public import Tagged

extension Indexed.Reversed where Bound: ~Copyable {

    public struct Iterator: ~Copyable {
        @usableFromInline
        var current: Indexed<Bound>.Index

        @usableFromInline
        let start: Indexed<Bound>.Index

        @usableFromInline
        let transform: @Sendable (Indexed<Bound>.Index) -> Bound

        @usableFromInline
        var exhausted: Bool

        @inlinable
        package init(
            start: Indexed<Bound>.Index,
            end: Indexed<Bound>.Index,
            transform: @escaping @Sendable (Indexed<Bound>.Index) -> Bound
        ) {
            self.start = start
            self.transform = transform

            if start == end {
                self.current = start
                self.exhausted = true
            } else {

                do throws(Ordinal::Ordinal.Error) {
                    self.current = try end.predecessor.exact()
                    self.exhausted = false
                } catch {
                    self.current = start
                    self.exhausted = true
                }
            }
        }
    }
}

extension Indexed.Reversed.Iterator where Bound: ~Copyable {
    @inlinable
    public mutating func next() -> Bound? {
        guard !exhausted else { return nil }

        let result = transform(current)

        if current == start {
            exhausted = true
        } else {

            do throws(Ordinal::Ordinal.Error) {
                current = try current.predecessor.exact()
            } catch {
                exhausted = true
            }
        }

        return result
    }
}

extension Indexed.Reversed.Iterator: Swift::Sendable where Bound: Swift::Sendable {}

extension Indexed.Reversed.Iterator: Swift::Copyable where Bound: Swift::Copyable {}

extension Indexed.Reversed.Iterator: Swift::IteratorProtocol where Bound: Copyable {}
