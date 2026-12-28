import AttributeGraph

extension View {

  public func onChange<Value: Equatable>(
    of value: Value,
    initial: Bool = false,
    _ action: @escaping (Value, Value) -> Void
  ) -> some View {
    OnChange(
      content: self,
      value: value,
      initial: initial,
      action: action
    )
  }

  public func onChange<Value: Equatable>(
    of value: Value,
    initial: Bool = false,
    _ action: @escaping () -> Void
  ) -> some View {
    OnChange(
      content: self,
      value: value,
      initial: initial,
      action: { _, _ in action() }
    )
  }
}

private struct OnChange<Content: View, Value: Equatable>: PrimitiveView {

  let content: Content
  let value: Value
  let initial: Bool
  let action: (Value, Value) -> Void

  static func makeView(
    view: some Attribute<Self>,
    inputs: ViewInputs
  ) -> ViewOutputs {

    let view = inputs.graph.onChange(in: view, of: \.value, initial: \.initial) { view, old, new in
      view.action(old, new)
    }

    let content = Content.makeView(
      view: inputs.graph.map(view) { $0.content },
      inputs: inputs
    )

    return ViewOutputs(
      preferenceValues: content.preferenceValues,
      layoutProxies: content.layoutProxies,
      displayList: content.displayList
    )
  }
}
