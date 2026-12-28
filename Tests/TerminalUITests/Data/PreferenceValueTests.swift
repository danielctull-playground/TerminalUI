@testable import TerminalUI
import TerminalUITesting
import Testing

private struct A: PreferenceKey {
  static var defaultValue: String { "a" }
  static func reduce(value: inout String, nextValue: () -> String) {
    value.append(nextValue())
  }
}

private struct B: PreferenceKey {
  static var defaultValue: String { "b" }
  static func reduce(value: inout String, nextValue: () -> String) {
    value.append(nextValue())
  }
}

@Suite("Preference")
struct PreferenceTests {

  private let screen = TestScreen(width: 7, height: 1)

  @Test func `onPreferenceChange action triggers only when value is different`() {

    struct WindowSizeKey: PreferenceKey {
      static var defaultValue: WindowSize { .zero }
      static func reduce(value: inout WindowSize, nextValue: () -> WindowSize) {
        value = nextValue()
      }
    }

    struct TestView: View {
      @Environment(\.windowSize) var windowSize
      let action: (WindowSize) -> Void
      var body: some View {
        Text("x")
          .preference(key: WindowSizeKey.self, value: windowSize)
          .onPreferenceChange(WindowSizeKey.self, perform: action)
      }
    }

    var sizes: [WindowSize] = []
    let content = TestView { sizes.append($0) }
    let renderer = Renderer(screen: screen, content: content)

    let first = WindowSize(size: Size(width: 1, height: 1))
    let second = WindowSize(size: Size(width: 2, height: 2))

    renderer.render(event: first)
    #expect(sizes == [first])

    renderer.render(event: first)
    #expect(sizes == [first])

    renderer.render(event: second)
    #expect(sizes == [first, second])

    renderer.render(event: second)
    #expect(sizes == [first, second])

    renderer.render(event: first)
    #expect(sizes == [first, second, first])
  }

  @Suite struct `Reader` {

    private let screen = TestScreen(width: 7, height: 1)

    @Test func `defaultValue`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Text("x")
            .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == A.defaultValue)
    }
  }

  @Suite struct `Writer` {

    private let screen = TestScreen(width: 7, height: 1)

    @Test func `same preference`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Text("x")
            .preference(key: A.self, value: "new")
            .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == "new")
    }

    @Test func `incorrect order`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Text("x")
            .onPreferenceChange(A.self, perform: action)
            .preference(key: A.self, value: "new")
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == A.defaultValue)
    }

    @Test func `different preference`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Text("x")
            .preference(key: A.self, value: "new")
            .onPreferenceChange(B.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == "b")
    }
  }

  @Suite struct `Accumulated` {

    private let screen = TestScreen(width: 7, height: 1)

    @Test func `write neither`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Group {
            Text("x")
            Text("y")
          }
          .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == A.defaultValue)
    }

    @Test func `write lhs`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Group {
            Text("x")
              .preference(key: A.self, value: "lhs")
            Text("y")
          }
          .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == "lhs")
    }

    @Test func `write rhs`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Group {
            Text("x")
            Text("y")
              .preference(key: A.self, value: "rhs")
          }
          .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == "rhs")
    }

    @Test func `write both`() {

      struct TestView: View {
        let action: (String) -> Void
        var body: some View {
          Group {
            Text("x")
              .preference(key: A.self, value: "1")
            Text("y")
              .preference(key: A.self, value: "2")
          }
          .onPreferenceChange(A.self, perform: action)
        }
      }

      var output = ""

      screen.render {
        TestView { output = $0 }
      }

      #expect(output == "12")
    }

    @Test func `each sibling observes its own preference`() {

      var lhs = ""
      var rhs = ""

      screen.render {
        Group {
          Text("x")
            .preference(key: A.self, value: "lhs")
            .onPreferenceChange(A.self) { lhs = $0 }
          Text("y")
            .preference(key: B.self, value: "rhs")
            .onPreferenceChange(B.self) { rhs = $0 }
        }
      }

      #expect(lhs == "lhs")
      #expect(rhs == "rhs")
    }
  }
}
