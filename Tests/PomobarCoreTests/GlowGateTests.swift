import XCTest

@testable import PomobarCore

final class GlowGateTests: XCTestCase {
    func testShowsAtOnceWhenVisible() {
        var gate = GlowGate()
        XCTAssertEqual(gate.request(.green), .green)
    }

    func testWaitsWhileLockedThenShowsOnUnlock() {
        var gate = GlowGate()
        XCTAssertNil(gate.setLocked(true))
        XCTAssertNil(gate.request(.red))
        XCTAssertEqual(gate.setLocked(false), .red)
        XCTAssertNil(gate.setLocked(false), "plays once")
    }

    func testWaitsForBothScreenWakeAndUnlock() {
        var gate = GlowGate()
        _ = gate.setScreensAsleep(true)
        _ = gate.setLocked(true)
        XCTAssertNil(gate.request(.blue))
        XCTAssertNil(gate.setScreensAsleep(false))
        XCTAssertEqual(gate.setLocked(false), .blue)
    }

    func testLatestPendingColourWins() {
        var gate = GlowGate()
        _ = gate.setLocked(true)
        _ = gate.request(.green)
        _ = gate.request(.red)
        XCTAssertEqual(gate.setLocked(false), .red)
    }

}
