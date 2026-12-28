
extension Graph {

  /// Adds an attribute whose value is transformed from the value of the given
  /// input attribute.
  package func onChange<A, Value: Equatable>(
    in attribute: some Attribute<A>,
    of value: @escaping (A) -> Value,
    initial: @escaping (A) -> Bool,
    perform action: @escaping (A, Value, Value) -> Void
  ) -> some Attribute<A> {
    OnChange(id: insertNode(body: OnChangeBody(
      graph: self,
      attribute: attribute,
      value: value,
      initial: initial,
      action: action
    )))
  }
}

private struct OnChange<Value>: Attribute {
  let id: AttributeID
}

/// An attribute body whose value is transformed from the value of the given
/// input attribute.
private struct OnChangeBody<Attribute: AttributeGraph.Attribute, Value: Equatable>: AttributeBody {

  enum Observation {
    case uninitialized
    case value(Value)
  }

  /// The attribute supplying the input.
  let attribute: Attribute

  let value: (Attribute.Value) -> Value

  let initial: (Attribute.Value) -> Bool

  /// A transform from the input to the output value.
  let action: (Attribute.Value, Value, Value) -> Void

  let variable: Variable<Observation>

  init(
    graph: Graph,
    attribute: Attribute,
    value: @escaping (Attribute.Value) -> Value,
    initial: @escaping (Attribute.Value) -> Bool,
    action: @escaping (Attribute.Value, Value, Value) -> Void
  ) {
    self.attribute = attribute
    self.value = value
    self.initial = initial
    self.action = action
    self.variable = graph.variable(Observation.uninitialized)
  }

  func update(in graph: Graph) -> Attribute.Value {

    let attribute = graph[attribute]
    let new = value(attribute)

    switch graph[variable] {
    case .uninitialized:
      graph.setValue(of: variable, to: .value(new))
      if initial(attribute) { action(attribute, new, new) }

    case .value(let old) where old != new:
      graph.setValue(of: variable, to: .value(new))
      action(attribute, old, new)

    case .value:
      break
    }

    return attribute
  }
}
