import XCTest
@testable import HyprMac

final class BuiltinFloatTests: XCTestCase {
    func testSystemAppsFloatWithoutATitleRead() {
        var reads = 0
        let kind = BuiltinFloat.kind(bundleID: "com.apple.FaceTime", title: {
            reads += 1
            return "FaceTime"
        }, frame: CGRect(x: 0, y: 0, width: 1200, height: 800))
        XCTAssertEqual(kind, .systemWindow)
        XCTAssertEqual(reads, 0)
        XCTAssertEqual(BuiltinFloat.kind(bundleID: "com.apple.systempreferences", title: { nil }, frame: nil),
                       .systemWindow)
    }

    func testPictureInPictureFloatsForABrowserAndASmallWindow() {
        let wide = CGRect(x: 0, y: 0, width: 1400, height: 900)
        XCTAssertEqual(
            BuiltinFloat.kind(bundleID: "com.google.Chrome", title: { "Picture in Picture" }, frame: wide),
            .pictureInPicture)
        XCTAssertEqual(
            BuiltinFloat.kind(bundleID: "com.example.Player", title: { "Picture-in-Picture" },
                              frame: CGRect(x: 0, y: 0, width: 400, height: 240)),
            .pictureInPicture)
        XCTAssertNil(BuiltinFloat.kind(bundleID: "com.google.Chrome", title: { "Inbox" }, frame: wide))
    }

    func testADocumentTitleIsNotReadWhenTheWindowIsLarge() {
        var reads = 0
        XCTAssertNil(BuiltinFloat.kind(bundleID: "com.figma.Desktop", title: {
            reads += 1
            return "Picture in Picture"
        }, frame: CGRect(x: 0, y: 0, width: 1600, height: 1000)))
        XCTAssertEqual(reads, 0)
    }

    func testPictureInPictureBeatsATileRuleAndAManualTile() {
        let tile = FloatingRule(bundleID: "com.google.Chrome", action: .tile)
        XCTAssertEqual(
            FloatingAdmissionPolicy.reason(rule: .tile(tile), isSizeSettable: true, builtin: .pictureInPicture),
            .pictureInPicture)
        XCTAssertEqual(
            FloatingAdmissionPolicy.reason(rule: nil, isSizeSettable: true, builtin: .pictureInPicture,
                                           manuallyTiled: true),
            .pictureInPicture)
    }

    func testASystemWindowFloatsOverATileRuleUntilTheUserTilesIt() {
        let tile = FloatingRule(bundleID: "com.apple.FaceTime", action: .tile)
        XCTAssertEqual(
            FloatingAdmissionPolicy.reason(rule: .tile(tile), isSizeSettable: true, builtin: .systemWindow),
            .systemWindow)
        XCTAssertNil(
            FloatingAdmissionPolicy.reason(rule: .tile(tile), isSizeSettable: true, builtin: .systemWindow,
                                           manuallyTiled: true))
    }
}
