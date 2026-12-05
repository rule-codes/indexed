import Cardinal
import Indexed_Test_Support
import Ordinal
import Tagged
import Testing

@testable import Indexed

enum `Indexed values generate elements` {
    @Suite struct `Indexed values generate transformed elements within their bounds` {}
    @Suite struct `Indexed values preserve traversal behavior at empty and singleton bounds` {}
    @Suite struct `No indexed value performance cases are defined` {}
}

extension `Indexed values generate elements`.`Indexed values generate transformed elements within their bounds` {

    @Test
    func `init creates vector with correct bounds`() throws(Indexed<Int>.Overflow) {
        let vector: Indexed = try Indexed(0..<10) { $0 }
        #expect(vector.count == 10)
        #expect(!vector.isEmpty)
    }

    @Test
    func `count property returns correct value`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(5..<15) { $0 }
        #expect(vector.count == 10)
    }

    @Test
    func `isEmpty returns true for empty vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(5..<5) { $0 }
        #expect(vector.isEmpty)
    }

    @Test
    func `isEmpty returns false for non-empty vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<1) { $0 }
        #expect(!vector.isEmpty)
    }

    @Test
    func `transform applies correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 * 2 }
        var results: [Int] = []
        vector.forEach { results.append($0) }
        #expect(results == [0, 2, 4, 6, 8])
    }

    @Test
    func `makeIterator produces correct sequence`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<3) { $0 + 10 }
        var iterator: Indexed<Int>.Iterator = vector.makeIterator()
        #expect(iterator.next() == 10)
        #expect(iterator.next() == 11)
        #expect(iterator.next() == 12)
        #expect(iterator.next() == nil)
    }

    @Test
    func `reversed produces elements in reverse order`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        let reversed = vector.reversed()
        var results: [Int] = []
        reversed.forEach { results.append($0) }
        #expect(results == [4, 3, 2, 1, 0])
    }

    @Test
    func `first returns matching element`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 * 2 }
        let result = vector.first { $0 > 10 }
        #expect(result == 12)
    }

    @Test
    func `first returns nil when no match`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.first { $0 > 100 }
        #expect(result == nil)
    }

    @Test
    func `count(where:) returns correct count`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let evenCount = vector.count(where: { $0 % 2 == 0 })
        #expect(evenCount == 5)
    }

    @Test
    func `contains returns true when predicate matches`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        #expect(vector.contains { $0 == 7 })
    }

    @Test
    func `contains returns false when predicate doesn't match`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        #expect(!vector.contains { $0 == 100 })
    }
}

extension `Indexed values generate elements`.`Indexed values preserve traversal behavior at empty and singleton bounds` {

    @Test
    func `empty vector forEach does nothing`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        var count = 0
        vector.forEach { _ in count += 1 }
        #expect(count == 0)
    }

    @Test
    func `empty vector first returns nil`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        #expect(vector.first { _ in true } == nil)
    }

    @Test
    func `empty vector count(where:) returns zero`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        #expect(vector.count(where: { _ in true }) == 0)
    }

    @Test
    func `single element vector works correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<1) { $0 * 10 }
        #expect(vector.count == 1)
        #expect(vector.first { _ in true } == 0)

        var results: [Int] = []
        vector.forEach { results.append($0) }
        #expect(results == [0])
    }

    @Test
    func `large vector count is efficient (O(1))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<1_000_000) { $0 }
        #expect(vector.count == 1_000_000)
    }

    @Test
    func `negative transform values work`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { -$0 }
        var results: [Int] = []
        vector.forEach { results.append($0) }
        #expect(results == [0, -1, -2, -3, -4])
    }
}

enum `Reversed indexed values generate elements` {
    @Suite struct `Reversed indexed values visit matching elements from the end` {}
    @Suite struct `Reversed indexed values preserve empty and singleton traversal` {}
}

extension `Reversed indexed values generate elements`.`Reversed indexed values visit matching elements from the end` {

    @Test
    func `reversed count matches original`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()
        #expect(reversed.count == 10)
    }

    @Test
    func `reversed isEmpty matches original`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(5..<5) { $0 }
        let reversed = vector.reversed()
        #expect(reversed.isEmpty)
    }

    @Test
    func `reversed iterator produces correct order`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<3) { $0 }
        let reversed = vector.reversed()
        var iterator: Indexed<Int>.Reversed.Iterator = reversed.makeIterator()
        #expect(iterator.next() == 2)
        #expect(iterator.next() == 1)
        #expect(iterator.next() == 0)
        #expect(iterator.next() == nil)
    }

    @Test
    func `reversed first finds from end`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()
        let result = reversed.first { $0 < 5 }
        #expect(result == 4)
    }

    @Test
    func `reversed count(where:) works correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()
        #expect(reversed.count(where: { $0 % 2 == 0 }) == 5)
    }

}

extension `Reversed indexed values generate elements`.`Reversed indexed values preserve empty and singleton traversal` {

    @Test
    func `empty reversed vector works`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        let reversed = vector.reversed()
        #expect(reversed.isEmpty)
        #expect(reversed.first { _ in true } == nil)
    }

    @Test
    func `single element reversed works`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<1) { $0 * 5 }
        let reversed = vector.reversed()
        #expect(reversed.count == 1)
        var results: [Int] = []
        reversed.forEach { results.append($0) }
        #expect(results == [0])
    }
}

enum `Indexed iteration preserves bounds` {
    @Suite struct `Indexed iterators remain exhausted after visiting their complete extent` {}
    @Suite struct `Indexed search and count results agree with their predicates` {}
    @Suite struct `Draining indexed values empties forward and reversed traversal` {}
    @Suite struct `Forward and reversed indexed traversal preserve elements and matching counts` {}
    @Suite struct `Indexed iteration preserves transformed values across offset and numeric boundaries` {}
}

extension `Indexed iteration preserves bounds`.`Indexed iterators remain exhausted after visiting their complete extent` {

    @Test
    func `INVARIANT: Iterator returns nil forever after exhaustion`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<3) { $0 }
        var iterator: Indexed<Int>.Iterator = vector.makeIterator()

        _ = iterator.next()
        _ = iterator.next()
        _ = iterator.next()

        for _ in 0..<100 {
            #expect(iterator.next() == nil)
        }
    }

    @Test
    func `INVARIANT: Reversed iterator returns nil forever after exhaustion`()
        throws(Indexed<Int>.Overflow)
    {
        let vector = try Indexed(0..<3) { $0 }
        var iterator: Indexed<Int>.Reversed.Iterator = vector.reversed().makeIterator()

        _ = iterator.next()
        _ = iterator.next()
        _ = iterator.next()

        for _ in 0..<100 {
            #expect(iterator.next() == nil)
        }
    }

    @Test
    func `INVARIANT: Empty iterator returns nil immediately and forever`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        var iterator: Indexed<Int>.Iterator = vector.makeIterator()

        for _ in 0..<100 {
            #expect(iterator.next() == nil)
        }
    }

    @Test
    func `INVARIANT: Iterator count matches vector.count exactly`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 2, 10, 100, 1000] {
            let vector = try Indexed(0..<size) { $0 }
            var iterator: Indexed<Int>.Iterator = vector.makeIterator()
            var iteratedCount: Indexed<Int>.Index.Count = 0

            while iterator.next() != nil {
                iteratedCount += 1
            }

            #expect(
                iteratedCount == vector.count,
                "Size \(size): iterated \(iteratedCount) but count is \(vector.count)"
            )
        }
    }

    @Test
    func `INVARIANT: Reversed iterator count matches vector.count exactly`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 2, 10, 100, 1000] {
            let vector = try Indexed(0..<size) { $0 }
            var iterator: Indexed<Int>.Reversed.Iterator = vector.reversed().makeIterator()
            var iteratedCount: Indexed<Int>.Index.Count = 0

            while iterator.next() != nil {
                iteratedCount += 1
            }

            #expect(
                iteratedCount == vector.count,
                "Size \(size): reversed iterated \(iteratedCount) but count is \(vector.count)"
            )
        }
    }
}

extension `Indexed iteration preserves bounds`.`Indexed search and count results agree with their predicates` {

    @Test
    func `Indexed containment agrees with the existence of a first matching element`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 20] {
            let vector1 = try Indexed(0..<size) { $0 }
            let vector2 = try Indexed(0..<size) { $0 }

            let containsEven = vector1.contains { $0 % 2 == 0 }
            let firstEven = vector2.first { $0 % 2 == 0 }
            #expect(
                containsEven == (firstEven != nil),
                "Size \(size): contains(even) = \(containsEven), first != nil = \(firstEven != nil)"
            )

            let vector3 = try Indexed(0..<size) { $0 }
            let vector4 = try Indexed(0..<size) { $0 }
            let containsNegative = vector3.contains { $0 < 0 }
            let firstNegative = vector4.first { $0 < 0 }
            #expect(containsNegative == (firstNegative != nil))
        }
    }

    @Test
    func `Counting every indexed element agrees with the stored count`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 100] {
            let vector = try Indexed(0..<size) { $0 }
            let countWhere = vector.count(where: { _ in true })
            #expect(
                countWhere == vector.count,
                "Size \(size): count(where: true) = \(countWhere)"
            )
        }
    }

    @Test
    func `Counting with a false predicate returns zero for every indexed extent`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 100] {
            let vector = try Indexed(0..<size) { $0 }
            let countWhere = vector.count(where: { _ in false })
            #expect(
                countWhere == 0,
                "Size \(size): count(where: false) = \(countWhere)"
            )
        }
    }

    @Test
    func `INVARIANT: Transform is deterministic - same index gives same value`()
        throws(Indexed<Int>.Overflow)
    {
        let vector = try Indexed(0..<5) { i in
            i * 7 + 3
        }

        var results1: [Int] = []
        var results2: [Int] = []

        var iter1: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter1.next() { results1.append(v) }

        var iter2: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter2.next() { results2.append(v) }

        #expect(results1 == results2)
        #expect(results1 == [3, 10, 17, 24, 31])
    }
}

extension `Indexed iteration preserves bounds`.`Draining indexed values empties forward and reversed traversal` {

    @Test
    func `INVARIANT: drain empties the vector completely`() throws(Indexed<Int>.Overflow) {
        var vector = try Indexed(0..<10) { $0 }
        var drained: [Int] = []

        vector.drain { drained.append($0) }

        #expect(drained.count == 10)
        #expect(vector.isEmpty)
    }

    @Test
    func `INVARIANT: drain on empty vector does nothing`() throws(Indexed<Int>.Overflow) {
        var vector = try Indexed(0..<0) { $0 }
        var drainCount = 0

        vector.drain { _ in drainCount += 1 }

        #expect(drainCount == 0)
        #expect(vector.isEmpty)
    }

    @Test
    func `INVARIANT: double drain yields nothing second time`() throws(Indexed<Int>.Overflow) {
        var vector = try Indexed(0..<5) { $0 }
        var first: [Int] = []
        var second: [Int] = []

        vector.drain { first.append($0) }
        vector.drain { second.append($0) }

        #expect(first == [0, 1, 2, 3, 4])
        #expect(second == [])
    }

    @Test
    func `INVARIANT: reversed drain empties the vector completely`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        var reversed = vector.reversed()
        var drained: [Int] = []

        reversed.drain { drained.append($0) }

        #expect(drained == [9, 8, 7, 6, 5, 4, 3, 2, 1, 0])
        #expect(reversed.isEmpty)
    }
}

extension `Indexed iteration preserves bounds`.`Forward and reversed indexed traversal preserve elements and matching counts` {

    @Test
    func `INVARIANT: Forward + Reversed cover all elements exactly once`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 20] {
            var forward: [Int] = []
            var backward: [Int] = []

            let vector1 = try Indexed(0..<size) { $0 }
            vector1.forEach { forward.append($0) }

            let vector2 = try Indexed(0..<size) { $0 }
            let reversed = vector2.reversed()
            reversed.forEach { backward.append($0) }

            #expect(forward.count == size)
            #expect(backward.count == size)
            #expect(
                Set(forward) == Set(backward),
                "Forward and reversed should cover same elements"
            )
            #expect(
                forward == backward.reversed(),
                "Reversed should be exact reverse of forward"
            )
        }
    }

    @Test
    func `Forward and reversed indexed traversal count the same matching elements`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 20] {
            let vector1 = try Indexed(0..<size) { $0 }
            let vector2 = try Indexed(0..<size) { $0 }

            let forwardCount = vector1.count(where: { $0 % 2 == 0 })
            let backwardCount = vector2.reversed().count(where: { $0 % 2 == 0 })

            #expect(forwardCount == backwardCount)
        }
    }

}

extension `Indexed iteration preserves bounds`.`Indexed iteration preserves transformed values across offset and numeric boundaries` {

    @Test
    func `INVARIANT: Offset vectors work correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(100..<105) { $0 }
        var results: [Int] = []
        var iter: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter.next() { results.append(v) }

        #expect(results == [100, 101, 102, 103, 104])
        #expect(vector.count == 5)
    }

    @Test
    func `INVARIANT: Large offset vectors work correctly`() throws(Indexed<Int>.Overflow) {
        let start = 1_000_000
        let vector = try Indexed(start..<(start + 5)) { $0 }

        #expect(vector.count == 5)

        var iter: Indexed<Int>.Iterator = vector.makeIterator()
        #expect(iter.next() == 1_000_000)
        #expect(iter.next() == 1_000_001)
    }

    @Test
    func `Indexed transformations preserve representable values near Int max`() throws(Indexed<Int>.Overflow) {

        let vector = try Indexed(0..<5) { Int.max - 10 + $0 }
        var results: [Int] = []
        var iter: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter.next() { results.append(v) }

        #expect(results.count == 5)
        #expect(results[0] == Int.max - 10)
        #expect(results[4] == Int.max - 6)
    }

    @Test
    func `INVARIANT: Negative start vectors work`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(-5..<5) { $0 }
        #expect(vector.count == 10)

        var results: [Int] = []
        var iter: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter.next() { results.append(v) }

        #expect(results == [-5, -4, -3, -2, -1, 0, 1, 2, 3, 4])
    }

    @Test
    func `INVARIANT: Complex transform maintains invariants`() throws(Indexed<Int>.Overflow) {

        let vector = try Indexed(1..<6) { n in n * (n + 1) / 2 }

        var results: [Int] = []
        var iter: Indexed<Int>.Iterator = vector.makeIterator()
        while let v = iter.next() { results.append(v) }

        #expect(results == [1, 3, 6, 10, 15])
        #expect(vector.count == 5)
    }

    @Test
    func `INVARIANT: first returns first matching, not any matching`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<100) { $0 }
        let result = vector.first { $0 > 50 }
        #expect(result == 51, "first should return 51, not any value > 50")
    }

    @Test
    func `INVARIANT: reversed first returns last matching from original`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<100) { $0 }
        let reversed = vector.reversed()
        let result = reversed.first { $0 < 50 }
        #expect(result == 49, "reversed first should return 49 (last element < 50)")
    }
}

enum `Indexed iteration handles repeated traversal` {
    @Suite struct `Repeated indexed traversals preserve counts and element order` {}
}

extension `Indexed iteration handles repeated traversal`.`Repeated indexed traversals preserve counts and element order` {

    @Test
    func `STRESS: Many small vectors maintain invariants`() throws(Indexed<Int>.Overflow) {
        for i in 0..<100 {
            let vector = try Indexed(i..<(i + 10)) { $0 * 2 }
            #expect(vector.count == 10)

            var sum = 0
            var iter: Indexed<Int>.Iterator = vector.makeIterator()
            while let v = iter.next() { sum += v }

            let expected = (i..<(i + 10)).map { $0 * 2 }.reduce(0, +)
            #expect(sum == expected, "Indexed starting at \(i): sum \(sum) != expected \(expected)")
        }
    }

}

enum `Indexed slicing preserves order` {
    @Suite struct `Indexed dropping removes the requested leading elements` {}
    @Suite struct `Indexed prefixes retain the requested leading elements` {}
    @Suite struct `Chained indexed slices preserve their computed bounds` {}
    @Suite struct `Reversed indexed slices select elements from the high end` {}
}

extension `Indexed slicing preserves order`.`Indexed dropping removes the requested leading elements` {

    @Test
    func `drop.first returns Indexed with adjusted start (O(1))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let dropped = vector.drop.first(3)

        #expect(dropped.count == 7)

        var results: [Int] = []
        let d = dropped
        d.forEach { results.append($0) }
        #expect(results == [3, 4, 5, 6, 7, 8, 9])
    }

    @Test
    func `drop.first with count >= size returns empty vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.drop.first(5).isEmpty)
        #expect(vector.drop.first(10).isEmpty)
    }

    @Test
    func `drop.first(0) returns equivalent vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        let dropped = vector.drop.first(0)
        #expect(dropped.count == 5)
    }

    @Test
    func `drop.while returns array (O(n))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.drop.while { $0 < 5 }
        #expect(result == [5, 6, 7, 8, 9])
    }

    @Test
    func `drop.while with always-true predicate returns empty array`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.drop.while { _ in true } == [])
    }

    @Test
    func `drop.while with always-false predicate returns all elements`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.drop.while { _ in false } == [0, 1, 2, 3, 4])
    }

    @Test
    func `Dropping indexed elements preserves the transformation of remaining elements`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 * 2 }
        let dropped = vector.drop.first(2)

        var results: [Int] = []
        let d = dropped
        d.forEach { results.append($0) }
        #expect(results == [4, 6, 8])
    }
}

extension `Indexed slicing preserves order`.`Indexed prefixes retain the requested leading elements` {

    @Test
    func `prefix.first returns Indexed with adjusted end (O(1))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let prefixed = vector.prefix.first(3)

        #expect(prefixed.count == 3)

        var results: [Int] = []
        let p = prefixed
        p.forEach { results.append($0) }
        #expect(results == [0, 1, 2])
    }

    @Test
    func `prefix.first with count >= size returns equivalent vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.prefix.first(5).count == 5)
        #expect(vector.prefix.first(10).count == 5)
    }

    @Test
    func `prefix.first(0) returns empty vector`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.prefix.first(0).isEmpty)
    }

    @Test
    func `prefix.while returns array (O(n))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.prefix.while { $0 < 5 }
        #expect(result == [0, 1, 2, 3, 4])
    }

    @Test
    func `prefix.while with always-true predicate returns all elements`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.prefix.while { _ in true } == [0, 1, 2, 3, 4])
    }

    @Test
    func `prefix.while with always-false predicate returns empty array`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 }
        #expect(vector.prefix.while { _ in false } == [])
    }

    @Test
    func `Taking an indexed prefix preserves the transformation of retained elements`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<5) { $0 * 2 }
        let prefixed = vector.prefix.first(3)

        var results: [Int] = []
        let p = prefixed
        p.forEach { results.append($0) }
        #expect(results == [0, 2, 4])
    }
}

extension `Indexed slicing preserves order`.`Chained indexed slices preserve their computed bounds` {

    @Test
    func `drop.first then prefix.first chains correctly (all O(1))`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.drop.first(2).prefix.first(3)

        #expect(result.count == 3)

        var results: [Int] = []
        let r = result
        r.forEach { results.append($0) }
        #expect(results == [2, 3, 4])
    }

    @Test
    func `prefix.first then drop.first chains correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.prefix.first(5).drop.first(2)

        #expect(result.count == 3)

        var results: [Int] = []
        let r = result
        r.forEach { results.append($0) }
        #expect(results == [2, 3, 4])
    }

    @Test
    func `multiple drop.first calls accumulate correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.drop.first(2).drop.first(3)

        #expect(result.count == 5)

        var results: [Int] = []
        let r = result
        r.forEach { results.append($0) }
        #expect(results == [5, 6, 7, 8, 9])
    }

    @Test
    func `multiple prefix.first calls take minimum`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let result = vector.prefix.first(7).prefix.first(3)

        #expect(result.count == 3)

        var results: [Int] = []
        let r = result
        r.forEach { results.append($0) }
        #expect(results == [0, 1, 2])
    }

    @Test
    func `complex chaining maintains correct bounds`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<20) { $0 }
        let result = vector
            .drop.first(5)
            .prefix.first(10)
            .drop.first(2)
            .prefix.first(5)

        #expect(result.count == 5)

        var results: [Int] = []
        let r = result
        r.forEach { results.append($0) }
        #expect(results == [7, 8, 9, 10, 11])
    }
}

extension `Indexed slicing preserves order`.`Reversed indexed slices select elements from the high end` {

    @Test
    func `reversed drop.first skips from high end`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()
        let dropped = reversed.drop.first(3)

        #expect(dropped.count == 7)

        var results: [Int] = []
        let d = dropped
        d.forEach { results.append($0) }
        #expect(results == [6, 5, 4, 3, 2, 1, 0])
    }

    @Test
    func `reversed prefix.first takes from high end`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()
        let prefixed = reversed.prefix.first(3)

        #expect(prefixed.count == 3)

        var results: [Int] = []
        let p = prefixed
        p.forEach { results.append($0) }
        #expect(results == [9, 8, 7])
    }

    @Test
    func `reversed drop.while works correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()

        let result = reversed.drop.while { $0 > 5 }
        #expect(result == [5, 4, 3, 2, 1, 0])
    }

    @Test
    func `reversed prefix.while works correctly`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }
        let reversed = vector.reversed()

        let result = reversed.prefix.while { $0 > 5 }
        #expect(result == [9, 8, 7, 6])
    }

    @Test
    func `Dropping and prefixing an empty reversed indexed value remain empty`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<0) { $0 }
        let reversed = vector.reversed()

        #expect(reversed.drop.first(5).isEmpty)
        #expect(reversed.prefix.first(5).isEmpty)
        #expect(reversed.drop.while { _ in true } == [])
        #expect(reversed.prefix.while { _ in true } == [])
    }
}

enum `Indexed slicing preserves bounds` {
    @Suite struct `Indexed slicing preserves transformations and order dependent bounds` {}
}

extension `Indexed slicing preserves bounds`.`Indexed slicing preserves transformations and order dependent bounds` {

    @Test
    func `INVARIANT: drop.first(n) + prefix.first(m) maintains correct total`()
        throws(Indexed<Int>.Overflow)
    {
        let sizes: [Indexed<UInt>.Index.Count] = [0, 1, 5, 20, 100]

        for size in sizes {
            let vector = Indexed(count: size)

            let dropCandidates: [Indexed<UInt>.Index.Count] = [0, 1, size, size + 5]

            for dropCount in dropCandidates {
                let afterDrop = vector.drop.first(dropCount)
                let remaining = size.subtract.saturating(dropCount)

                #expect(afterDrop.count == remaining)

                let prefixCandidates: [Indexed<UInt>.Index.Count] = [0, 1, remaining, remaining + 5]

                for prefixCount in prefixCandidates {
                    let afterPrefix = afterDrop.prefix.first(prefixCount)
                    let expected = Swift::min(prefixCount, remaining)
                    #expect(afterPrefix.count == expected)
                }
            }
        }
    }

    @Test
    func `INVARIANT: drop.first preserves transform`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 * 3 + 1 }
        let dropped = vector.drop.first(3)

        var results: [Int] = []
        let d = dropped
        d.forEach { results.append($0) }

        #expect(results == [10, 13, 16, 19, 22, 25, 28])
    }

    @Test
    func `INVARIANT: prefix.first preserves transform`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 * 3 + 1 }
        let prefixed = vector.prefix.first(4)

        var results: [Int] = []
        let p = prefixed
        p.forEach { results.append($0) }

        #expect(results == [1, 4, 7, 10])
    }

    @Test
    func `INVARIANT: drop(0) and prefix(count) are identity operations`() throws(Indexed<Int>.Overflow) {
        for size in [0, 1, 5, 20] {
            let vector = try Indexed(0..<size) { $0 }

            let afterDrop0 = vector.drop.first(0)
            #expect(afterDrop0.count == vector.count)

            let afterPrefixAll = vector.prefix.first(vector.count)
            #expect(afterPrefixAll.count == vector.count)

            let afterPrefixMore = vector.prefix.first(vector.count + Indexed<Int>.Index.Count(100))
            #expect(afterPrefixMore.count == vector.count)
        }
    }

    @Test
    func `INVARIANT: order of operations matters`() throws(Indexed<Int>.Overflow) {
        let vector = try Indexed(0..<10) { $0 }

        let dropThenPrefix = vector.drop.first(3).prefix.first(4)
        let prefixThenDrop = vector.prefix.first(4).drop.first(3)

        var dtp: [Int] = []
        let dtpVector = dropThenPrefix
        dtpVector.forEach { dtp.append($0) }

        var ptd: [Int] = []
        let ptdVector = prefixThenDrop
        ptdVector.forEach { ptd.append($0) }

        #expect(dtp == [3, 4, 5, 6])
        #expect(ptd == [3])
    }
}

enum `Indexed counts preserve cardinal distance` {
    @Suite struct `Indexed counts agree with extent distance before and after slicing` {}
    @Suite struct `Large indexed extents preserve unsigned counts and sliced bounds` {}
}

extension `Indexed counts preserve cardinal distance`.`Indexed counts agree with extent distance before and after slicing` {
    @Test(arguments: [
        (0, 0),
        (0, 1),
        (0, 100),
        (50, 150),
        (1000, 1000),
    ])
    func `INVARIANT: count equals cardinal distance between positions`(
        start: Indexed<UInt>.Index,
        end: Indexed<UInt>.Index
    ) throws(Indexed<UInt>.Error) {

        let cardinalDistance = start.position.distance.unchecked(to: end.position)

        let vector = try Indexed(start: start, end: end)

        #expect(vector.count == Indexed<UInt>.Index.Count(cardinalDistance))
    }

    @Test(arguments: [
        (0, 0),
        (0, 1),
        (0, 10),
        (5, 15),
        (100, 100),
        (100, 105),
    ])
    func `INVARIANT: count matches iteration count exactly`(
        start: Indexed<UInt>.Index,
        end: Indexed<UInt>.Index
    ) throws(Indexed<UInt>.Error) {
        let vector = try Indexed(start: start, end: end)

        var iterationCount: Indexed<UInt>.Index.Count = 0
        vector.forEach { _ in iterationCount += 1 }

        #expect(vector.count == iterationCount)
    }

    @Test
    func `Sliced indexed counts agree with the remaining extent distance`() {
        let vector: Indexed = Indexed(count: 100)

        let dropped = vector.drop.first(30)
        #expect(dropped.count == 70)

        let droppedDistance = dropped.start.position.distance.unchecked(to: dropped.end.position)
        #expect(dropped.count == Indexed<UInt>.Index.Count(droppedDistance))

        let prefixed = vector.prefix.first(40)
        #expect(prefixed.count == 40)

        let prefixedDistance = prefixed.start.position.distance.unchecked(to: prefixed.end.position)
        #expect(prefixed.count == Indexed<UInt>.Index.Count(prefixedDistance))
    }

    @Test
    func `INVARIANT: reversed vector preserves count`() {
        let vector: Indexed = Indexed(count: 100)
        let reversed = vector.reversed()

        #expect(reversed.count == vector.count)

        var forwardCount: UInt = 0
        vector.forEach { _ in forwardCount += 1 }

        var reversedCount: UInt = 0
        reversed.forEach { _ in reversedCount += 1 }

        #expect(forwardCount == reversedCount)
    }
}

extension `Indexed counts preserve cardinal distance`.`Large indexed extents preserve unsigned counts and sliced bounds` {

    @Test
    func `INVARIANT: vectors exceeding Int.max distance work`() {

        let intMax: Indexed<UInt>.Index.Count = Indexed<UInt>.Index.Count(UInt(Int.max))

        let vectorAtLimit: Indexed = Indexed(count: intMax)
        #expect(vectorAtLimit.count == intMax)

        let beyondIntMax = intMax + .one
        let vectorBeyond: Indexed = Indexed(count: beyondIntMax)
        #expect(vectorBeyond.count == beyondIntMax)

        let wellBeyond: Indexed<UInt>.Index.Count = intMax + Indexed<UInt>.Index.Count(1000)
        let vectorWellBeyond: Indexed = Indexed(count: wellBeyond)
        #expect(vectorWellBeyond.count == wellBeyond)
    }

    @Test
    func `INVARIANT: offset vectors with large distances work`() {
        let intMax = UInt(Int.max)
        let start: UInt = 1000
        let distance = intMax + 500
        let end = start + distance

        let vector = Indexed(start..<end) { $0 }

        #expect(vector.count == Indexed<UInt>.Index.Count(distance))

        let cardinalDistance = vector.start.position.distance.unchecked(to: vector.end.position)
        #expect(vector.count == Indexed<UInt>.Index.Count(cardinalDistance))
    }

    @Test
    func `INVARIANT: vectors near UInt.max work`() {
        let max = UInt.max

        let vectorNearMax = Indexed((max - 100)..<max) { $0 }
        #expect(vectorNearMax.count == Indexed<UInt>.Index.Count(100))

        let emptyNearMax = Indexed((max - 1)..<(max - 1)) { $0 }
        #expect(emptyNearMax.isEmpty)
        #expect(emptyNearMax.count == .zero)
    }

    @Test
    func `An indexed extent from zero to UInt max retains its full unsigned count`() {

        let vector = Indexed(0..<UInt.max) { $0 }

        #expect(vector.count == Indexed<UInt>.Index.Count(UInt.max))

        let distance = vector.start.position.distance.unchecked(to: vector.end.position)
        #expect(distance.rawValue == UInt.max)
    }

    @Test
    func `Indexed dropping and prefixing preserve counts near UInt max`() {
        let max = UInt.max
        let vector = Indexed((max - 50)..<max) { $0 }

        let dropped = vector.drop.first(20)
        #expect(dropped.count == 30)

        let prefixed = vector.prefix.first(15)
        #expect(prefixed.count == 15)
    }
}

extension `Indexed values generate elements`.`Indexed values generate transformed elements within their bounds` {
    @Test
    func `index vector offsets respect forward and reversed bounds`() {
        enum Domain {}
        let start = Tagged<Domain, Ordinal>(2)
        let end = Tagged<Domain, Ordinal>(5)
        let vector = Indexed(start..<end)
        #expect(vector[.init(exactly: 0)] == start)
        #expect(vector[.init(exactly: 2)] == Tagged<Domain, Ordinal>(4))
        #expect(vector.reversed()[.init(exactly: 0)] == Tagged<Domain, Ordinal>(4))
        #expect(vector.reversed()[.init(exactly: 2)] == start)
    }
}
