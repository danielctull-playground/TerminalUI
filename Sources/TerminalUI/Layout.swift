
public protocol Layout {

  typealias Subviews = LayoutSubviews

  associatedtype Cache = Void

  func makeCache(
    subviews: Subviews
  ) -> Cache

  func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout Cache
  ) -> Size

  func placeSubviews(
    in bounds: Rect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout Cache
  )
}

extension Layout {

  public func callAsFunction(
    @ViewBuilder _ content: () -> some View
  ) -> some View {
    LayoutView(layout: self, content: content())
  }
}

extension Layout where Cache == () {
  func makeCache(subviews: Subviews) -> Cache { () }
}

// MARK: - LayoutSubviews

public struct LayoutSubviews {
  fileprivate let raw: [LayoutSubview]
}

extension LayoutSubviews: RandomAccessCollection {
  public typealias Index = Int
  public var startIndex: Index { raw.startIndex }
  public var endIndex: Index { raw.endIndex }
  public func index(after i: Int) -> Int { raw.index(after: i) }
  public func index(before i: Int) -> Int { raw.index(before: i) }
  public subscript(position: Index) -> LayoutSubview { raw[position] }
}

// MARK: - LayoutSubview

public struct LayoutSubview {

  private let _sizeThatFits: (ProposedViewSize) -> Size
  private let _place: (Position, ProposedViewSize) -> Void
  private let values: LayoutValues

  fileprivate init(
    sizeThatFits: @escaping (ProposedViewSize) -> Size,
    place: @escaping (Position, ProposedViewSize) -> Void
  ) {
    _sizeThatFits = sizeThatFits
    _place = place
    values = LayoutValues { _ in nil }
  }

  public func sizeThatFits(_ proposal: ProposedViewSize) -> Size {
    _sizeThatFits(proposal)
  }

  public func place(
    at position: Position,
    proposal: ProposedViewSize
  ) {
    _place(position, proposal)
  }
}

// MARK: - LayoutValueKey

public protocol LayoutValueKey {
  associatedtype Value
  static var defaultValue: Value { get }
}

extension View {

//  public func layoutValue<Key: LayoutValueKey>(
//    key: Key.Type,
//    value: Key.Value
//  ) -> some View {
//
//  }
}

extension LayoutSubview {

  public subscript<Key: LayoutValueKey>(key: Key.Type) -> Key.Value {
    values.values(key) as? Key.Value ?? key.defaultValue
  }
}

private struct LayoutValues {
  var values: (any LayoutValueKey.Type) -> Any?
}

// MARK: - LayoutView

private struct LayoutView<Content: View, Layout: TerminalUI.Layout>: View {

  private let layout: Layout
  private let content: Content

  init(layout: Layout, content: Content) {
    self.layout = layout
    self.content = content
  }

  var body: some View {
    fatalError("Body should never be called.")
  }

  static func makeView(inputs: ViewInputs<Self>) -> ViewOutputs {
    ViewOutputs(
      preferenceValues: inputs.graph.attribute("[\(Layout.self)] preference values") {
        Content.makeView(inputs: inputs.mapNode(\.content)).preferenceValues
      },
      displayItems: inputs.graph.attribute("[\(Layout.self)] display items") {
        let content = Content.makeView(inputs: inputs.mapNode(\.content)).displayItems

        let subviews = LayoutSubviews(raw: content.map { item in
          LayoutSubview(sizeThatFits: item.size) { position, proposal in
            item.render(in: Rect(
              origin: position,
              size: item.size(for: proposal)
            ))
          }
        })

        let layout = inputs.node.layout
        var cache = layout.makeCache(subviews: subviews)

        let item = DisplayItem { proposal in
          layout.sizeThatFits(
            proposal: proposal,
            subviews: subviews,
            cache: &cache)
        } render: { bounds in
          layout.placeSubviews(
            in: bounds,
            proposal: ProposedViewSize(bounds.size),
            subviews: subviews,
            cache: &cache)
        }

        return [item]
      }
    )
  }
}
