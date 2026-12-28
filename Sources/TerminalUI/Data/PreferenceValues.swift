import AttributeGraph

public protocol PreferenceKey {
  associatedtype Value
  static var defaultValue: Value { get }
  static func reduce(value: inout Value, nextValue: () -> Value)
}

// MARK: - PreferenceWriter

extension View {

  public func preference<Key: PreferenceKey>(
      key: Key.Type,
      value: Key.Value
  ) -> some View {
    PreferenceWriter(content: self, key: key, value: value)
  }
}

private struct PreferenceWriter<Content: View, Key: PreferenceKey>: PrimitiveView {

  let content: Content
  let key: Key.Type
  let value: Key.Value

  public static func makeView(
    view: some Attribute<Self>,
    inputs: ViewInputs
  ) -> ViewOutputs {

    let content = Content.makeView(
      view: inputs.graph.map(view) { $0.content },
      inputs: inputs
    )

    return ViewOutputs(
      preferenceValues: inputs.graph.rule { graph in
        graph[content.preferenceValues]
          .setting(graph[view].value, for: graph[view].key)
      },
      layoutProxies: content.layoutProxies,
      displayList: content.displayList
    )
  }
}

// MARK: - PreferenceReader

extension View {

  public func onPreferenceChange<Key: PreferenceKey>(
      _ key: Key.Type,
      perform action: @escaping (Key.Value) -> Void
  ) -> some View where Key.Value: Equatable {
    PreferenceReader(content: self, key: key, action: action)
  }
}

private struct PreferenceReader<
  Content: View,
  Key: PreferenceKey
>: PrimitiveView where Key.Value: Equatable {

  enum Observation {
    case uninitialized
    case value(Key.Value)
  }

  let content: Content
  let key: Key.Type
  let action: (Key.Value) -> Void

  public static func makeView(
    view: some Attribute<Self>,
    inputs: ViewInputs
  ) -> ViewOutputs {

    let observation = inputs.graph.variable(Observation.uninitialized)

    let content = Content.makeView(
      view: inputs.graph.map(view) { $0.content },
      inputs: inputs
    )

    return ViewOutputs(
      preferenceValues: inputs.graph.rule { graph in

        let preferenceValues = graph[content.preferenceValues]
        let new = preferenceValues[Key.self] ?? Key.defaultValue

        switch graph[observation] {
        case .uninitialized:
          graph.setValue(of: observation, to: .value(new))
          graph[view].action(new)

        case .value(let old) where old != new:
          graph.setValue(of: observation, to: .value(new))
          graph[view].action(new)

        case .value:
          break
        }

        return preferenceValues
      },
      layoutProxies: content.layoutProxies,
      displayList: content.displayList
    )
  }
}

// MARK: - Preference Values

struct PreferenceValues {
  private var values: (any PreferenceKey.Type) -> Any?
}

extension PreferenceValues {

  static var empty: PreferenceValues { PreferenceValues { _ in nil } }

  subscript<Key: PreferenceKey>(key: Key.Type) -> Key.Value? {
    values(key) as? Key.Value
  }

  fileprivate func setting<Key: PreferenceKey>(
    _ value: Key.Value,
    for key: Key.Type
  ) -> PreferenceValues {
    PreferenceValues { identifier in
      if identifier == key { return value }
      return values(identifier)
    }
  }
}

extension PreferenceValues {
  init(lhs: PreferenceValues, rhs: PreferenceValues) {
    // Calling on PreferenceKey will un-erase it and its generic Value.
    self.init { $0.value(lhs: lhs, rhs: rhs) }
  }
}

extension PreferenceKey {
  fileprivate static func value(
    lhs: PreferenceValues,
    rhs: PreferenceValues
  ) -> Value {
    switch (lhs[self], rhs[self]) {
    case (.none, .none): return defaultValue
    case (.none, .some(let rhs)): return rhs
    case (.some(let lhs), .none): return lhs
    case (.some(var lhs), .some(let rhs)):
      reduce(value: &lhs) { rhs }
      return lhs
    }
  }
}
