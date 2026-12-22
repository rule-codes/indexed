public import Ordinal
public import Tagged

extension Indexed.Reversed {

    public struct Prefix: ~Copyable {
        @usableFromInline
        var base: Indexed<Bound>.Reversed

        @inlinable
        package init(_ base: Indexed<Bound>.Reversed) {
            self.base = base
        }
    }
}

extension Indexed.Reversed.Prefix where Bound: Copyable {

    @inlinable
    public consuming func first(_ count: Indexed<Bound>.Index.Count) -> Indexed<Bound>.Reversed {
        let newStart = base.end.retreat.clamped(by: count, to: base.start)
        return Indexed<Bound>.Reversed(base, start: newStart, end: base.end)
    }

    @inlinable
    public consuming func `while`(_ predicate: (Bound) -> Bool) -> [Bound] {
        var result: [Bound] = []
        result.reserveCapacity(Int(clamping: base.count.underlying))
        guard !base.isEmpty else { return result }

        let initial: Indexed<Bound>.Index
        do throws(Ordinal::Ordinal.Error) {
            initial = try base.end.predecessor.exact()
        } catch {
            return result
        }
        var i = initial
        while i >= base.start {
            let element = base.transform(i)
            if !predicate(element) { break }
            result.append(element)
            if i == base.start { break }

            do throws(Ordinal::Ordinal.Error) {
                i = try i.predecessor.exact()
            } catch {
                break
            }
        }
        return result
    }
}

extension Indexed.Reversed where Bound: Copyable {

    @inlinable
    public var `prefix`: Prefix {
        Prefix(self)
    }
}

extension Indexed.Reversed.Prefix: Swift.Sendable where Bound: Swift.Sendable {}
