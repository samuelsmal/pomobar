import XCTest

@testable import PomobarCore

final class CommandTests: XCTestCase {
    func testParsesMinutes() {
        XCTAssertEqual(Command.parse("10"), .custom(minutes: 10))
        XCTAssertEqual(Command.parse("10m"), .custom(minutes: 10))
        XCTAssertEqual(Command.parse(" 10M "), .custom(minutes: 10))
    }

    func testRejectsOutOfRange() {
        XCTAssertNil(Command.parse("0"))
        XCTAssertNil(Command.parse("601"))
        XCTAssertNil(Command.parse("-5"))
        XCTAssertEqual(Command.parse("600"), .custom(minutes: 600))
        XCTAssertEqual(Command.parse("1"), .custom(minutes: 1))
    }

    func testRejectsNonWhole() {
        XCTAssertNil(Command.parse("10.5"))
        XCTAssertNil(Command.parse("abc"))
        XCTAssertNil(Command.parse(""))
        XCTAssertNil(Command.parse("m"))
    }

    func testParsesWords() {
        XCTAssertEqual(Command.parse("p"), .pomodoro)
        XCTAssertEqual(Command.parse("pomodoro"), .pomodoro)
        XCTAssertEqual(Command.parse("PomoDoro"), .pomodoro)
        XCTAssertEqual(Command.parse("stop"), .stop)
        XCTAssertEqual(Command.parse("STOP"), .stop)
    }

    func testURL() {
        XCTAssertEqual(Command(url: URL(string: "pomobar://run?q=10")!), .custom(minutes: 10))
        XCTAssertEqual(Command(url: URL(string: "pomobar://run?q=pomodoro")!), .pomodoro)
    }

    func testURLPercentEncoded() {
        XCTAssertEqual(Command(url: URL(string: "pomobar://run?q=%2010%20")!), .custom(minutes: 10))
    }

    func testBadURLs() {
        XCTAssertNil(Command(url: URL(string: "http://run?q=10")!))
        XCTAssertNil(Command(url: URL(string: "pomobar://other?q=10")!))
        XCTAssertNil(Command(url: URL(string: "pomobar://run")!))
    }

    func testApply() {
        var s = PomodoroState()
        s.apply(.custom(minutes: 5))
        XCTAssertEqual(s.phase, .custom(minutes: 5))
        XCTAssertTrue(s.isRunning)
        s.apply(.pomodoro)
        XCTAssertEqual(s.phase, .work)
        XCTAssertTrue(s.isRunning)
        s.apply(.stop)
        XCTAssertEqual(s, PomodoroState())
    }
}
