public import Property

extension Property.Inout where Base: ~Copyable {

    @inlinable
    public mutating func callAsFunction<Bound: ~Copyable>(
        _ body: (consuming Bound) -> Void
    ) where Tag == Indexed<Bound>.Drain, Base == Indexed<Bound> {
        Self.drain(base, body)
    }

    @inlinable
    public mutating func callAsFunction<Bound: ~Copyable>(
        _ body: (consuming Bound) -> Void
    ) where Tag == Indexed<Bound>.Drain, Base == Indexed<Bound>.Reversed {
        Self.drain(base, body)
    }

    @inlinable
    internal static func drain<Bound: ~Copyable>(
        _ reference: borrowing Ownership.Inout<Indexed<Bound>>,
        _ body: (consuming Bound) -> Void
    ) {
        reference.value._consumingDrain(body)
    }

    @inlinable
    internal static func drain<Bound: ~Copyable>(
        _ reference: borrowing Ownership.Inout<Indexed<Bound>.Reversed>,
        _ body: (consuming Bound) -> Void
    ) {
        reference.value._consumingDrain(body)
    }
}
