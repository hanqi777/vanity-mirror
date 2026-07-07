# Task 7 Report

## Summary

Implemented the release-one workspace behavior by replacing the remaining camera, lighting, freeze, and workspace UI stubs with working integrations inside the allowed files.

## What changed

- `CameraSessionController`
  - Replaced empty stub methods with real AVFoundation authorization, front-camera session setup, mirrored preview configuration, zoom updates, and live frame capture.
  - Added a simulator / UITest fallback path so the workspace stays testable when a real camera feed is unavailable.
- `CameraPreviewView`
  - Added a built-in fallback preview image so the viewport still renders a stable mirrored workspace surface during tests and simulator runs.
- `BrightnessController`
  - Added clamped brightness application plus observable state needed by the workspace lighting flow.
- `LightingEngine`
  - Expanded the lighting appearance model so the viewport can render edge-fill plus center glow while remaining backward-compatible with existing tests.
- `MirrorWorkspaceViewModel`
  - Connected authorization, session lifecycle, zoom selection, lighting panel state, brightness application, freeze capture, and frozen markup behavior.
  - Preserved the existing separation between live workspace state and persisted default settings.
  - Kept scene phase behavior symmetric: active restarts session and reapplies lighting; background/inactive clears frozen state and restores brightness.
- Workspace views
  - `MirrorWorkspaceView` now renders the viewport, primary controls, conditional lighting panel, and conditional frozen markup panel in the release-one structure.
  - `MirrorViewportView` now renders mirrored frozen images, lighting overlays, and frozen markup overlays.
  - `PrimaryControlsView` now exposes `2x`, `5x`, `10x`, `补光`, and `冻结` controls.
  - `LightingPanelView` now exposes preset selection and intensity control.
  - `FrozenMarkupPanelView` now exposes simple session-local markup actions.
- `SettingsSheetView`
  - Kept the explicit settings entry structure and clarified that defaults persist without overwriting the live workspace session.
- UITest and project wiring
  - Added the required failing-then-passing UITest for zoom / freeze / lighting controls.
  - Updated the shared scheme so `VanityMirrorUITests` is runnable through the brief’s `xcodebuild test` command.
  - Added `NSCameraUsageDescription` to the app target build settings.

## TDD record

1. Added `test_workspace_exposes_zoom_freeze_and_lighting_controls` to `VanityMirrorUITests`.
2. Ran the brief’s targeted UITest command.
3. First failure: the shared scheme did not include `VanityMirrorUITests`, so the requested test target was not runnable.
4. Fixed the allowed scheme file, reran the same targeted UITest, and got the intended functional failure because `冻结` and `补光` were not exposed.
5. Implemented the minimal production behavior.
6. Re-ran the same targeted UITest to green.

## Verification

Targeted command run successfully at the end of the task:

`xcodebuild test -project VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests/test_workspace_exposes_zoom_freeze_and_lighting_controls`

Result: PASS

## Notes / residual concerns

- The UITest path uses the intentional simulator fallback preview rather than a real camera feed, so the app stays testable without device camera access.
- Final verification was limited to the brief-mandated targeted UITest command; broader regression coverage was not re-run in this task.

## Task 7 follow-up: functional review fixes

### Scope handled

- Fixed the functional review findings inside the allowed files only.
- Left the separate controller-owned scope question about `xcodeproj` / `xcscheme` untouched.

### Behavior fixes

- `MirrorWorkspaceViewModel.toggleFreeze()`
  - Changed freeze entry semantics so the workspace only enters frozen mode after `camera.captureFrozenFrame()` succeeds.
  - On capture failure, the workspace now stays live, keeps `isFrozen == false`, and does not surface frozen UI state.
- `MirrorWorkspaceViewModel.toggleLightingPanel()`
  - Chose the release-one semantic that better matches touch-up flow: the panel is an editor, not the effect toggle.
  - Closing the panel now keeps the active fill-light effect and temporary brightness in place when intensity is still above zero.
  - The panel can be reopened to adjust or cleared explicitly through the existing lighting actions.

### Focused TDD coverage added

- Added `test_toggle_freeze_keeps_live_state_when_capture_fails`
  - Guards the regression where a failed capture still pushed the workspace into frozen mode.
- Added `test_closing_lighting_panel_keeps_active_lighting_effect_applied`
  - Guards the regression where closing the panel restored screen brightness while leaving lighting visuals active.

### Focused verification

Red run used to confirm the new tests caught the regressions:

`xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`

Result before the fix: FAIL

- `test_toggle_freeze_keeps_live_state_when_capture_fails`
- `test_closing_lighting_panel_keeps_active_lighting_effect_applied`

Green verification after the fix used the same command:

`xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`

Result after the fix: PASS, 7 tests executed, 0 failures

### Coverage note

- The focused unit suite now covers both the success and failure branches of freeze capture state transitions.
- The suite also now covers the panel-close path for active lighting so brightness and visual effect semantics stay aligned.
