import Foundation

/// Reads fleet version metadata stamped into Info.plist by the `Inject Git Version` build phase.
struct AppVersion: Equatable, Sendable {
    let shortVersion: String
    let buildNumber: String
    let gitCommit: String

    /// Formatted string shown in Settings / About, e.g. `2026.12.29 (2026122901, a25e285)`.
    var displayString: String {
        "\(shortVersion) (\(buildNumber), \(gitCommit))"
    }

    static func current(bundle: Bundle = .main) -> AppVersion {
        from(infoDictionary: bundle.infoDictionary)
    }

    static func from(infoDictionary: [String: Any]?) -> AppVersion {
        let shortVersion = nonEmptyString(infoDictionary?["CFBundleShortVersionString"]) ?? "0.0.0"
        let buildNumber = nonEmptyString(infoDictionary?["CFBundleVersion"]) ?? "0"
        let gitCommit = nonEmptyString(infoDictionary?["GitCommit"]) ?? "unknown"
        return AppVersion(
            shortVersion: shortVersion,
            buildNumber: buildNumber,
            gitCommit: gitCommit
        )
    }

    private static func nonEmptyString(_ raw: Any?) -> String? {
        guard let value = raw as? String else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
