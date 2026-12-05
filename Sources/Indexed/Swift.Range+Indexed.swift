public import Index
public import Ordinal
public import Tagged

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
