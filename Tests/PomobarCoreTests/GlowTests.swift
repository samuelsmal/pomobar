import XCTest

@testable import PomobarCore

final class GlowTests: XCTestCase {
    private func running() -> PomodoroState {
        var s = PomodoroState()
        s.startPomodoro()
        return s
    }

    private func glow(_ s: inout PomodoroState, advance dt: TimeInterval) -> BarColor? {
        let before = s
        s.advance(by: dt)
        return Glow.color(before: before, after: s)
    }

    func testWorkEndGlowsGreen() {
        var s = running()
        XCTAssertEqual(glow(&s, advance: 1500), .green)
    }

    func testFourthWorkEndGlowsBlue() {
        var s = running()
        for _ in 0..<3 {
            s.advance(by: 1500)
            s.advance(by: 300)
        }
        XCTAssertEqual(glow(&s, advance: 1500), .blue)
    }

    func testBreakEndGlowsRed() {
        var s = running()
        s.advance(by: 1500)
        s.advance(by: 10)  // flash over
        XCTAssertEqual(glow(&s, advance: 290), .red)
    }

    func testCustomDoneGlowsPurple() {
        var s = PomodoroState()
        s.startCustom(minutes: 1)
        XCTAssertEqual(glow(&s, advance: 60), .purple)
    }

    func testNoGlowWithoutPhaseEnd() {
        var s = running()
        XCTAssertNil(glow(&s, advance: 10))
    }

    func testNoGlowWhileFlashContinues() {
        var s = running()
        s.advance(by: 1500)
        XCTAssertNil(glow(&s, advance: 0.5))
    }

    func testNoGlowOnSkipStartReset() {
        var s = running()
        var before = s
        s.skip()
        XCTAssertNil(Glow.color(before: before, after: s))
        before = s
        s.toggleRunning()
        XCTAssertNil(Glow.color(before: before, after: s))
        before = s
        s.reset()
        XCTAssertNil(Glow.color(before: before, after: s))
        before = s
        s.startCustom(minutes: 5)
        XCTAssertNil(Glow.color(before: before, after: s))
    }

    func testSleepGlowsOnce() {
        var s = running()
        XCTAssertEqual(glow(&s, advance: 1500 + 300 + 100), .red)
        XCTAssertNil(glow(&s, advance: 0.5))
    }

    func testWakeDuringFlashGlowsOnce() {
        var s = running()
        s.advance(by: 1500)  // flash from work starts
        XCTAssertEqual(glow(&s, advance: 400), .red)  // sleep in the flash, past the break end
        XCTAssertNil(glow(&s, advance: 0.5))
    }

    func testOpacityCurve() {
        XCTAssertEqual(Glow.opacity(at: 0), 0, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: 0.5), 1, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: 1), 0, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: 2.5), 1, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: 3), 0, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: -1), 0, accuracy: 1e-9)
        XCTAssertEqual(Glow.opacity(at: 10), 0, accuracy: 1e-9)
        XCTAssertEqual(Glow.totalDuration, 3)
    }
}
