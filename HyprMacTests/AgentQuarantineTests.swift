import XCTest
@testable import HyprMac

final class AgentQuarantineTests: XCTestCase {
    private func quarantine(at time: Date = Date(timeIntervalSince1970: 1_000)) -> AgentQuarantine {
        let q = AgentQuarantine()
        q.now = { time }
        return q
    }

    func testABrowserHandedOffByAnAgentDoesNotSwitchAndStaysOutOfTheTree() {
        let q = quarantine()
        q.noteActivation(of: "com.todesktop.230313mzl4w4u92")
        XCTAssertTrue(q.noteActivation(of: "com.google.Chrome"))
        XCTAssertTrue(q.shouldQuarantine(bundleID: "com.google.Chrome"))
        XCTAssertFalse(q.shouldQuarantine(bundleID: "com.todesktop.230313mzl4w4u92"))
    }

    func testABrowserOpenedFromFigmaStaysOnThisWorkspace() {
        let q = quarantine()
        q.noteActivation(of: "com.figma.Desktop")
        XCTAssertTrue(q.noteActivation(of: "com.google.Chrome"))
        XCTAssertTrue(q.shouldQuarantine(bundleID: "com.google.Chrome"))
    }

    func testSwitchingFromAnAgentToFigmaStillFollowsFigma() {
        let q = quarantine()
        q.noteActivation(of: "com.anthropic.claude")
        XCTAssertFalse(q.noteActivation(of: "com.figma.Desktop"))
        XCTAssertFalse(q.shouldQuarantine(bundleID: "com.figma.Desktop"))
    }

    func testAUserActivationClearsTheHold() {
        let q = quarantine()
        q.noteActivation(of: "com.openai.chat")
        XCTAssertTrue(q.noteActivation(of: "com.apple.Safari"))
        XCTAssertFalse(q.noteActivation(of: "com.figma.Desktop"))
        XCTAssertFalse(q.shouldQuarantine(bundleID: "com.apple.Safari"))
    }

    func testABrowserLaunchWhileAnAgentIsFrontArmsTheHold() {
        let q = quarantine()
        q.noteActivation(of: "com.exafunction.windsurf")
        q.noteLaunch(of: "org.mozilla.firefox")
        XCTAssertTrue(q.shouldQuarantine(bundleID: "org.mozilla.firefox"))
    }

    func testTheHoldExpires() {
        var time = Date(timeIntervalSince1970: 1_000)
        let q = AgentQuarantine()
        q.now = { time }
        q.hold = 8
        q.noteActivation(of: "com.openai.chat")
        XCTAssertTrue(q.noteActivation(of: "com.google.Chrome"))
        time = time.addingTimeInterval(8)
        XCTAssertFalse(q.shouldQuarantine(bundleID: "com.google.Chrome"))
    }

    func testTurningItOffDoesNothing() {
        let q = quarantine()
        q.isEnabled = { false }
        q.noteActivation(of: "com.openai.chat")
        XCTAssertFalse(q.noteActivation(of: "com.google.Chrome"))
        XCTAssertFalse(q.shouldQuarantine(bundleID: "com.google.Chrome"))
    }
}
