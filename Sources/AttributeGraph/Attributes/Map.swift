
extension Graph {

  /// Adds an attribute whose value is transformed from the value of the given
  /// input attribute.
  package func map<each Input: Attribute, Output>(
    _ input: repeat each Input,
    transform: @escaping (repeat (each Input).Value) -> Output
  ) -> Map<Output> {
    Map(id: insertNode(body: MapBody(input: (repeat each input), transform: transform)))
  }
}

package struct Map<Value>: Attribute {
  package let id: AttributeID
}

/// An attribute body whose value is transformed from the value of the given
/// input attribute.
private struct MapBody<each Input: Attribute, Output>: AttributeBody {

  /// The attribute supplying the input value.
  let input: (repeat each Input)

  /// A transform from the input to the output value.
  let transform: (repeat (each Input).Value) -> Output

  func update(in graph: Graph) -> Output {
    transform(repeat graph[each input])
  }
}
