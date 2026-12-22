import Indexed_Test_Support
import Synchronization
import Testing

private final class Calls: Sendable {
    let count = Atomic<Int>(0)

    func next() -> Int {
        count.add(1, ordering: .sequentiallyConsistent).oldValue
    }

    var total: Int { count.load(ordering: .sequentiallyConsistent) }
}

private struct Serial: ~Copyable {
    let value: Int
}

enum `Indexed keeps its stated promises` {
    @Suite struct `Indexed values regenerate each element and refuse invalid bounds` {}
}

extension `Indexed keeps its stated promises`.`Indexed values regenerate each element and refuse invalid bounds` {

    @Test
    func `every access calls the transform again and nothing is cached`() {
        let calls = Calls()
        let vector = Indexed<Int>(count: 3) { _ in calls.next() }
        for _ in 0..<2 {
            _ = Array(vector)
            vector.forEach { _ in }
            _ = vector.first { _ in false }
            _ = vector.count(where: { _ in true })
            _ = vector.prefix.while { _ in true }
            _ = vector.drop.while { _ in false }
            var drained = vector
            drained.drain { _ in }
        }
        #expect(calls.total == 2 * 7 * 3)
    }

    @Test
    func `each visit of a noncopyable element produces a fresh value`() {
        let calls = Calls()
        let vector = Indexed<Serial>(count: 2) { _ in Serial(value: calls.next()) }
        var serials: [Int] = []
        vector.forEach { serials.append($0.value) }
        vector.forEach { serials.append($0.value) }
        #expect(serials == [0, 1, 2, 3])
    }

    @Test
    func `building from bounds fails exactly when the start is after the end`() throws(Indexed<Int>.Error) {
        #expect(throws: Indexed<Int>.Error.invalidBounds(start: 5, end: 3)) {
            try Indexed<Int>(start: 5, end: 3) { _ in 0 }
        }
        let equal = try Indexed<Int>(start: 3, end: 3) { _ in 0 }
        let ordered = try Indexed<Int>(start: 3, end: 5) { _ in 0 }
        #expect(equal.isEmpty)
        #expect(ordered.count == 2)
    }

    @Test
    func `building from a count starts at position zero`() {
        let vector = Indexed<Int>(count: 4) { _ in 0 }
        #expect(vector.start == .zero)
        #expect(vector.end == 4)
    }

    @Test
    func `an index up to a count runs to the count as an end position and yields the indices`() {
        enum Domain {}
        let indices = Index<Domain>(2)..<Index<Domain>.Count(5)
        let range = Indexed(Index<Domain>(2)..<Index<Domain>(5))
        #expect(indices.count == 3)
        #expect(Array(indices) == [Index<Domain>(2), Index<Domain>(3), Index<Domain>(4)])
        #expect(Array(range) == Array(indices))
    }

    @Test(.timeLimit(.minutes(1)))
    func `an index past the end position given as a count traps`() async {
        await #expect(processExitsWith: .failure) {
            enum Domain {}
            _ = Index<Domain>(6)..<Index<Domain>.Count(5)
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `an offset at the count traps`() async {
        await #expect(processExitsWith: .failure) {
            enum Domain {}
            let vector = Indexed(Index<Domain>(0)..<Index<Domain>(3))
            _ = vector[.init(exactly: 3)]
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `a negative offset traps`() async {
        await #expect(processExitsWith: .failure) {
            enum Domain {}
            let vector = Indexed(Index<Domain>(0)..<Index<Domain>(3))
            _ = vector[.init(exactly: -1)]
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func `a reversed offset at the count traps`() async {
        await #expect(processExitsWith: .failure) {
            enum Domain {}
            let vector = Indexed(Index<Domain>(0)..<Index<Domain>(3))
            _ = vector.reversed()[.init(exactly: 3)]
        }
    }

    @Test
    func `raw pointer overloads read an index as a byte offset and a count as a byte count`() {
        enum Domain {}
        let buffer = unsafe UnsafeMutableRawBufferPointer.allocate(
            count: Index<Domain>.Count(8),
            alignment: Index<Domain>.Count(8)
        )
        defer { unsafe buffer.deallocate() }
        let base = buffer.baseAddress!
        unsafe buffer[Index<Domain>(3)] = 42
        let view = unsafe UnsafeRawBufferPointer(start: UnsafeRawPointer(base), count: Index<Domain>.Count(4))
        let window = unsafe UnsafeMutableRawBufferPointer(start: base, count: Index<Domain>.Count(4))
        let byteCount = buffer.count
        let aligned = UInt(bitPattern: base) % 8 == 0
        let stored = unsafe buffer[3]
        let read = unsafe buffer[Index<Domain>(3)]
        let viewCount = view.count
        let viewed = unsafe view[Index<Domain>(3)]
        let windowCount = window.count
        let advanced = unsafe base.advanced(by: Index<Domain>(3)) == base + 3
        let readAdvanced = unsafe UnsafeRawPointer(base).advanced(by: Index<Domain>(2)) == UnsafeRawPointer(base) + 2
        #expect(byteCount == 8)
        #expect(aligned)
        #expect(stored == 42)
        #expect(read == 42)
        #expect(viewCount == 4)
        #expect(viewed == 42)
        #expect(windowCount == 4)
        #expect(advanced)
        #expect(readAdvanced)
    }

    @Test
    func `prefix.while stops at the first failing element and drop.while removes only the leading run`() {
        let values = [1, 1, 0, 1]
        let calls = Calls()
        let vector = Indexed<Int>(count: 4) { index in
            _ = calls.next()
            return values[Int(bitPattern: index)]
        }
        let taken = vector.prefix.while { $0 == 1 }
        let evaluated = calls.total
        let dropped = vector.drop.while { $0 == 1 }
        let reversedTaken = vector.reversed().prefix.while { $0 == 1 }
        let reversedDropped = vector.reversed().drop.while { $0 == 1 }
        #expect(taken == [1, 1])
        #expect(evaluated == 3)
        #expect(dropped == [0, 1])
        #expect(reversedTaken == [1])
        #expect(reversedDropped == [0, 1, 1])
    }

    @Test
    func `forEach leaves the value unchanged and removeAll empties it without visiting an element`() {
        let calls = Calls()
        var vector = Indexed<Int>(count: 3) { _ in calls.next() }
        vector.forEach { _ in }
        #expect(vector.start == .zero)
        #expect(vector.count == 3)
        let visited = calls.total
        var reversed = vector.reversed()
        vector.removeAll()
        reversed.removeAll()
        #expect(calls.total == visited)
        #expect(vector.start == vector.end)
        #expect(vector.count == .zero)
        #expect(reversed.isEmpty)
        #expect(Array(vector).isEmpty)
        #expect(Array(reversed).isEmpty)
    }
}
