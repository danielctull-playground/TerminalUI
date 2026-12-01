
extension Graph {

  /// Adds a source attribute whose value is supplied from outside the graph.
  ///
  /// This attribute is created with no value, it must be given one with
  /// ``setValue(of:to:)`` before it is read.
  package func external<Value>(of type: Value.Type) -> External<Value> {
    External(id: attributeID(ExternalBody<Value>()))
  }
}

package struct External<Value>: Attribute {
  package let id: AttributeID
}

/// An attribute body whose value is supplied from outside the graph rather
/// than computed.
///
/// It holds no value of its own: an external begins empty and is given one with
/// ``Graph/setValue(of:to:)``. Reading an external before any value is set is a
/// programming error.
private struct ExternalBody<Value>: AttributeBody {

  func update(in graph: Graph) -> Value {
    fatalError("An external attribute has no value until one is set.")
  }
}
