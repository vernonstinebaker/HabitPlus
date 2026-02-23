# AGENTS

## Technology Preferences
- **Scripting:** ALWAYS prefer Deno / TypeScript for any scripts or automation tasks.
- **Dependencies:** Do NOT download or use Ruby gems (like `xcodeproj`) unless absolutely necessary and explicitly approved by the user. Use Deno or native Unix tools instead.

## Architecture
- Modern Observation Framework (`@Observable`) instead of Combine-based observation (`@Published`, `@StateObject`).
- Strict Concurrency (`@MainActor`) to prepare for Swift 6.
