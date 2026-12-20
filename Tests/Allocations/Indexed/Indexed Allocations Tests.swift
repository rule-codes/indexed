#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Indexed
    import Testing

    extension Allocations {
        typealias IndexedInts = Indexed<Swift.Int>
        typealias IndexedIndices = Indexed<Index<Swift.Int>>

        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedCount: IndexedInts.Index.Count = 4
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedTwo: IndexedInts.Index.Count = 2
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedStart: IndexedInts.Index = 1
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedEnd: IndexedInts.Index = 3
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedValue: IndexedInts = Indexed(count: 4) { _ in 1 }
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedLower: Index<Swift.Int> = 1
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedUpper: Index<Swift.Int> = 3
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedByteCount: Index<Swift.Int>.Count = 8
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedOffset: Index<Swift.Int>.Offset = .zero
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedIndices = IndexedIndices(Self.indexedLower..<Self.indexedUpper)
        // SAFETY: set once at first use and never mutated.
        nonisolated(unsafe) static let indexedBytes: UnsafeMutableRawBufferPointer = unsafe .allocate(byteCount: 8, alignment: 8)
        @Test
        func `Indexed.init(count:transform:) makes no allocation`() {
            Self.record("Indexed.init(count:transform:)", expected: 0) {
                Benchmark.consume(IndexedInts(count: Self.indexedCount) { _ in 1 })
            }
        }

        @Test
        func `Indexed.init(start:end:transform:) makes no allocation`() {
            Self.record("Indexed.init(start:end:transform:)", expected: 0) {
                do throws(IndexedInts.Error) {
                    Benchmark.consume(try IndexedInts(start: Self.indexedStart, end: Self.indexedEnd) { _ in 1 })
                } catch {
                }
            }
        }

        @Test
        func `Indexed.init(_:) makes no allocation`() {
            Self.record("Indexed.init(_:)", expected: 0) {
                Benchmark.consume(IndexedIndices(Self.indexedLower..<Self.indexedUpper))
            }
        }

        @Test
        func `..<(_:_:) makes no allocation`() {
            Self.record("..<(_:_:)", expected: 0) {
                Benchmark.consume(Self.indexedLower..<Self.indexedByteCount)
            }
        }

        @Test
        func `Indexed.start makes no allocation`() {
            Self.record("Indexed.start", expected: 0) { Benchmark.consume(Self.indexedValue.start) }
        }

        @Test
        func `Indexed.count makes no allocation`() {
            Self.record("Indexed.count", expected: 0) { Benchmark.consume(Self.indexedValue.count) }
        }

        @Test
        func `Indexed.isEmpty makes no allocation`() {
            Self.record("Indexed.isEmpty", expected: 0) { Benchmark.consume(Self.indexedValue.isEmpty) }
        }

        @Test
        func `Indexed.underestimatedCount makes no allocation`() {
            Self.record("Indexed.underestimatedCount", expected: 0) {
                Benchmark.consume(Self.indexedValue.underestimatedCount)
            }
        }

        @Test
        func `Indexed.count(where:) makes no allocation`() {
            Self.record("Indexed.count(where:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.count { $0 > 0 })
            }
        }

        @Test
        func `Indexed.makeIterator() makes no allocation`() {
            Self.record("Indexed.makeIterator()", expected: 0) {
                Benchmark.consume(Self.indexedValue.makeIterator())
            }
        }

        @Test
        func `Indexed.Iterator.next() makes no allocation`() {
            Self.record("Indexed.Iterator.next()", expected: 0) {
                var iterator = Self.indexedValue.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Indexed.reversed() makes no allocation`() {
            Self.record("Indexed.reversed()", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed())
            }
        }

        @Test
        func `Indexed.removeAll() makes no allocation`() {
            Self.record("Indexed.removeAll()", expected: 0) {
                var value = Self.indexedValue
                value.removeAll()
                Benchmark.consume(value)
            }
        }

        @Test
        func `Indexed.subscript(_:) makes no allocation`() {
            Self.record("Indexed.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.indexedIndices[Self.indexedOffset])
            }
        }

        @Test
        func `Indexed.forEach makes no allocation`() {
            Self.record("Indexed.forEach", expected: 0) {
                Benchmark.consume(Self.indexedValue.forEach)
            }
        }

        @Test
        func `Indexed.drain makes no allocation`() {
            Self.record("Indexed.drain", expected: 0) {
                var value = Self.indexedValue
                value.drain { Benchmark.consume($0) }
                Benchmark.consume(value)
            }
        }

        @Test
        func `Indexed.prefix makes no allocation`() {
            Self.record("Indexed.`prefix`", expected: 0) {
                Benchmark.consume(Self.indexedValue.prefix)
            }
        }

        @Test
        func `Indexed.drop makes no allocation`() {
            Self.record("Indexed.drop", expected: 0) {
                Benchmark.consume(Self.indexedValue.drop)
            }
        }

        @Test
        func `Indexed.Prefix.first(_:) makes no allocation`() {
            Self.record("Indexed.Prefix.first(_:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.prefix.first(Self.indexedTwo))
            }
        }

        @Test
        func `Indexed.Drop.first(_:) makes no allocation`() {
            Self.record("Indexed.Drop.first(_:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.drop.first(Self.indexedTwo))
            }
        }

        // CEILING: The result is an array of the elements taken: one allocation.
        @Test
        func `Indexed.Prefix.while(_:) makes one allocation`() {
            Self.record("Indexed.Prefix.`while`(_:)", expected: 1) {
                Benchmark.consume(Self.indexedValue.prefix.while { $0 > 0 })
            }
        }

        // CEILING: The result is an array of the elements kept: one allocation.
        @Test
        func `Indexed.Drop.while(_:) makes one allocation`() {
            Self.record("Indexed.Drop.`while`(_:)", expected: 1) {
                Benchmark.consume(Self.indexedValue.drop.while { $0 > 1 })
            }
        }
        @Test
        func `Indexed.Reversed.count makes no allocation`() {
            Self.record("Indexed.Reversed.count", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().count)
            }
        }

        @Test
        func `Indexed.Reversed.isEmpty makes no allocation`() {
            Self.record("Indexed.Reversed.isEmpty", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().isEmpty)
            }
        }

        @Test
        func `Indexed.Reversed.underestimatedCount makes no allocation`() {
            Self.record("Indexed.Reversed.underestimatedCount", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().underestimatedCount)
            }
        }

        @Test
        func `Indexed.Reversed.count(where:) makes no allocation`() {
            Self.record("Indexed.Reversed.count(where:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().count { $0 > 0 })
            }
        }

        @Test
        func `Indexed.Reversed.makeIterator() makes no allocation`() {
            Self.record("Indexed.Reversed.makeIterator()", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().makeIterator())
            }
        }

        @Test
        func `Indexed.Reversed.Iterator.next() makes no allocation`() {
            Self.record("Indexed.Reversed.Iterator.next()", expected: 0) {
                var iterator = Self.indexedValue.reversed().makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `Indexed.Reversed.removeAll() makes no allocation`() {
            Self.record("Indexed.Reversed.removeAll()", expected: 0) {
                var value = Self.indexedValue.reversed()
                value.removeAll()
                Benchmark.consume(value)
            }
        }

        @Test
        func `Indexed.Reversed.subscript(_:) makes no allocation`() {
            Self.record("Indexed.Reversed.subscript(_:)", expected: 0) {
                Benchmark.consume(Self.indexedIndices.reversed()[Self.indexedOffset])
            }
        }

        @Test
        func `Indexed.Reversed.forEach makes no allocation`() {
            Self.record("Indexed.Reversed.forEach", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().forEach)
            }
        }

        @Test
        func `Indexed.Reversed.drain makes no allocation`() {
            Self.record("Indexed.Reversed.drain", expected: 0) {
                var value = Self.indexedValue.reversed()
                value.drain { Benchmark.consume($0) }
                Benchmark.consume(value)
            }
        }

        @Test
        func `Indexed.Reversed.prefix makes no allocation`() {
            Self.record("Indexed.Reversed.`prefix`", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().prefix)
            }
        }

        @Test
        func `Indexed.Reversed.drop makes no allocation`() {
            Self.record("Indexed.Reversed.drop", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().drop)
            }
        }

        @Test
        func `Indexed.Reversed.Prefix.first(_:) makes no allocation`() {
            Self.record("Indexed.Reversed.Prefix.first(_:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().prefix.first(Self.indexedTwo))
            }
        }

        @Test
        func `Indexed.Reversed.Drop.first(_:) makes no allocation`() {
            Self.record("Indexed.Reversed.Drop.first(_:)", expected: 0) {
                Benchmark.consume(Self.indexedValue.reversed().drop.first(Self.indexedTwo))
            }
        }

        // CEILING: The result is an array of the elements taken: one allocation.
        @Test
        func `Indexed.Reversed.Prefix.while(_:) makes one allocation`() {
            Self.record("Indexed.Reversed.Prefix.`while`(_:)", expected: 1) {
                Benchmark.consume(Self.indexedValue.reversed().prefix.while { $0 > 0 })
            }
        }

        // CEILING: The result is an array of the elements kept: one allocation.
        @Test
        func `Indexed.Reversed.Drop.while(_:) makes one allocation`() {
            Self.record("Indexed.Reversed.Drop.`while`(_:)", expected: 1) {
                Benchmark.consume(Self.indexedValue.reversed().drop.while { $0 > 1 })
            }
        }
        @Test
        func `Property.callAsFunction(_:) of Indexed makes no allocation`() {
            Self.record("Property.callAsFunction(_: (borrowing Bound) throws(E) -> Void)", expected: 0) {
                Self.indexedValue.forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.callAsFunction(_:) of Indexed.Reversed makes no allocation`() {
            Self.record("Property.callAsFunction(_: (borrowing Bound) throws(E) -> Void)", expected: 0) {
                Self.indexedValue.reversed().forEach { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.borrowing(_:) of Indexed makes no allocation`() {
            Self.record("Property.borrowing(_: (borrowing Bound) throws(E) -> Void)", expected: 0) {
                Self.indexedValue.forEach.borrowing { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.borrowing(_:) of Indexed.Reversed makes no allocation`() {
            Self.record("Property.borrowing(_: (borrowing Bound) throws(E) -> Void)", expected: 0) {
                Self.indexedValue.reversed().forEach.borrowing { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.Inout.callAsFunction(_:) of Indexed makes no allocation`() {
            Self.record("Property.Inout.callAsFunction(_: (consuming Bound) -> Void)", expected: 0) {
                var value = Self.indexedValue
                value.drain { Benchmark.consume($0) }
            }
        }

        @Test
        func `Property.Inout.callAsFunction(_:) of Indexed.Reversed makes no allocation`() {
            Self.record("Property.Inout.callAsFunction(_: (consuming Bound) -> Void)", expected: 0) {
                var value = Self.indexedValue.reversed()
                value.drain { Benchmark.consume($0) }
            }
        }
        @Test
        func `UnsafeRawBufferPointer.init(start:count:) makes no allocation`() {
            Self.record("Swift::UnsafeRawBufferPointer.init(start:count:)", expected: 0) {
                Benchmark.consume(unsafe UnsafeRawBufferPointer(start: Self.indexedBytes.baseAddress, count: Self.indexedByteCount))
            }
        }

        @Test
        func `UnsafeMutableRawBufferPointer.init(start:count:) makes no allocation`() {
            Self.record("Swift::UnsafeMutableRawBufferPointer.init(start:count:)", expected: 0) {
                Benchmark.consume(unsafe UnsafeMutableRawBufferPointer(start: Self.indexedBytes.baseAddress, count: Self.indexedByteCount))
            }
        }

        @Test
        func `UnsafeRawBufferPointer.subscript(_:) makes no allocation`() {
            Self.record("Swift::UnsafeRawBufferPointer.subscript(_:)", expected: 0) {
                Benchmark.consume(unsafe UnsafeRawBufferPointer(Self.indexedBytes)[Self.indexedLower])
            }
        }

        @Test
        func `UnsafeMutableRawBufferPointer.subscript(_:) makes no allocation`() {
            Self.record("Swift::UnsafeMutableRawBufferPointer.subscript(_:)", expected: 0) {
                unsafe Self.indexedBytes[Self.indexedLower] = 7
                Benchmark.consume(unsafe Self.indexedBytes[Self.indexedLower])
            }
        }

        // CEILING: It allocates the buffer it returns: one allocation, freed in the body.
        @Test
        func `UnsafeMutableRawBufferPointer.allocate(count:alignment:) makes one allocation`() {
            Self.record("Swift::UnsafeMutableRawBufferPointer.allocate(count:alignment:)", expected: 1) {
                let buffer = unsafe UnsafeMutableRawBufferPointer.allocate(count: Self.indexedByteCount, alignment: Self.indexedByteCount)
                Benchmark.consume(buffer.count)
                unsafe buffer.deallocate()
            }
        }

        @Test
        func `UnsafeRawPointer.advanced(by:) makes no allocation`() {
            Self.record("Swift::UnsafeRawPointer.advanced(by:)", expected: 0) {
                let base = unsafe UnsafeRawPointer(Self.indexedBytes.baseAddress!)
                Benchmark.consume(unsafe base.advanced(by: Self.indexedLower))
            }
        }

        @Test
        func `UnsafeMutableRawPointer.advanced(by:) makes no allocation`() {
            Self.record("Swift::UnsafeMutableRawPointer.advanced(by:)", expected: 0) {
                let base = unsafe Self.indexedBytes.baseAddress!
                Benchmark.consume(unsafe base.advanced(by: Self.indexedLower))
            }
        }
    }
#endif
