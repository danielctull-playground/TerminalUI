import AttributeGraph
import Testing

extension GraphTests {

  @Suite struct `func variable(_ value:)` {

    private let graph = Graph()

    @Test func `is ready to use`() {
      let value = graph.variable("-")
      #expect(graph[value] == "-")
    }

    @Test func `can be mutated`() {

      let value = graph.variable("-")
      #expect(graph[value] == "-")

      graph.setValue(of: value, to: "a")
      #expect(graph[value] == "a")

      graph.setValue(of: value, to: "b")
      #expect(graph[value] == "b")
    }

    @Test func `can be optional`() {

      let value = graph.variable(Optional<String>.none)
      #expect(graph[value] == nil)

      graph.setValue(of: value, to: "1")
      #expect(graph[value] == "1")

      graph.setValue(of: value, to: nil)
      #expect(graph[value] == nil)
    }
  }
}
