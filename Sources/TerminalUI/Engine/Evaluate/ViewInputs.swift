import AttributeGraph

public struct ViewInputs {

  unowned let graph: Graph
  let environment: AnyAttribute<EnvironmentValues>
  let geometry: AnyAttribute<ViewGeometry>

  init(
    graph: Graph,
    environment: some Attribute<EnvironmentValues>,
    geometry: some Attribute<ViewGeometry>,
  ) {
    self.graph = graph
    self.environment = AnyAttribute(environment)
    self.geometry = AnyAttribute(geometry)
  }
}
