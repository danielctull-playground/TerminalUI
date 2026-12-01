
extension Graph {

  /// Adds an attribute whose value is computed from other attributes.
  package func rule<Value>(
    _ update: @escaping (Graph) -> Value
  ) -> Attribute<Value> {
    attribute(Rule(compute: update))
  }
}

/// An attribute body that computes its value from other attributes.
private struct Rule<Value>: AttributeBody {

  let compute: (Graph) -> Value

  func update(in graph: Graph) -> Value {
    compute(graph)
  }
}
