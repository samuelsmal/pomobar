import XCTest

@testable import PomobarCore

final class PomodoroStateTests: XCTestCase {
    private func running() -> PomodoroState {
        var s = PomodoroState()
        s.toggleRunning()
        return s
    }

    func testInitialStateIsPausedWork() {
        let s = PomodoroState()
        XCTAssertEqual(s.phase, .work)
        XCTAssertEqual(s.progress, 0)
        XCTAssertFalse(s.isRunning)
        XCTAssertFalse(s.isFlashing)
    }

    func testAdvanceWhilePausedDoesNothing() {
        var s = PomodoroState()
        s.advance(by: 60)
        XCTAssertEqual(s.elapsed, 0)
    }

    func testProgressHalfway() {
        var s = running()
        s.advance(by: 750)
        XCTAssertEqual(s.progress, 0.5, accuracy: 1e-9)
        XCTAssertEqual(s.remainingMinutes, 13)
    }

    func testWorkEndStartsShortBreakAndFlashes() {
        var s = running()
        s.advance(by: 1500)
        XCTAssertEqual(s.phase, .shortBreak)
        XCTAssertEqual(s.elapsed, 0, accuracy: 1e-9)
        XCTAssertEqual(s.flashFrom, .work)
        XCTAssertTrue(s.isRunning)
    }

    func testFlashEndsAfterTenSeconds() {
        var s = running()
        s.advance(by: 1500)
        s.advance(by: 10)
        XCTAssertFalse(s.isFlashing)
        XCTAssertEqual(s.elapsed, 10, accuracy: 1e-9)
    }

    func testFourthWorkGivesLongBreak() {
        var s = running()
        for _ in 0..<3 {
            s.advance(by: 1500)
            XCTAssertEqual(s.phase, .shortBreak)
            s.advance(by: 300)
            XCTAssertEqual(s.phase, .work)
        }
        s.advance(by: 1500)
        XCTAssertEqual(s.phase, .longBreak)
        s.advance(by: 900)
        XCTAssertEqual(s.phase, .work)
        s.advance(by: 1500)
        XCTAssertEqual(s.phase, .shortBreak)
    }

    func testLargeDtCarriesOverAndFlashesOnce() {
        var s = running()
        s.advance(by: 1500 + 300 + 100)
        XCTAssertEqual(s.phase, .work)
        XCTAssertEqual(s.elapsed, 100, accuracy: 1e-9)
        XCTAssertEqual(s.completedWork, 1)
        XCTAssertEqual(s.flashFrom, .shortBreak, "wake after a long gap still flashes once")
        XCTAssertEqual(s.flashRemaining, PomodoroState.flashDuration, accuracy: 1e-9)
    }

    func testFlashCountsDownAfterItStarts() {
        var s = running()
        s.advance(by: 1500 + 300 + 4)
        s.advance(by: 4)
        XCTAssertEqual(s.flashFrom, .shortBreak)
        XCTAssertEqual(s.flashRemaining, 6, accuracy: 1e-9)
    }

    func testPauseDuringFlashClearsFlash() {
        var s = running()
        s.advance(by: 1500)
        s.toggleRunning()
        XCTAssertFalse(s.isFlashing)
        XCTAssertFalse(s.isRunning)
    }

    func testSkipWhilePausedStaysPausedNoFlash() {
        var s = PomodoroState()
        s.skip()
        XCTAssertEqual(s.phase, .shortBreak)
        XCTAssertFalse(s.isRunning)
        XCTAssertFalse(s.isFlashing)
        XCTAssertEqual(s.completedWork, 1)
    }

    func testResetDuringFlash() {
        var s = running()
        s.advance(by: 1500)
        s.reset()
        XCTAssertEqual(s, PomodoroState())
    }
}
