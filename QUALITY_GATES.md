# Quality Gates Configuration

## Build Phases Added

### For HabitPlus target:
1. **SwiftLint** - Lint Swift code for style and lint errors
2. **SwiftFormat** - Format and lint code with SwiftFormat
3. **Periphery** - Analyze code for unused dependencies and potential issues
4. Sources compilation
5. Frameworks linking
6. Resources copying

### For HabitPlusTests target:
Same quality gate phases (1-3) before test compilation

### For HabitPlusUITests target:
Same quality gate phases (1-3) before UI test compilation

## Configuration Details

Each tool runs with `set -e` to ensure the build fails if any tool reports issues. The scripts check if the tools are installed and provide warnings if they are not available.

## Integration Details

- **SwiftLint**: Uses `.swiftlint.yml` configuration if present in the project root
- **SwiftFormat**: Uses default settings; add `.swiftformat` for custom configuration
- **Periphery**: Analyzes the entire project; configure via `periphery.json` if needed

## Custom Configuration Files

Place the following files in the project root for tool-specific configuration:
- `.swiftlint.yml` - SwiftLint rules
- `.swiftformat` - SwiftFormat options
- `periphery.json` - Periphery analysis configuration

## Failure Behavior

If any quality gate tool reports issues (lint errors, formatting violations, or periphery warnings), the corresponding build phase will exit with a non-zero status, causing the entire build to fail.

## Installation Note

The scripts check for tool availability with `which` and display warnings if tools are not installed. Install tools via Homebrew:
```bash
brew install swiftlint swiftformat periphery
```