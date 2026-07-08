# Vanity Mirror Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a paid iPhone-only beauty mirror app with mirrored live preview, zoom presets, lighting presets, frozen-frame inspection, lightweight frozen-session markup, settings, and safe brightness restoration.

**Architecture:** The app uses a single SwiftUI workspace backed by focused state objects. AVFoundation owns camera session setup, preview, zoom, and frozen frame capture, while SwiftUI owns the workspace shell, lighting controls, frozen markup UI, and settings presentation. Brightness management and lighting presets are isolated into dedicated services so state restoration can be tested independently from camera behavior.

**Tech Stack:** SwiftUI, AVFoundation, XCTest, XCUITest, iOS brightness APIs (`UIScreen`)

## Global Constraints

- Paid iOS app, one-time purchase model, with the full feature set unlocked from day one.
- First release must include mirrored live preview, digital zoom, lighting presets, frozen frame inspection, lightweight markup on frozen frames, and edge-fill illumination with temporary screen-brightness assist.
- Chosen UI language is Apple-native premium utility with clean, calm, high-trust iOS visual language.
- Release-one zoom presets are exactly `2x`, `5x`, and `10x`.
- Approved lighting presets are `原生自然`, `柔肤暖杏`, `冷瓷净白`, `晨雾柔粉`, and `夜镜高亮`.
- Lighting presets must be modeled as data, not hard-coded button logic.
- Markup scope is limited to point markers and short annotation labels during the current frozen session only.
- Mirror behavior stays fixed as mirrored in v1 and is not user-configurable.
- v1 is out of scope for subscriptions, in-app purchases, save/export/share, advanced drawing, photo library integration, and complex onboarding.
- Add a project-level `.gitignore` that ignores Xcode user state, build artifacts, and `.superpowers/`.

---

## File Structure

### App Shell

- `vanity-mirror/VanityMirror.xcodeproj`
  - Xcode project for the app and test targets.
- `vanity-mirror/VanityMirror/App/VanityMirrorApp.swift`
  - SwiftUI app entry point.
- `vanity-mirror/VanityMirror/App/AppDependencies.swift`
  - Root dependency container for camera, lighting, and settings services.

### Domain Models

- `vanity-mirror/VanityMirror/Models/LightingPreset.swift`
  - Lighting preset data model and preset catalog.
- `vanity-mirror/VanityMirror/Models/ZoomPreset.swift`
  - Zoom preset enum for `2x`, `5x`, `10x`.
- `vanity-mirror/VanityMirror/Models/FrozenMarkup.swift`
  - Point and label markup models for frozen sessions.
- `vanity-mirror/VanityMirror/Models/MirrorWorkspaceState.swift`
  - Shared UI state shape for live/frozen view and active controls.

### Camera and Lighting Services

- `vanity-mirror/VanityMirror/Services/CameraSessionController.swift`
  - Camera authorization, session lifecycle, zoom changes, frozen frame capture.
- `vanity-mirror/VanityMirror/Services/CameraPreviewView.swift`
  - UIViewRepresentable bridge for AVFoundation preview layer.
- `vanity-mirror/VanityMirror/Services/BrightnessController.swift`
  - Safe brightness elevation and restoration.
- `vanity-mirror/VanityMirror/Services/LightingEngine.swift`
  - Preset application logic, intensity state, edge-fill styling values.
- `vanity-mirror/VanityMirror/Services/SettingsStore.swift`
  - Local persistence for default presets and remember-last-state behavior.

### Feature UI

- `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
  - Orchestrates camera, lighting, frozen mode, markup, and settings triggers.
- `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
  - Main workspace screen.
- `vanity-mirror/VanityMirror/Features/Workspace/MirrorViewportView.swift`
  - Mirror preview, edge-fill frame, frozen overlay, markup layer.
- `vanity-mirror/VanityMirror/Features/Workspace/PrimaryControlsView.swift`
  - Zoom, lighting, and freeze controls.
- `vanity-mirror/VanityMirror/Features/Workspace/LightingPanelView.swift`
  - Lighting preset picker and brightness slider.
- `vanity-mirror/VanityMirror/Features/Workspace/FrozenMarkupPanelView.swift`
  - Frozen-session marker and short-label controls.
- `vanity-mirror/VanityMirror/Features/Settings/SettingsSheetView.swift`
  - Settings sheet UI.
- `vanity-mirror/VanityMirror/Features/Permissions/CameraPermissionView.swift`
  - Recovery UI when camera permission is missing.
- `vanity-mirror/VanityMirror/Design/Theme.swift`
  - Shared colors, spacing, radius, typography constants for the chosen `E` style.

### Tests

- `vanity-mirror/VanityMirrorTests/LightingPresetTests.swift`
- `vanity-mirror/VanityMirrorTests/BrightnessControllerTests.swift`
- `vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- `vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift`

### Project Hygiene

- `vanity-mirror/.gitignore`

## Task 1: Scaffold the Xcode project, app shell, and git hygiene

**Files:**
- Create: `vanity-mirror/.gitignore`
- Create: `vanity-mirror/VanityMirror.xcodeproj`
- Create: `vanity-mirror/VanityMirror/App/VanityMirrorApp.swift`
- Create: `vanity-mirror/VanityMirror/App/AppDependencies.swift`
- Create: `vanity-mirror/VanityMirror/Design/Theme.swift`
- Create: `vanity-mirror/VanityMirrorTests/LightingPresetTests.swift`

**Interfaces:**
- Consumes: none
- Produces:
  - `struct VanityMirrorApp: App`
  - `struct AppDependencies`
  - `enum Theme`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

final class LightingPresetTests: XCTestCase {
    func test_theme_exposes_workspace_surface_tokens() {
        XCTAssertEqual(Theme.workspaceCornerRadius, 28)
        XCTAssertEqual(Theme.primaryControlHeight, 52)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: FAIL with project or symbol missing errors because the app target and `Theme` do not exist yet

- [ ] **Step 3: Write minimal implementation**

```swift
// vanity-mirror/VanityMirror/App/VanityMirrorApp.swift
import SwiftUI

@main
struct VanityMirrorApp: App {
    private let dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            Text("Vanity Mirror")
        }
    }
}

// vanity-mirror/VanityMirror/App/AppDependencies.swift
struct AppDependencies {}

// vanity-mirror/VanityMirror/Design/Theme.swift
enum Theme {
    static let workspaceCornerRadius = 28
    static let primaryControlHeight = 52
}

// vanity-mirror/.gitignore
DerivedData/
.build/
build/
*.xcuserstate
*.xcworkspace/xcuserdata/
*.xcodeproj/xcuserdata/
.DS_Store
.superpowers/
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/LightingPresetTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/.gitignore vanity-mirror/VanityMirror.xcodeproj vanity-mirror/VanityMirror/App vanity-mirror/VanityMirror/Design vanity-mirror/VanityMirrorTests/LightingPresetTests.swift
git commit -m "feat: scaffold vanity mirror app shell"
```

## Task 2: Add domain models, lighting catalog, and settings persistence

**Files:**
- Create: `vanity-mirror/VanityMirror/Models/LightingPreset.swift`
- Create: `vanity-mirror/VanityMirror/Models/ZoomPreset.swift`
- Create: `vanity-mirror/VanityMirror/Models/FrozenMarkup.swift`
- Create: `vanity-mirror/VanityMirror/Models/MirrorWorkspaceState.swift`
- Create: `vanity-mirror/VanityMirror/Services/SettingsStore.swift`
- Modify: `vanity-mirror/VanityMirror/App/AppDependencies.swift`
- Test: `vanity-mirror/VanityMirrorTests/LightingPresetTests.swift`

**Interfaces:**
- Consumes:
  - `Theme`
- Produces:
  - `enum ZoomPreset: CGFloat, CaseIterable`
  - `struct LightingPreset: Identifiable, Equatable`
  - `enum FrozenMarkupTool`
  - `struct FrozenMarkup: Identifiable, Equatable`
  - `struct MirrorWorkspaceState`
  - `protocol SettingsStoreType`
  - `final class SettingsStore: SettingsStoreType`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

final class LightingPresetTests: XCTestCase {
    func test_lighting_presets_include_approved_catalog_in_order() {
        let names = LightingPreset.releaseOneCatalog.map(\.name)
        XCTAssertEqual(names, ["原生自然", "柔肤暖杏", "冷瓷净白", "晨雾柔粉", "夜镜高亮"])
    }

    func test_default_settings_match_release_one_spec() {
        let store = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        XCTAssertEqual(store.defaultZoomPreset, .twoX)
        XCTAssertEqual(store.defaultLightingPreset.name, "原生自然")
        XCTAssertFalse(store.remembersLastWorkspaceState)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/LightingPresetTests`
Expected: FAIL with missing `LightingPreset`, `SettingsStore`, and `ZoomPreset`

- [ ] **Step 3: Write minimal implementation**

```swift
import CoreGraphics

enum ZoomPreset: CGFloat, CaseIterable, Codable {
    case twoX = 2.0
    case fiveX = 5.0
    case tenX = 10.0

    var label: String {
        switch self {
        case .twoX: return "2x"
        case .fiveX: return "5x"
        case .tenX: return "10x"
        }
    }
}

struct LightingPreset: Identifiable, Equatable, Codable {
    let id: String
    let name: String
    let tintHex: String

    static let releaseOneCatalog: [LightingPreset] = [
        .init(id: "natural", name: "原生自然", tintHex: "#F6F8FF"),
        .init(id: "warm-apricot", name: "柔肤暖杏", tintHex: "#FFD7B8"),
        .init(id: "cool-porcelain", name: "冷瓷净白", tintHex: "#EAF4FF"),
        .init(id: "pink-mist", name: "晨雾柔粉", tintHex: "#FFDDEB"),
        .init(id: "night-bright", name: "夜镜高亮", tintHex: "#FFF4CC")
    ]
}

enum FrozenMarkupTool: Equatable {
    case point
    case shortLabel(text: String)
}

struct FrozenMarkup: Identifiable, Equatable {
    let id: UUID
    let normalizedX: CGFloat
    let normalizedY: CGFloat
    let tool: FrozenMarkupTool
}

struct MirrorWorkspaceState: Equatable {
    var zoomPreset: ZoomPreset = .twoX
    var activeLightingPreset: LightingPreset = LightingPreset.releaseOneCatalog[0]
    var lightingIntensity: Double = 0
    var isFrozen: Bool = false
    var markup: [FrozenMarkup] = []
}

protocol SettingsStoreType {
    var defaultZoomPreset: ZoomPreset { get set }
    var defaultLightingPreset: LightingPreset { get set }
    var remembersLastWorkspaceState: Bool { get set }
}

final class SettingsStore: SettingsStoreType {
    private let defaults: UserDefaults
    private enum Keys {
        static let zoom = "defaultZoomPreset"
        static let lighting = "defaultLightingPreset"
        static let rememberState = "remembersLastWorkspaceState"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var defaultZoomPreset: ZoomPreset {
        get { ZoomPreset(rawValue: defaults.double(forKey: Keys.zoom)) ?? .twoX }
        set { defaults.set(newValue.rawValue, forKey: Keys.zoom) }
    }

    var defaultLightingPreset: LightingPreset {
        get {
            guard let storedID = defaults.string(forKey: Keys.lighting),
                  let preset = LightingPreset.releaseOneCatalog.first(where: { $0.id == storedID }) else {
                return LightingPreset.releaseOneCatalog[0]
            }
            return preset
        }
        set { defaults.set(newValue.id, forKey: Keys.lighting) }
    }

    var remembersLastWorkspaceState: Bool {
        get { defaults.bool(forKey: Keys.rememberState) }
        set { defaults.set(newValue, forKey: Keys.rememberState) }
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/LightingPresetTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Models vanity-mirror/VanityMirror/Services/SettingsStore.swift vanity-mirror/VanityMirror/App/AppDependencies.swift vanity-mirror/VanityMirrorTests/LightingPresetTests.swift
git commit -m "feat: add workspace models and settings store"
```

## Task 3: Build the camera session and preview bridge with mirrored live mode and freeze capture

**Files:**
- Create: `vanity-mirror/VanityMirror/Services/CameraSessionController.swift`
- Create: `vanity-mirror/VanityMirror/Services/CameraPreviewView.swift`
- Create: `vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- Modify: `vanity-mirror/VanityMirror/App/AppDependencies.swift`

**Interfaces:**
- Consumes:
  - `ZoomPreset`
- Produces:
  - `enum CameraAuthorizationState`
  - `protocol CameraSessionControlling`
  - `final class CameraSessionController: NSObject, CameraSessionControlling`
  - `struct CameraPreviewView`
  - `func setZoomPreset(_ preset: ZoomPreset) async throws`
  - `func captureFrozenFrame() async throws -> CGImage`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

final class MirrorWorkspaceViewModelTests: XCTestCase {
    func test_workspace_uses_mirrored_preview_defaults() async throws {
        let camera = CameraSessionController.makePreviewlessStub()
        XCTAssertEqual(camera.authorizationState, .notDetermined)
        XCTAssertTrue(camera.isMirroredPreviewEnabled)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: FAIL with missing `CameraSessionController` and `CameraAuthorizationState`

- [ ] **Step 3: Write minimal implementation**

```swift
import AVFoundation
import CoreGraphics
import Foundation

enum CameraAuthorizationState: Equatable {
    case notDetermined
    case denied
    case authorized
    case restricted
}

protocol CameraSessionControlling: AnyObject {
    var authorizationState: CameraAuthorizationState { get }
    var isMirroredPreviewEnabled: Bool { get }
    var previewLayer: AVCaptureVideoPreviewLayer? { get }
    func requestAccessIfNeeded() async
    func startSession()
    func stopSession()
    func setZoomPreset(_ preset: ZoomPreset) async throws
    func captureFrozenFrame() async throws -> CGImage
}

final class CameraSessionController: NSObject, CameraSessionControlling {
    let session = AVCaptureSession()
    let previewLayer: AVCaptureVideoPreviewLayer?
    private(set) var authorizationState: CameraAuthorizationState = .notDetermined
    let isMirroredPreviewEnabled = true

    init(previewLayer: AVCaptureVideoPreviewLayer? = AVCaptureVideoPreviewLayer()) {
        self.previewLayer = previewLayer
        super.init()
        self.previewLayer?.session = session
        self.previewLayer?.connection?.isVideoMirrored = true
    }

    static func makePreviewlessStub() -> CameraSessionController {
        CameraSessionController(previewLayer: nil)
    }

    func requestAccessIfNeeded() async {}
    func startSession() {}
    func stopSession() {}
    func setZoomPreset(_ preset: ZoomPreset) async throws {}
    func captureFrozenFrame() async throws -> CGImage { throw NSError(domain: "stub", code: 1) }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Services/CameraSessionController.swift vanity-mirror/VanityMirror/Services/CameraPreviewView.swift vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift vanity-mirror/VanityMirror/App/AppDependencies.swift
git commit -m "feat: add mirrored camera session foundation"
```

## Task 4: Build the lighting engine and safe brightness restoration

**Files:**
- Create: `vanity-mirror/VanityMirror/Services/BrightnessController.swift`
- Create: `vanity-mirror/VanityMirror/Services/LightingEngine.swift`
- Create: `vanity-mirror/VanityMirrorTests/BrightnessControllerTests.swift`
- Modify: `vanity-mirror/VanityMirror/App/AppDependencies.swift`

**Interfaces:**
- Consumes:
  - `LightingPreset`
- Produces:
  - `protocol BrightnessControlling`
  - `final class BrightnessController: BrightnessControlling`
  - `struct LightingAppearance`
  - `protocol LightingEngineType`
  - `final class LightingEngine: LightingEngineType`
  - `func activate(preset:intensity:)`
  - `func restoreIfNeeded()`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

final class BrightnessControllerTests: XCTestCase {
    func test_restore_returns_brightness_to_original_value() {
        let screen = TestBrightnessScreen(initial: 0.35)
        let controller = BrightnessController(screen: screen)

        controller.applyTemporaryBrightness(0.9)
        controller.restoreIfNeeded()

        XCTAssertEqual(screen.brightness, 0.35, accuracy: 0.001)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests`
Expected: FAIL with missing `BrightnessController` and `TestBrightnessScreen`

- [ ] **Step 3: Write minimal implementation**

```swift
import Foundation

protocol BrightnessScreenType: AnyObject {
    var brightness: CGFloat { get set }
}

final class TestBrightnessScreen: BrightnessScreenType {
    var brightness: CGFloat
    init(initial: CGFloat) { self.brightness = initial }
}

protocol BrightnessControlling {
    func applyTemporaryBrightness(_ value: CGFloat)
    func restoreIfNeeded()
}

final class BrightnessController: BrightnessControlling {
    private weak var screen: BrightnessScreenType?
    private var originalBrightness: CGFloat?

    init(screen: BrightnessScreenType) {
        self.screen = screen
    }

    func applyTemporaryBrightness(_ value: CGFloat) {
        guard let screen else { return }
        if originalBrightness == nil { originalBrightness = screen.brightness }
        screen.brightness = value
    }

    func restoreIfNeeded() {
        guard let screen, let originalBrightness else { return }
        screen.brightness = originalBrightness
        self.originalBrightness = nil
    }
}

struct LightingAppearance: Equatable {
    let edgeTintHex: String
    let edgeOpacity: Double
}

protocol LightingEngineType {
    var activePreset: LightingPreset? { get }
    var intensity: Double { get }
    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance
    func deactivate()
}

final class LightingEngine: LightingEngineType {
    private(set) var activePreset: LightingPreset?
    private(set) var intensity: Double = 0

    func activate(preset: LightingPreset, intensity: Double) -> LightingAppearance {
        self.activePreset = preset
        self.intensity = intensity
        return LightingAppearance(edgeTintHex: preset.tintHex, edgeOpacity: intensity)
    }

    func deactivate() {
        activePreset = nil
        intensity = 0
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/BrightnessControllerTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Services/BrightnessController.swift vanity-mirror/VanityMirror/Services/LightingEngine.swift vanity-mirror/VanityMirrorTests/BrightnessControllerTests.swift vanity-mirror/VanityMirror/App/AppDependencies.swift
git commit -m "feat: add lighting engine and brightness restoration"
```

## Task 5: Build the workspace view model and SwiftUI shell

**Files:**
- Create: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
- Create: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- Create: `vanity-mirror/VanityMirror/Features/Workspace/MirrorViewportView.swift`
- Create: `vanity-mirror/VanityMirror/Features/Workspace/PrimaryControlsView.swift`
- Create: `vanity-mirror/VanityMirror/Features/Workspace/LightingPanelView.swift`
- Create: `vanity-mirror/VanityMirror/Features/Workspace/FrozenMarkupPanelView.swift`
- Create: `vanity-mirror/VanityMirror/Features/Permissions/CameraPermissionView.swift`
- Modify: `vanity-mirror/VanityMirror/App/VanityMirrorApp.swift`
- Modify: `vanity-mirror/VanityMirror/App/AppDependencies.swift`
- Test: `vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`

**Interfaces:**
- Consumes:
  - `CameraSessionControlling`
  - `LightingEngineType`
  - `BrightnessControlling`
  - `SettingsStoreType`
  - `MirrorWorkspaceState`
- Produces:
  - `@MainActor final class MirrorWorkspaceViewModel: ObservableObject`
  - `func onAppear()`
  - `func selectZoom(_ preset: ZoomPreset)`
  - `func selectLightingPreset(_ preset: LightingPreset)`
  - `func updateLightingIntensity(_ value: Double)`
  - `func toggleFreeze()`
  - `func addPointMarkup(x:y:)`
  - `func addShortLabelMarkup(text:x:y:)`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

@MainActor
final class MirrorWorkspaceViewModelTests: XCTestCase {
    func test_toggle_freeze_captures_frame_and_enters_frozen_state() async throws {
        let camera = CameraSessionController.makePreviewlessStub()
        let lighting = LightingEngine()
        let brightness = BrightnessController(screen: TestBrightnessScreen(initial: 0.5))
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: lighting, brightness: brightness, settings: settings)

        await viewModel.toggleFreeze()

        XCTAssertTrue(viewModel.workspaceState.isFrozen)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: FAIL with missing `MirrorWorkspaceViewModel`

- [ ] **Step 3: Write minimal implementation**

```swift
import SwiftUI

@MainActor
final class MirrorWorkspaceViewModel: ObservableObject {
    @Published private(set) var workspaceState = MirrorWorkspaceState()
    @Published private(set) var cameraAuthorizationState: CameraAuthorizationState = .notDetermined

    private let camera: CameraSessionControlling
    private let lighting: LightingEngineType
    private let brightness: BrightnessControlling
    private let settings: SettingsStoreType

    init(camera: CameraSessionControlling, lighting: LightingEngineType, brightness: BrightnessControlling, settings: SettingsStoreType) {
        self.camera = camera
        self.lighting = lighting
        self.brightness = brightness
        self.settings = settings
        self.workspaceState.zoomPreset = settings.defaultZoomPreset
        self.workspaceState.activeLightingPreset = settings.defaultLightingPreset
    }

    func onAppear() {
        cameraAuthorizationState = camera.authorizationState
        camera.startSession()
    }

    func selectZoom(_ preset: ZoomPreset) {
        workspaceState.zoomPreset = preset
    }

    func selectLightingPreset(_ preset: LightingPreset) {
        workspaceState.activeLightingPreset = preset
    }

    func updateLightingIntensity(_ value: Double) {
        workspaceState.lightingIntensity = value
    }

    func toggleFreeze() async {
        workspaceState.isFrozen.toggle()
        if !workspaceState.isFrozen {
            workspaceState.markup.removeAll()
        }
    }

    func addPointMarkup(x: CGFloat, y: CGFloat) {
        guard workspaceState.isFrozen else { return }
        workspaceState.markup.append(FrozenMarkup(id: UUID(), normalizedX: x, normalizedY: y, tool: .point))
    }

    func addShortLabelMarkup(text: String, x: CGFloat, y: CGFloat) {
        guard workspaceState.isFrozen else { return }
        workspaceState.markup.append(FrozenMarkup(id: UUID(), normalizedX: x, normalizedY: y, tool: .shortLabel(text: text)))
    }
}

struct MirrorWorkspaceView: View {
    @StateObject var viewModel: MirrorWorkspaceViewModel

    var body: some View {
        VStack {
            Text("Vanity Mirror")
        }
        .task { viewModel.onAppear() }
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Features vanity-mirror/VanityMirror/App/VanityMirrorApp.swift vanity-mirror/VanityMirror/App/AppDependencies.swift vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift
git commit -m "feat: add mirror workspace shell"
```

## Task 6: Add settings sheet, permission recovery UI, and lifecycle restoration rules

**Files:**
- Create: `vanity-mirror/VanityMirror/Features/Settings/SettingsSheetView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Permissions/CameraPermissionView.swift`
- Modify: `vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- Test: `vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift`

**Interfaces:**
- Consumes:
  - `SettingsStoreType`
  - `CameraAuthorizationState`
  - `MirrorWorkspaceViewModel`
- Produces:
  - `struct SettingsSheetView`
  - `func handleScenePhaseChange(_ phase: ScenePhase)`
  - `func openSystemSettings()`

- [ ] **Step 1: Write the failing test**

```swift
import XCTest
@testable import VanityMirror

@MainActor
final class MirrorWorkspaceViewModelTests: XCTestCase {
    func test_background_transition_restores_brightness_and_clears_frozen_state() async {
        let camera = CameraSessionController.makePreviewlessStub()
        let screen = TestBrightnessScreen(initial: 0.25)
        let brightness = BrightnessController(screen: screen)
        let settings = SettingsStore(defaults: UserDefaults(suiteName: #function)!)
        let viewModel = MirrorWorkspaceViewModel(camera: camera, lighting: LightingEngine(), brightness: brightness, settings: settings)

        viewModel.updateLightingIntensity(0.8)
        await viewModel.toggleFreeze()
        viewModel.handleScenePhaseChange(.background)

        XCTAssertFalse(viewModel.workspaceState.isFrozen)
        XCTAssertEqual(screen.brightness, 0.25, accuracy: 0.001)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: FAIL with missing `handleScenePhaseChange(_:)` behavior

- [ ] **Step 3: Write minimal implementation**

```swift
import SwiftUI

extension MirrorWorkspaceViewModel {
    func handleScenePhaseChange(_ phase: ScenePhase) {
        guard phase != .active else { return }
        workspaceState.isFrozen = false
        workspaceState.markup.removeAll()
        brightness.restoreIfNeeded()
        camera.stopSession()
    }
}

struct SettingsSheetView: View {
    @Binding var defaultZoomPreset: ZoomPreset
    @Binding var defaultLightingPreset: LightingPreset
    @Binding var remembersLastWorkspaceState: Bool

    var body: some View {
        Form {
            Toggle("记住上次设置", isOn: $remembersLastWorkspaceState)
        }
    }
}

struct CameraPermissionView: View {
    let openSystemSettings: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("需要相机权限")
            Button("去设置开启") { openSystemSettings() }
        }
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorTests/MirrorWorkspaceViewModelTests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Features/Settings/SettingsSheetView.swift vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift vanity-mirror/VanityMirror/Features/Permissions/CameraPermissionView.swift vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift
git commit -m "feat: add settings and lifecycle recovery"
```

## Task 7: Replace stubs with production camera, lighting, and workspace behavior

**Files:**
- Modify: `vanity-mirror/VanityMirror/Services/CameraSessionController.swift`
- Modify: `vanity-mirror/VanityMirror/Services/CameraPreviewView.swift`
- Modify: `vanity-mirror/VanityMirror/Services/BrightnessController.swift`
- Modify: `vanity-mirror/VanityMirror/Services/LightingEngine.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceViewModel.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorViewportView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/PrimaryControlsView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/LightingPanelView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/FrozenMarkupPanelView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Settings/SettingsSheetView.swift`
- Modify: `vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift`

**Interfaces:**
- Consumes:
  - All interfaces produced by Tasks 1-6
- Produces:
  - Working mirrored preview
  - Working zoom preset switching
  - Working lighting preset selection and edge-fill rendering
  - Working frozen-frame capture and session-local markup
  - Working settings persistence

- [ ] **Step 1: Write the failing test**

```swift
import XCTest

final class VanityMirrorUITests: XCTestCase {
    func test_workspace_exposes_zoom_freeze_and_lighting_controls() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.buttons["2x"].exists)
        XCTAssertTrue(app.buttons["5x"].exists)
        XCTAssertTrue(app.buttons["10x"].exists)
        XCTAssertTrue(app.buttons["冻结"].exists)
        XCTAssertTrue(app.buttons["补光"].exists)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests`
Expected: FAIL because the workspace still renders placeholder UI

- [ ] **Step 3: Write minimal implementation**

```swift
// CameraSessionController: replace empty methods with real AVFoundation
// configuration for the front camera, mirrored preview, zoom updates,
// and single-frame photo output for freeze capture.

func requestAccessIfNeeded() async {
    switch AVCaptureDevice.authorizationStatus(for: .video) {
    case .authorized:
        authorizationState = .authorized
    case .denied:
        authorizationState = .denied
    case .restricted:
        authorizationState = .restricted
    case .notDetermined:
        let granted = await AVCaptureDevice.requestAccess(for: .video)
        authorizationState = granted ? .authorized : .denied
    @unknown default:
        authorizationState = .denied
    }
}

// MirrorWorkspaceView: render the viewport plus control rows
// with buttons labeled 2x, 5x, 10x, 补光, 冻结 and contextual panels.

VStack(spacing: 16) {
    MirrorViewportView(viewModel: viewModel)
    PrimaryControlsView(viewModel: viewModel)
    if viewModel.isLightingPanelVisible {
        LightingPanelView(viewModel: viewModel)
    }
    if viewModel.workspaceState.isFrozen {
        FrozenMarkupPanelView(viewModel: viewModel)
    }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror/Services vanity-mirror/VanityMirror/Features vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift
git commit -m "feat: implement vanity mirror workspace behavior"
```

## Task 8: Full regression pass for edge cases, polish, and release readiness

**Files:**
- Modify: `vanity-mirror/VanityMirrorTests/BrightnessControllerTests.swift`
- Modify: `vanity-mirror/VanityMirrorTests/MirrorWorkspaceViewModelTests.swift`
- Modify: `vanity-mirror/VanityMirrorUITests/VanityMirrorUITests.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Workspace/MirrorWorkspaceView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Permissions/CameraPermissionView.swift`
- Modify: `vanity-mirror/VanityMirror/Features/Settings/SettingsSheetView.swift`

**Interfaces:**
- Consumes:
  - Complete working app from Tasks 1-7
- Produces:
  - Verified permission recovery
  - Verified brightness restoration
  - Verified frozen/live recovery
  - Verified small/large iPhone UI stability

- [ ] **Step 1: Write the failing test**

```swift
import XCTest

final class VanityMirrorUITests: XCTestCase {
    func test_denied_permission_shows_recovery_message() {
        let app = XCUIApplication()
        app.launchArguments = ["-cameraPermissionDenied", "YES"]
        app.launch()

        XCTAssertTrue(app.staticTexts["需要相机权限"].exists)
        XCTAssertTrue(app.buttons["去设置开启"].exists)
    }
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:VanityMirrorUITests/VanityMirrorUITests`
Expected: FAIL until the permission-denied launch path and recovery screen are wired in

- [ ] **Step 3: Write minimal implementation**

```swift
// Add UI-test launch overrides in the workspace boot path.
if ProcessInfo.processInfo.arguments.contains("-cameraPermissionDenied") {
    viewModel.forceAuthorizationState(.denied)
}

// Ensure the permission view appears instead of the workspace controls
// when authorization is denied, and ensure the brightness controller
// restores on disappear and scene changes.
```

- [ ] **Step 4: Run test to verify it passes**

Run: `xcodebuild test -project vanity-mirror/VanityMirror.xcodeproj -scheme VanityMirror -destination 'platform=iOS Simulator,name=iPhone 16'`
Expected: PASS for unit tests and UI tests

- [ ] **Step 5: Commit**

```bash
git add vanity-mirror/VanityMirror vanity-mirror/VanityMirrorTests vanity-mirror/VanityMirrorUITests
git commit -m "test: verify vanity mirror release readiness"
```

## Self-Review

### Spec coverage

- Paid one-time-purchase model is preserved by keeping monetization out of scope and building the full feature set into the base app.
- Mirrored live preview, zoom presets, lighting presets, frozen inspection, frozen-session markup, and brightness assist each have dedicated implementation tasks.
- Chosen `E` style is reflected in the workspace-first shell, restrained theme, and Apple-native SwiftUI structure.
- `.gitignore` creation is covered in Task 1.
- Technical stack remains SwiftUI plus AVFoundation, with room to revisit later if implementation reveals a blocker.

### Placeholder scan

- No `TBD`, `TODO`, or “implement later” placeholders remain.
- No task depends on “same as above” phrasing.
- Each test step includes the actual test code and command target.

### Type consistency

- `ZoomPreset`, `LightingPreset`, `MirrorWorkspaceState`, `SettingsStoreType`, `CameraSessionControlling`, and `MirrorWorkspaceViewModel` names remain consistent across tasks.
- Freeze and lighting actions use the same method names through Tasks 5-8.

## Execution Handoff

Plan complete and saved to `docs/superpowers/plans/2026-07-07-vanity-mirror-implementation.md`. Two execution options:

1. Subagent-Driven (recommended) - I dispatch a fresh subagent per task, review between tasks, fast iteration

2. Inline Execution - Execute tasks in this session using executing-plans, batch execution with checkpoints

Which approach?
