# Task 2 Report

## Summary

Added the release-one workspace domain models, approved lighting catalog, `UserDefaults`-backed settings persistence, and dependency wiring needed for upcoming camera workspace flows.

## Files Changed

- `VanityMirror/Models/LightingPreset.swift`
- `VanityMirror/Models/ZoomPreset.swift`
- `VanityMirror/Models/FrozenMarkup.swift`
- `VanityMirror/Models/MirrorWorkspaceState.swift`
- `VanityMirror/Services/SettingsStore.swift`
- `VanityMirror/App/AppDependencies.swift`
- `VanityMirrorTests/LightingPresetTests.swift`
- `VanityMirror.xcodeproj/project.pbxproj`

## TDD Evidence

1. Added failing focused tests in `VanityMirrorTests/LightingPresetTests.swift`.
2. Ran:

```bash
xcodebuild test -project VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/LightingPresetTests
```

3. Observed the expected compile failures for missing `LightingPreset`, `SettingsStore`, and `ZoomPreset`.
4. Implemented the minimal production code and project wiring.
5. Re-ran the same focused command and got a passing result: 3 tests executed, 0 failures.

## Notes

- `SettingsStore` persists only the release-one defaults called for in the brief: zoom preset, lighting preset, and remember-workspace-state.
- The stored lighting value uses the preset `id`, with fallback to the first release-one catalog entry.
- `MirrorWorkspaceState` and frozen markup types are intentionally small and value-oriented so they can slot into later SwiftUI and AVFoundation state flows without extra framework coupling.
