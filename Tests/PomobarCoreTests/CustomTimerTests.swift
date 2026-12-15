import XCTest

@testable import PomobarCore

final class CustomTimerTests: XCTestCase {
    private func ended(minutes: Int = 10) -> PomodoroState {
        var s = PomodoroState()
        s.startCustom(minutes: minutes)
        s.advance(by: TimeInterval(minutes * 60))
        return s
    }

    func testStartCustomRunsPurple() {
        var s = PomodoroState()
        s.startCustom(minutes: 10)
        XCTAssertEqual(s.phase, .custom(minutes: 10))
        XCTAssertTrue(s.isRunning)
        XCTAssertEqual(s.appearance(flashOn: false).color, .purple)
    }

    func testCustomProgress() {
        var s = PomodoroState()
        s.startCustom(minutes: 10)
        s.advance(by: 300)
        XCTAssertEqual(s.progress, 0.5, accuracy: 1e-9)
        XCTAssertEqual(s.remainingMinutes, 5)
    }

    func testCustomEndIsDoneAndFlashes() {
        let s = ended()
        XCTAssertTrue(s.isDone)
        XCTAssertFalse(s.isRunning)
        XCTAssertEqual(s.flashFrom, .custom(minutes: 10))
        XCTAssertEqual(s.progress, 1)
    }

    func testDoneFlashAlternatesPurpleGrey() {
        let s = ended()
        XCTAssertEqual(s.appearance(flashOn: true), BarAppearance(color: .purple, fraction: 1))
        XCTAssertEqual(s.appearance(flashOn: false), BarAppearance(color: .grey, fraction: 1))
    }

    func testDoneAfterFlashIsFullPurple() {
        var s = ended()
        s.advance(by: 10)
        XCTAssertFalse(s.isFlashing)
        XCTAssertEqual(s.appearance(flashOn: false), BarAppearance(color: .purple, fraction: 1))
    }

    func testSleepPastCustomEndStaysDone() {
        var s = PomodoroState()
        s.startCustom(minutes: 10)
        s.advance(by: 5000)
        XCTAssertTrue(s.isDone)
        XCTAssertEqual(s.phase, .custom(minutes: 10))
        XCTAssertEqual(s.completedWork, 0)
        XCTAssertTrue(s.isFlashing)
    }

    func testStartWhenDoneStartsPomodoro() {
        var s = ended()
        s.toggleRunning()
        XCTAssertEqual(s.phase, .work)
        XCTAssertTrue(s.isRunning)
        XCTAssertFalse(s.isDone)
        XCTAssertEqual(s.elapsed, 0)
    }

    func testStartCustomReplacesPomodoro() {
        var s = PomodoroState()
        s.startPomodoro()
        s.advance(by: 100)
        s.startCustom(minutes: 5)
        XCTAssertEqual(s.phase, .custom(minutes: 5))
        XCTAssertEqual(s.elapsed, 0)
    }

    func testStartPomodoroReplacesCustom() {
        var s = PomodoroState()
        s.startCustom(minutes: 5)
        s.startPomodoro()
        XCTAssertEqual(s.phase, .work)
        XCTAssertTrue(s.isRunning)
        XCTAssertEqual(s.elapsed, 0)
    }

    func testSkipCustomGoesDoneNoFlash() {
        var s = PomodoroState()
        s.startCustom(minutes: 5)
        s.skip()
        XCTAssertTrue(s.isDone)
        XCTAssertFalse(s.isFlashing)
    }

    func testPausedCustomIsGrey() {
        var s = PomodoroState()
        s.startCustom(minutes: 5)
        s.toggleRunning()
        XCTAssertEqual(s.appearance(flashOn: false).color, .grey)
        XCTAssertFalse(s.isDone)
    }
}
