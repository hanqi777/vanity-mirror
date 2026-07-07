Task 6 Report

Summary
- Added a minimal `SettingsSheetView` with bindings for default zoom, default lighting preset, and the remember-last-state toggle.
- Wired `MirrorWorkspaceView` to present the settings sheet, react to `scenePhase` changes, and show a permission recovery button that opens system settings.
- Added `handleScenePhaseChange(_:)` and `openSystemSettings()` to `MirrorWorkspaceViewModel`, and persisted setting changes back through `SettingsStoreType`.
- Added the required failing lifecycle test first, verified the focused test command failed, then implemented the minimal fix and verified the same focused test command passed.

TDD Evidence
1. Added `test_background_transition_restores_brightness_and_clears_frozen_state()` to `VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`.
2. Ran:
   `xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
3. Observed expected failure:
   - `MirrorWorkspaceViewModel` had no member `handleScenePhaseChange`
4. Implemented minimal lifecycle/settings/permission recovery changes.
5. Re-ran the same focused command and got:
   - `Executed 2 tests, with 0 failures (0 unexpected)`

Files Changed
- `VanityMirror/Features/Settings/SettingsSheetView.swift`
- `VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
- `VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- `VanityMirror/Features/Permissions/CameraPermissionView.swift`
- `VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- `VanityMirrorUITests/VanityMirrorUITests.swift`
- `VanityMirror.xcodeproj/project.pbxproj`

Notes
- I kept lifecycle recovery intentionally narrow: on non-active scene phases the view model clears frozen state, clears markup, restores brightness, and stops the camera session. I did not add broader production camera or lighting pipeline behavior from later tasks.
- `VanityMirrorUITests/VanityMirrorUITests.swift` was created as requested, but the project does not currently define a UI test target. I did not add a full UITest target because the brief only allowed `project.pbxproj` changes if needed and the focused verification requirement was explicitly for `MirrorWorkspaceViewModelTests`.

Review Follow-up (Task 6 Fixes)
- Rebound `SettingsSheetView` away from live `workspaceState` and onto dedicated default-setting state exposed by `MirrorWorkspaceViewModel`, with persistence routed through `SettingsStoreType`.
- Stopped `selectZoom(_:)` and `selectLightingPreset(_:)` from mutating persisted defaults, so runtime workspace controls no longer overwrite Task 6 default settings.
- Made `handleScenePhaseChange(_:)` symmetric for `.active` by restarting the camera session, refreshing authorization state, and reapplying temporary brightness when the workspace intensity is non-zero.
- Wrapped `MirrorWorkspaceView` in `NavigationStack` and attached the settings button to a concrete toolbar/navigation structure so the Task 6 settings entry is structurally present at runtime.
- Replaced the UI test placeholder with a real Task 6 flow that opens the settings sheet from the toolbar, verifies the default-zoom control and remember-state toggle, and dismisses the sheet through a dedicated Done button.
- Added a minimal `VanityMirrorUITests` target in `project.pbxproj` so the UI test file is part of the Xcode project and can be compiled independently.

Review Follow-up Verification
1. Unit tests covering the settings/default-state split and lifecycle recovery:
   `xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
   - Result: passed
   - Summary: `Executed 5 tests, with 0 failures (0 unexpected)`
   - Includes UI tests: no
2. UI test target compilation / project wiring:
   `xcodebuild build -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -target VanityMirrorUITests -sdk iphonesimulator`
   - Result: passed
   - Summary: `** BUILD SUCCEEDED **`
   - Includes UI tests: target compiled, tests not executed
3. UI test execution attempt against the shared scheme:
   `xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests`
   - Result: failed before execution
   - Reason: the existing shared scheme does not include `VanityMirrorUITests`, and the allowed write scope for this task did not include `VanityMirror.xcodeproj/xcshareddata/xcschemes/VanityMirror.xcscheme`
   - Includes UI tests: attempted, not executed
