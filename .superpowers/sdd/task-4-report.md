# Task 4 Report

## Summary
- Added a minimal `BrightnessController` with safe one-shot capture and restore of the original brightness value.
- Added a lightweight data-driven `LightingEngine` that maps a `LightingPreset` plus intensity into a `LightingAppearance`.
- Wired both services into `AppDependencies` for future view model orchestration without adding UI or workspace lifecycle behavior.

## TDD Evidence
1. Added `BrightnessControllerTests` covering:
   - restoring brightness to the original value after a temporary boost
   - returning a `LightingAppearance` from preset tint plus intensity
2. Ran:
   `xcodebuild test -project VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests`
3. Observed the expected RED failure:
   - `cannot find 'TestBrightnessScreen' in scope`
   - `cannot find 'BrightnessController' in scope`
   - `cannot find 'LightingEngine' in scope`
   - `cannot find 'LightingAppearance' in scope`
4. Implemented the minimum production code in the allowed files.
5. Re-ran the same focused command and got GREEN:
   - `Executed 2 tests, with 0 failures (0 unexpected)`

## Files Changed
- `VanityMirror/Services/BrightnessController.swift`
- `VanityMirror/Services/LightingEngine.swift`
- `VanityMirrorTests/BrightnessControllerTests.swift`
- `VanityMirror/App/AppDependencies.swift`
- `VanityMirror.xcodeproj/project.pbxproj`

## Notes
- `BrightnessController` stores the original brightness only on the first temporary apply and clears it after restore.
- `LightingEngine` remains intentionally narrow: active preset, intensity, appearance mapping, and deactivation only.
- A small `UIScreen.main` wrapper was kept local to the brightness service so dependency wiring can exist without introducing workspace logic.

## Task 4 Review Fix Update

### Findings Addressed
- Fixed the production `BrightnessController` lifetime bug by keeping its `BrightnessScreenType` dependency strongly retained, so the default `MainBrightnessScreen()` path remains usable for `applyTemporaryBrightness(_:)` and `restoreIfNeeded()`.
- Removed `TestBrightnessScreen` from production code; the test double now lives only in `VanityMirrorTests`.
- Added a regression test that proves `BrightnessController` retains its screen dependency even after the caller releases its own reference.

### Focused Test Evidence
1. RED:
   `xcodebuild test -project VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests`
   - Failed in `test_controller_retains_screen_for_later_apply_and_restore`
   - `XCTAssertNotNil failed`
   - `Expected controller to retain its screen dependency`
2. GREEN:
   `xcodebuild test -project VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests`
   - `Executed 3 tests, with 0 failures (0 unexpected)`

### Added Coverage
- `test_controller_retains_screen_for_later_apply_and_restore` now guards against regressions where `BrightnessController` stores its screen weakly and later no-ops after the external reference is released.
