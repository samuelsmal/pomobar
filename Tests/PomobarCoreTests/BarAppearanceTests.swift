import XCTest

@testable import PomobarCore

final class BarAppearanceTests: XCTestCase {
    private func running() -> PomodoroState {
        var s = PomodoroState()
        s.toggleRunning()
        return s
    }

    func testPausedIsGrey() {
        XCTAssertEqual(PomodoroState().appearance(flashOn: false).color, .grey)
    }

    func testRunningWorkIsRed() {
        XCTAssertEqual(running().appearance(flashOn: false).color, .red)
    }

    func testPhaseColours() {
        XCTAssertEqual(Phase.work.color, .red)
        XCTAssertEqual(Phase.shortBreak.color, .green)
        XCTAssertEqual(Phase.longBreak.color, .blue)
    }

    func testFractionMatchesProgress() {
        var s = running()
        s.advance(by: 750)
        XCTAssertEqual(s.appearance(flashOn: false).fraction, 0.5, accuracy: 1e-9)
    }

    func testFlashAlternatesColours() {
        var s = running()
        s.advance(by: 1500)
        XCTAssertEqual(s.appearance(flashOn: true).color, .red)
        XCTAssertEqual(s.appearance(flashOn: false).color, .green)
    }

    func testFlashShowsFullBar() {
        var s = running()
        s.advance(by: 1500)
        XCTAssertEqual(s.appearance(flashOn: true).fraction, 1.0)
    }
}
