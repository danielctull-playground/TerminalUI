
extension Graph {

  /// Adds an attribute whose value never changes.
  ///
  /// - Parameter value: The value to insert.
  /// - Returns: The attribute handle to use for future access.
  package func constant<Value>(_ value: Value) -> Attribute<Value> {
    attribute(Constant(value: value))
  }
}

/// An attribute body whose value never changes.
private struct Constant<Value>: AttributeBody {

  let value: Value

  func update(in graph: Graph) -> Value {
    value
  }
}
