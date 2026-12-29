# HabitPlus — Items Requiring Human Action

- **Physical device & App Store Connect submission:** Final device testing (including real local notification banner delivery, notification tap routing while app is terminated, and haptic feel) and App Store Connect setup (privacy policy URL, TestFlight upload, review metadata, age rating) require an Apple Developer account and physical iOS/iPadOS device.
- **App icon alpha channel & Dark/Tinted variants (optional):** The existing `HabitPlus/Assets.xcassets/AppIcon.appiconset/AppIcon~ios-marketing.png` (1024x1024) was left untouched per project rules. Before submitting to App Store Connect, verify the exported icon has no unintended alpha channel (App Store Connect rejects icons with transparency) and optionally add dedicated Dark and Tinted 1024x1024 variants.
- **iCloud / CloudKit Sync (deferred feature):** Not enabled in this modernization pass because it requires provisioning an iCloud container capability in the Apple Developer portal and a SwiftData CloudKit schema audit (optional relationships, no unique constraints).
- **Privacy Policy & Support URL:** Required before public App Store submission (not needed for portfolio/source release).
- **Home Screen / Lock Screen Widgets (deferred feature):** Out of scope for this modernization pass.
