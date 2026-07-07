# Vanity Mirror Final Hardening Report

Date: 2026-07-08

## Scope

This pass focused on the final review blockers in `vanity-mirror`, prioritizing the critical permission recovery issue and the highest-value important hardening items without broad architectural changes.

## Root-Cause Investigation

### 1. Critical: permission remained stuck at denied after returning from Settings

Root cause:
- `MirrorWorkspaceViewModel.handleScenePhaseChange(.active)` only read `camera.authorizationState`, which was a cached controller property.
- `CameraSessionController` only refreshed authorization state during `requestAccessIfNeeded()`.
- After the user left the app, enabled camera permission in Settings, and returned, the workspace could keep rendering the denied recovery UI because no fresh authorization sync happened on foreground.

Fix:
- On foreground activation, the view model now calls `await camera.requestAccessIfNeeded()` before deciding whether to show recovery or restart the session.
- `CameraSessionController.requestAccessIfNeeded()` now refreshes current authorization state before branching, so it reflects post-Settings changes.
- Added regression test coverage for denied -> authorized recovery on active transition.

### 2. Important: initial zoom application race

Root cause:
- `startSession()` kicks off async camera configuration on `sessionQueue`.
- `setZoomPreset(_:)` previously failed immediately if `configuredDevice` was still nil.
- On launch/foreground resume, the first zoom application could race ahead of device configuration and get dropped.

Fix:
- `CameraSessionController.setZoomPreset(_:)` now waits briefly for camera configuration to complete instead of failing immediately.
- The workspace view model uses a targeted two-pass zoom apply on startup/foreground recovery to survive initial readiness races without larger restructuring.
- Added regression coverage for active-transition zoom reapply retry behavior.

### 3. Important: freeze capture shared-state desync

Root cause:
- `toggleFreeze()` awaited frame capture and then unconditionally committed frozen state.
- If app state changed while capture was in flight, a stale async result could revive frozen UI after the workspace had already been cleared on background/inactive transition.

Fix:
- Added a per-request `freezeRequestID`.
- Background/inactive clears invalidate in-flight freeze requests.
- Freeze completion now commits only if the request is still current.
- Added regression coverage for stale capture completion after backgrounding.

### 4. Important: brightness assist could dim the screen

Root cause:
- `BrightnessController.applyTemporaryBrightness(_:)` always wrote the requested value directly.
- Low lighting intensity values could lower the user’s current screen brightness, which is the opposite of “assist.”

Fix:
- Temporary brightness now only raises brightness, never lowers it below the current screen value.
- Restore behavior remains unchanged.
- Added focused tests for “no dimming” and “can still raise brightness.”

### 5. Important: “remember last settings” was effectively a hollow toggle

Root cause:
- `SettingsStore` persisted only the boolean flag, not actual workspace values.
- `MirrorWorkspaceViewModel` always initialized live workspace state from defaults, regardless of remembered last-use intent.

Fix:
- Added lightweight `lastWorkspaceState` persistence in `SettingsStore`.
- `MirrorWorkspaceViewModel` now restores last-used `zoomPreset`, `activeLightingPreset`, and `lightingIntensity` when the toggle is enabled.
- Frozen image and markup remain session-only by design; persisted state is sanitized to keep `isFrozen = false` and empty markup.
- Added regression coverage for both restore and disabled-toggle fallback-to-default behavior.

### 6. Important/UX: frozen markup placement was fixed-coordinate only

Root cause:
- Frozen markup actions inserted hard-coded point/label positions.

Fix:
- Tapping the frozen viewport now places a point at the tapped normalized coordinate.
- The panel keeps a lightweight “add label” action, anchored near the most recent point when available.
- Existing model shape was reused; no complex editor was introduced.

### 7. Important/UI: workspace panels could compress on smaller screens

Root cause:
- Main workspace content was a single static `VStack` with expanding panels and no scroll container.
- Control rows also assumed a comfortable horizontal width.

Fix:
- Wrapped workspace body in a `ScrollView` with bounded content width.
- Used `ViewThatFits` in primary controls so rows can collapse vertically when width is tight.
- Permission recovery now also sits inside the same more stable scrolling layout.

### 8. Minor: brittle UI tests + lightweight settings copy

Fixes:
- Replaced UI test assertions on Chinese visible strings with accessibility identifiers where practical.
- Added settings privacy note and lightweight “评分与反馈” placeholder entry using a native alert.

## Files Changed

- `VanityMirror/Services/CameraSessionController.swift`
- `VanityMirror/Services/BrightnessController.swift`
- `VanityMirror/Services/SettingsStore.swift`
- `VanityMirror/Models/MirrorWorkspaceState.swift`
- `VanityMirror/Models/FrozenMarkup.swift`
- `VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
- `VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- `VanityMirror/Features/Workspace/MirrorViewportView.swift`
- `VanityMirror/Features/Workspace/FrozenMarkupPanelView.swift`
- `VanityMirror/Features/Workspace/PrimaryControlsView.swift`
- `VanityMirror/Features/Settings/SettingsSheetView.swift`
- `VanityMirror/Features/Permissions/CameraPermissionView.swift`
- `VanityMirrorTests/BrightnessControllerTests.swift`
- `VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- `VanityMirrorUITests/VanityMirrorUITests.swift`

## Test-First / Regression Coverage Added

- Brightness no-dimming regression
- Brightness can-still-raise regression
- Permission denied -> authorized foreground recovery regression
- Foreground zoom reapply retry regression
- Last-used workspace restoration regression
- Disabled remember toggle fallback regression
- Stale freeze capture invalidation regression
- Frozen markup coordinate regression

## Verification

Focused unit tests:

```bash
xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests
```

Focused UI tests:

```bash
xcodebuild test -project /Users/kyriehan/Desktop/vibe_coding/vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests
```

Both commands passed in this session.

## Remaining Concerns

- The zoom hardening uses a pragmatic bounded wait plus double-apply rather than a deeper camera-ready callback. That keeps scope local and addressed the review issue, but a future camera lifecycle refactor could expose a cleaner readiness signal.
- Frozen labels are intentionally minimal in this pass. Placement is now useful, but text editing and repositioning remain out of scope.
