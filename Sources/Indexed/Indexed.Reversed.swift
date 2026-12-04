public import Cardinal
public import Ordinal
public import Property
public import Tagged

extension Indexed where Bound: ~Copyable {

    public struct Reversed {
        @usableFromInline
        var start: Index

        @usableFromInline
        var end: Index

        @usableFromInline
        var _count: Index.Count

        @usableFromInline
        let transform: @Sendable (Index) -> Bound

        @usableFromInline
        init(
            start: Index,
            end: Index,
            count: Index.Count,
            transform: @escaping @Sendable (Index) -> Bound
        ) {
            self.start = start
            self.end = end
            self._count = count
            self.transform = transform
        }

        @usableFromInline
        init(
            __unchecked: Void,
            start: Index,
            end: Index,
            transform: @escaping @Sendable (Index) -> Bound
        ) {
            self.start = start
            self.end = end
            self._count = Index.Count(start.position.distance.unchecked(to: end.position))
            self.transform = transform
        }
    }
}

extension Indexed.Reversed where Bound: ~Copyable {

    /// The elements of `base` from `start` to `end`, which lie within `base`'s bounds with `start <= end`.
    @inlinable
    package init(_ base: borrowing Self, start: Indexed<Bound>.Index, end: Indexed<Bound>.Index) {
        self.init(__unchecked: (), start: start, end: end, transform: base.transform)
    }
}

extension Indexed.Reversed where Bound: ~Copyable {

    @inlinable
    public var count: Indexed<Bound>.Index.Count {
        _read { yield _count }
    }

    @inlinable
    public var isEmpty: Bool { count == .zero }

    @inlinable
    public consuming func makeIterator() -> Iterator {
        Iterator(start: start, end: end, transform: transform)
    }

    @inlinable
    package mutating func _borrowingForEach<E: Swift::Error>(
        _ body: (borrowing Bound) throws(E) -> Void
    ) throws(E) {
        guard !isEmpty else { return }

        let initial: Indexed<Bound>.Index
        do throws(Ordinal::Ordinal.Error) {
            initial = try end.predecessor.exact()
        } catch {
            return
        }
        var i = initial
        while i >= start {
            let bound = transform(i)
            try body(bound)
            if i == start { break }

            do throws(Ordinal::Ordinal.Error) {
                i = try i.predecessor.exact()
            } catch {
                break
            }
        }
    }

    @inlinable
    package mutating func _consumingDrain(_ body: (consuming Bound) -> Void) {
        guard !isEmpty else { return }

        let initial: Indexed<Bound>.Index
        do throws(Ordinal::Ordinal.Error) {
            initial = try end.predecessor.exact()
        } catch {
            return
        }
        var i = initial
        while i >= start {
            body(transform(i))
            if i == start { break }

            do throws(Ordinal::Ordinal.Error) {
                i = try i.predecessor.exact()
            } catch {
                break
            }
        }
        _clear()
    }

    @inlinable
    package borrowing func _makeSequenceIterator() -> Iterator {
        Iterator(start: start, end: end, transform: transform)
    }

    @inlinable
    package mutating func _clear() {
        start = end
        _count = .zero
    }

    @inlinable
    public var forEach: Property<Indexed<Bound>.ForEach, Self> {
        Property(self)
    }

    @inlinable
    public var drain: Property<Indexed<Bound>.Drain, Self>.Inout {
        mutating _read {
            yield Property<Indexed<Bound>.Drain, Self>.Inout(&self)
        }
        mutating _modify {
            var accessor = Property<Indexed<Bound>.Drain, Self>.Inout(&self)
            yield &accessor
        }
    }
}

extension Indexed.Reversed: Swift::Sendable where Bound: Swift::Sendable {}

extension Indexed.Reversed: Swift::Sequence where Bound: Copyable {

    @inlinable
    public var underestimatedCount: Int { Int(clamping: count.underlying) }
}

extension Indexed.Reversed {

    @inlinable
    public subscript<Tag: ~Copyable & ~Escapable>(offset: Index::Index<Tag>.Offset)
        -> Index::Index<Tag>
    where Bound == Index::Index<Tag> {
        let vectorOffset: Indexed<Bound>.Index.Offset = offset.retag()
        precondition(
            vectorOffset >= .zero && vectorOffset.difference.magnitude.value < count.underlying,
            "Offset out of bounds"
        )

        let position = end.predecessor.saturating().retreat.saturating(
            by: Indexed<Bound>.Index.Count(vectorOffset.difference.magnitude.value)
        )
        return transform(position)
    }
}

extension Indexed.Reversed where Bound: Copyable {

    @inlinable
    public func count(where predicate: (Bound) -> Bool) -> Indexed<Bound>.Index.Count {
        var count: Indexed<Bound>.Index.Count = .zero
        var iterator: Iterator = makeIterator()
        while let element = iterator.next() {
            if predicate(element) { count += .one }
        }
        return count
    }
}

extension Indexed.Reversed where Bound: Copyable {

    @inlinable
    public mutating func removeAll() {
        _clear()
    }
}
