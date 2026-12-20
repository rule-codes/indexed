public import Cardinal
public import Index
public import Ordinal
public import Property
public import Tagged

public struct Indexed<Bound: ~Copyable> {

    @usableFromInline
    var _start: Index

    public let end: Index

    @usableFromInline
    var _count: Index.Count

    @usableFromInline
    let transform: @Sendable (Index) -> Bound

    @inlinable
    public init(
        count: Index.Count,
        transform: @escaping @Sendable (Index) -> Bound
    ) {
        self._start = .zero
        self.end = .zero + count
        self._count = count
        self.transform = transform
    }

    @inlinable
    public init(
        start: Index,
        end: Index,
        transform: @escaping @Sendable (Index) -> Bound
    ) throws(Self.Error) {
        guard start <= end else {
            throw .invalidBounds(start: start, end: end)
        }
        self._start = start
        self.end = end
        self._count = Index.Count(start.position.distance.unchecked(to: end.position))
        self.transform = transform
    }

    @usableFromInline
    package init(
        __unchecked: Void,
        start: Index,
        end: Index,
        transform: @escaping @Sendable (Index) -> Bound
    ) {
        self._start = start
        self.end = end
        self._count = Index.Count(start.position.distance.unchecked(to: end.position))
        self.transform = transform
    }
}

extension Indexed where Bound: ~Copyable {

    public typealias Index = Index::Index<Indexed<Bound>>
}

extension Indexed where Bound: ~Copyable {

    @inlinable
    package init(_ base: borrowing Self, start: Index, end: Index) {
        self.init(__unchecked: (), start: start, end: end, transform: base.transform)
    }
}

extension Indexed where Bound: ~Copyable {
    @inlinable
    public var start: Index { _start }

    @inlinable
    public var count: Index.Count {
        _read { yield _count }
    }

    @inlinable
    public var isEmpty: Bool { count == .zero }

    @inlinable
    public consuming func makeIterator() -> Iterator {
        Iterator(current: start, end: end, transform: transform)
    }

    @inlinable
    public consuming func reversed() -> Reversed {
        Reversed(start: start, end: end, count: count, transform: transform)
    }

    @inlinable
    package mutating func _borrowingForEach<E: Swift::Error>(
        _ body: (borrowing Bound) throws(E) -> Void
    ) throws(E) {
        var i = start
        while i < end {
            let bound = transform(i)
            try body(bound)

            i += .one
        }
    }

    @inlinable
    package mutating func _consumingDrain(_ body: (consuming Bound) -> Void) {
        var i = start
        while i < end {
            body(transform(i))

            i += .one
        }
        _clear()
    }

    @inlinable
    package borrowing func _makeSequenceIterator() -> Iterator {
        Iterator(current: start, end: end, transform: transform)
    }

    @inlinable
    package mutating func _clear() {
        _start = end
        _count = .zero
    }

    @inlinable
    public var forEach: Property<ForEach, Self> {
        Property(self)
    }

    @inlinable
    public var drain: Property<Drain, Self>.Inout {
        mutating _read {
            yield Property<Drain, Self>.Inout(&self)
        }
        mutating _modify {
            var accessor = Property<Drain, Self>.Inout(&self)
            yield &accessor
        }
    }
}

extension Indexed: Swift::Sendable where Bound: Swift::Sendable {}

extension Indexed: Swift::Sequence where Bound: Copyable {

    @inlinable
    public var underestimatedCount: Int { Int(clamping: count.underlying) }
}

extension Indexed {

    @inlinable
    public subscript<Tag: ~Copyable & ~Escapable>(offset: Index::Index<Tag>.Offset)
        -> Index::Index<Tag>
    where Bound == Index::Index<Tag> {
        let vectorOffset: Indexed<Bound>.Index.Offset = offset.retag()
        precondition(
            vectorOffset >= .zero && vectorOffset.difference.magnitude.value < count.underlying,
            "Offset out of bounds"
        )

        let position = start.advance.saturating(by: Indexed<Bound>.Index.Count(vectorOffset.difference.magnitude.value))
        return transform(position)
    }
}

extension Indexed where Bound: Copyable {

    @inlinable
    public func count(where predicate: (Bound) -> Bool) -> Index.Count {
        var count: Index.Count = .zero
        var iterator: Iterator = makeIterator()
        while let element = iterator.next() {
            if predicate(element) { count += .one }
        }
        return count
    }
}

extension Indexed where Bound: Copyable {

    @inlinable
    public mutating func removeAll() {
        _clear()
    }
}

extension Indexed {

    @inlinable
    public init<Tag: ~Copyable & ~Escapable>(
        _ range: Swift::Range<Index::Index<Tag>>
    ) where Bound == Index::Index<Tag> {
        let start: Indexed<Bound>.Index = range.lowerBound.retag()
        let end: Indexed<Bound>.Index = range.upperBound.retag()

        self.init(
            __unchecked: (),
            start: start,
            end: end,
            transform: { $0.retag() }
        )
    }
}
