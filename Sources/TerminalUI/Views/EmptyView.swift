import AttributeGraph

public struct EmptyView: PrimitiveView {

  public init() {}

  public static func makeView(
    view: some Attribute<Self>,
    inputs: ViewInputs
  ) -> ViewOutputs {
    ViewOutputs(
      preferenceValues: inputs.graph.constant(.empty),
      layoutProxies: inputs.graph.constant([]),
      displayList: inputs.graph.constant(.empty)
    )
  }
}
