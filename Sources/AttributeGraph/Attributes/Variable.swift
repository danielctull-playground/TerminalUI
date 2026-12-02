
extension Graph {

  /// Adds a source attribute whose value is supplied from outside the graph.
  ///
  /// This attribute is created with no value, it must be given one with
  /// ``setValue(of:to:)`` before it is read.
  package func variable<Value>(of type: Value.Type) -> Variable<Value> {
    Variable(id: attributeID(VariableBody<Value>()))
  }

  package func variable<Value>(_ value: Value) -> Variable<Value> {
    Variable(id: attributeID(value))
  }
}

package struct Variable<Value>: Attribute {
  package let id: AttributeID
}

/// An attribute body whose value is supplied from outside the graph rather
/// than computed.
private struct VariableBody<Value>: AttributeBody {

  func update(in graph: Graph) -> Value {
    fatalError("A variable attribute has no value until one is set.")
  }
}
