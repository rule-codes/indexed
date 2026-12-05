#if os(macOS)
    import Diagnostic_Test_Support
    import Foundation
    import Testing

    @Suite struct `Compiler Tests` {
        @Test(arguments: ["Count", "Start", "End", "Reversed count"])
        func `The compiler rejects direct assignment`(fixture: String) throws {
            let products = try Compiler.Products(holding: "Indexed", above: Bundle.module)
            let source = try #require(Bundle.module.resourceURL)
                .appendingPathComponent("Fixtures")
                .appendingPathComponent(fixture + ".swift")
            let run = try Compiler.run(
                [
                    "-typecheck", "-swift-version", "6",
                    "-enable-experimental-feature", "Lifetimes",
                    "-module-name", "Client",
                ] + products.search + [source.path],
                timeout: .seconds(60)
            )
            #expect(run.rejected, "\(run.output)")
            #expect(run.output.contains("cannot assign to property"))
            #expect(run.resolved, "\(run.output)")
        }
    }
#endif
