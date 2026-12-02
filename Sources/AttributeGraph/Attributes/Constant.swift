
extension Graph {

  /// Adds an attribute whose value never changes.
  ///
  /// - Parameter value: The value to insert.
  /// - Returns: The attribute handle to use for future access.
  package func constant<Value>(_ value: Value) -> Constant<Value> {
    Constant(id: insertNode(body: ConstantBody(value: value)))
  }
}

package struct Constant<Value>: Attribute {
  package let id: AttributeID
}

/// An attribute body whose value never changes.
private struct ConstantBody<Value>: AttributeBody {

  let value: Value

  func update(in graph: Graph) -> Value {
    value
  }
}
