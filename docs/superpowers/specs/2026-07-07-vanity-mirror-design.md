# Vanity Mirror Design

## Summary

Vanity Mirror is a paid iOS app that turns the front-facing camera into a premium, professional beauty mirror. The app ships as a one-time purchase with the full feature set unlocked from day one. The first release centers on a single mirror workspace with six required capabilities: mirrored live preview, digital zoom, lighting presets, frozen frame inspection, lightweight markup on frozen frames, and edge-fill illumination with temporary screen-brightness assist.

## Product Goals

- Deliver a paid iOS utility that feels premium, stable, and worth buying immediately.
- Make touch-up and detail inspection faster than using the default Camera app.
- Keep the interface obvious on first launch while still feeling refined and feminine.
- Prioritize stability, predictable state transitions, and low-friction repeat use over novelty.

## Audience

- Women using their phone as a compact makeup mirror while commuting, at work, in restaurants, in a car, or before going out.
- Users who care about both precision and presentation: they want flattering light, but they also need to inspect eyeliner edges, lashes, lip lines, and symmetry.

## Design Direction

### Chosen UI Language

The product uses the approved `E` direction: Apple-native premium utility.

Core characteristics:

- Clean, calm, high-trust iOS visual language
- Neutral cool surfaces with restrained highlights
- Large live mirror viewport as the dominant element
- Minimal chrome and compact controls
- Elegant, feminine polish without drifting into beauty-campaign styling

### Visual Principles

- The app should feel like a serious paid tool, not a filter toy.
- The mirror viewport is always the hero; controls must never overpower it.
- Keep layout density compact but breathable.
- Use state clarity over decoration. Active zoom, active light preset, and frozen state must always be obvious.
- Favor stable bottom-thumb controls over multi-page navigation.

## Information Architecture

The first release uses one primary surface and one lightweight secondary surface.

### 1. Mirror Workspace

The main screen opens directly into the mirror tool.

Structure:

- Top strip:
  - Minimal status feel
  - Settings entry
  - One secondary utility entry reserved for a short help sheet
- Main viewport:
  - Front camera mirrored live preview
  - Edge illumination frame when lighting is active
  - Frozen-state overlay when capture is paused
  - Markup layer only while frozen
- Bottom primary control row:
  - Zoom presets
  - Lighting entry
  - Freeze toggle
- Bottom secondary control panel:
  - Expands contextually
  - Shows lighting presets and brightness slider when lighting is active
  - Shows markup tools when frozen

### 2. Settings Sheet

Presented as a sheet, not a separate deep page.

Contents:

- Default zoom preset
- Default lighting preset
- Remember last-used state toggle
- Mirror behavior stays fixed as mirrored in v1 and is not user-configurable
- Privacy / camera explanation
- Rate app entry

This keeps the user inside the tool flow instead of turning the product into a multi-page app.

## Core Features

All six requested features are first-release requirements.

### 1. Mirrored Front Preview

- Launch directly into front camera preview.
- Preview uses mirrored presentation so it behaves like a real mirror.
- Permission failure must show a dedicated recovery state with a settings shortcut.
- Foreground/background transitions must restore the session cleanly.

### 2. Digital Zoom

First release presets:

- `2x`
- `5x`
- `10x`

Behavior:

- Presets switch immediately.
- Current zoom is always visible.
- 2x supports full-face touch-ups.
- 5x supports eye and line-detail work.
- 10x supports close inspection of precision areas.

### 3. Lighting Presets

Lighting is implemented through on-screen illumination, not the torch.

System:

- Temporary screen-brightness assist
- Edge illumination frame around the mirror viewport
- Preset-based tinting plus adjustable intensity

Approved preset set:

- `原生自然`
- `柔肤暖杏`
- `冷瓷净白`
- `晨雾柔粉`
- `夜镜高亮`

Optional future-retained preset:

- `香槟日光`

Preset intent:

- `原生自然`: default truthful mirror light
- `柔肤暖杏`: softer warm skin tone support
- `冷瓷净白`: crisp detail inspection light
- `晨雾柔粉`: flattering premium vanity mood light
- `夜镜高亮`: dark-environment assist without harsh overexposure

Implementation requirement:

- Presets are modeled as data, not hard-coded button logic, so the project can add or remove options later without restructuring the UI.

### 4. Frozen Frame Inspection

- Tapping freeze pauses the current frame for detailed inspection.
- Frozen state must be visually unmistakable.
- Returning to live preview must be direct and predictable.

### 5. Markup on Frozen Frames

Scope is intentionally lightweight for release one.

Supported markup:

- Point markers
- Short annotation labels

Constraints:

- Markup exists only during the current frozen session.
- No full drawing system
- No asset export or save-to-library workflow in v1

### 6. Edge Fill and Brightness Assist

- When lighting is active, the mirror viewport receives a soft edge illumination frame.
- System brightness is temporarily elevated for usability.
- Original brightness must be restored when lighting ends, the app exits, or the app moves away from active use.

## Interaction Model

Primary task flow:

1. Open app into live mirror
2. Adjust zoom and light
3. Freeze frame when detail inspection is needed
4. Add quick markup when comparison notes are needed
5. Return to live mirror

Interaction rules:

- Live mirror is the default home state.
- Secondary controls are contextual and collapsed by default.
- Frozen mode changes tool availability in a clear, consistent way.
- No hidden expert gestures are required for first-release success.

## Error Handling and Edge Cases

### Camera Permission

- Never show a blank or dead workspace when permission is denied.
- Provide clear explanation and a direct route to system settings.

### Session Recovery

- Camera must resume correctly after backgrounding or interruption.
- If recovery takes a moment, communicate that state clearly.

### Frozen vs Live State Rules

- User must always know whether they are in live view or frozen view.
- State-dependent actions must be consistent; no ambiguous hybrid mode.

### Brightness Restoration

- Temporary brightness changes must always restore to the original user level.
- Restoration must also happen on app exit or interruption.

### Device Coverage

- Layout must work on smaller iPhones and larger iPhones.
- Controls cannot collide with safe areas or become difficult to tap.

### Performance and Thermal Behavior

- No obvious stutter while previewing
- No flashing while switching zoom
- Lighting overlays must stay lightweight
- Release one avoids heavy visual effects that risk heat or dropped frames

## Acceptance Criteria

The release is considered shippable only if all of the following are true:

- Camera permission grant, denial, and re-enable flow work correctly
- Front mirrored preview is stable and does not black-screen, freeze, or crash
- 2x, 5x, and 10x all switch accurately and show correct active state
- All approved lighting presets apply correctly
- Brightness slider updates lighting in real time
- Freeze and unfreeze behavior is stable and clear
- Markup works only in frozen mode and does not corrupt state
- Edge illumination and brightness assist both work and cleanly restore afterward
- Layout is usable across small and large iPhones
- Extended use does not introduce major frame drops, thermal spikes, or state corruption
- No P0 issues remain, including crashes, black screens, dead controls, or broken state transitions

## Technical Architecture

Initial stack decision:

- `SwiftUI` for UI composition and state-driven screen structure
- `AVFoundation` for camera session, preview, zoom handling, and frozen frame capture

This stack is intentionally provisional in the sense agreed with the user: it is the default path, and can be adjusted later if implementation realities require it.

### Proposed Modules

#### CameraSession

Responsibilities:

- Camera permission
- Session startup and shutdown
- Front camera mirrored preview
- Zoom switching
- Frozen frame capture

#### MirrorWorkspace

Responsibilities:

- Main screen composition
- Live/frozen state coordination
- Top strip and bottom controls
- Contextual secondary control presentation

#### LightingEngine

Responsibilities:

- Lighting preset definitions
- Intensity control
- Edge illumination appearance
- Temporary brightness elevation and restoration

#### FreezeMarkup

Responsibilities:

- Frozen-session marker placement
- Short label rendering
- Session-local annotation state

#### SettingsStore

Responsibilities:

- Default preset preferences
- Last-used state persistence if enabled
- Lightweight local configuration

## Testing Strategy

### Unit Tests

Cover:

- Lighting preset model behavior
- State transition rules
- Brightness restoration behavior
- Settings persistence

### UI Tests

Cover:

- Permission flow
- Live workspace launch
- Zoom preset switching
- Lighting preset selection
- Freeze and resume
- Settings updates

### Device Validation

Manual validation focuses on:

- Small and large iPhone layouts
- Camera recovery after interruptions
- Brightness restoration correctness
- Thermal and frame-rate stability during longer sessions

## Implementation Phases

1. Project skeleton, UI tokens, and base workspace shell
2. Camera preview and mirrored live workspace
3. Zoom system and lighting system
4. Freeze state and lightweight markup
5. Settings, edge cases, and recovery logic
6. Testing, polish, and App Store readiness

## Git Preparation

Before the user uploads the project to git, the implementation should include a project-level `.gitignore`.

Minimum intent:

- Ignore Xcode user state and derived artifacts
- Ignore build outputs
- Ignore local temporary brainstorming artifacts such as `.superpowers/`

The user will handle the actual git upload manually.

## Scope Boundaries

Explicitly out of scope for v1:

- Subscription or in-app purchase flows
- Save/export/share annotated frames
- Advanced drawing tools
- Photo library integration
- Complex tutorial onboarding
- Cross-platform support beyond iPhone-focused iOS release

## Next Step

After user review of this spec, generate a detailed implementation plan and then begin the project build.
