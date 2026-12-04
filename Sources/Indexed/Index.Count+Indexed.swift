public import Index
public import Ordinal
public import Tagged

@inlinable
public func ..< <Tag: ~Copyable & ~Escapable>(
    lhs: Index<Tag>,
    rhs: Index<Tag>.Count
) -> Indexed<Index<Tag>> {
    Indexed(lhs..<rhs.map { Ordinal::Ordinal($0) })
}
