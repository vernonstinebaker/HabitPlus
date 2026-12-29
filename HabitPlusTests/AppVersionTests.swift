import Foundation
@testable import HabitPlus
import Testing

@Suite("AppVersion Tests")
struct AppVersionTests {
    @Test("Formats full version display string from Info dictionary")
    func formatsDisplayString() {
        let info: [String: Any] = [
            "CFBundleShortVersionString": "2026.12.29",
            "CFBundleVersion": "2026122904",
            "GitCommit": "a1b2c3d"
        ]

        let version = AppVersion.from(infoDictionary: info)

        #expect(version.shortVersion == "2026.12.29")
        #expect(version.buildNumber == "2026122904")
        #expect(version.gitCommit == "a1b2c3d")
        #expect(version.displayString == "2026.12.29 (2026122904, a1b2c3d)")
    }

    @Test("Falls back cleanly when keys are missing or blank")
    func fallbackForMissingKeys() {
        let version = AppVersion.from(infoDictionary: ["GitCommit": "   "])

        #expect(version.shortVersion == "0.0.0")
        #expect(version.buildNumber == "0")
        #expect(version.gitCommit == "unknown")
        #expect(version.displayString == "0.0.0 (0, unknown)")
    }

    @Test("Handles nil Info dictionary")
    func handlesNilDictionary() {
        let version = AppVersion.from(infoDictionary: nil)
        #expect(version.displayString == "0.0.0 (0, unknown)")
    }
}
