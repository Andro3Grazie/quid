import XCTest

@MainActor
final class LaunchTests: XCTestCase {
    func testLaunchOpensOneWindowWithTheAppName() throws {
        // Set per test target in project.yml, and passed on through Info.plist.
        let info = Bundle(for: Self.self).infoDictionary
        let appName = try XCTUnwrap(info?["TestedAppName"] as? String)

        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.windows[appName].waitForExistence(timeout: 10))
        XCTAssertEqual(app.windows.count, 1)
    }
}
