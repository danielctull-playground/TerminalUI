
extension Graph {

  /// Adds an attribute whose value is computed from other attributes.
  package func rule<Value>(
    _ update: @escaping (Graph) -> Value
  ) -> Rule<Value> {
    Rule(id: insertNode(body: RuleBody(compute: update)))
  }
}

package struct Rule<Value>: Attribute {
  package let id: AttributeID
}

/// An attribute body that computes its value from other attributes.
private struct RuleBody<Value>: AttributeBody {

  let compute: (Graph) -> Value

  func update(in graph: Graph) -> Value {
    compute(graph)
  }
}
