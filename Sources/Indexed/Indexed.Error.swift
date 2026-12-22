public import Index

extension Indexed where Bound: ~Copyable {

    public enum Error: Swift::Error, Hashable {

        case invalidBounds(start: Index, end: Index)
    }
}
