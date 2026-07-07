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
