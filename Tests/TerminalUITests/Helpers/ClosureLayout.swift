import TerminalUI

public struct ClosureLayout: Layout {

  private let size: @Sendable (ProposedViewSize, Subviews) -> Size
  private let place: @Sendable (Rect, ProposedViewSize, Subviews) -> Void

  public init(
    size: @escaping @Sendable (ProposedViewSize, Subviews) -> Size,
    place: @escaping @Sendable (Rect, ProposedViewSize, Subviews) -> Void
  ) {
    self.size = size
    self.place = place
  }

  public func sizeThatFits(
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout Void
  ) -> Size {
    size(proposal, subviews)
  }

  public func placeSubviews(
    in bounds: Rect,
    proposal: ProposedViewSize,
    subviews: Subviews,
    cache: inout Void
  ) {
    place(bounds, proposal, subviews)
  }
}
