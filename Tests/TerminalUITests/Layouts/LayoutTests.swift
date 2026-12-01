import Synchronization
import TerminalUI
import TerminalUITesting
import Testing

@Suite("Layout")
struct LayoutTests {

  @Test(arguments: [(0,1), (1,0), (0,0)])
  func `zero-sized child is placed`(width: Int, height: Int) {

    let placed = Mutex(false)

    let layout = ClosureLayout { proposal, _ in
      proposal.replacingUnspecifiedDimensions()
    } place: { _, _, _ in
      placed.withLock { $0 = true }
    }

    let screen = TestScreen(width: 1, height: 1)

    screen.render {
      layout {
        Color.red.frame(width: width, height: height)
      }
    }

    #expect(placed.withLock(\.self) == true)
    #expect(screen.buffer.description == ".")
  }
}
