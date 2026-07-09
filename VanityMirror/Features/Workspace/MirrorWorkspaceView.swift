import SwiftUI

struct MirrorWorkspaceView: View {
    @StateObject private var viewModel: MirrorWorkspaceViewModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var isShowingSettings = false

    init(viewModel: MirrorWorkspaceViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let topInset = geometry.safeAreaInsets.top
                let bottomInset = geometry.safeAreaInsets.bottom
                let horizontalPadding: CGFloat = 18
                let availableWidth = max(geometry.size.width - (horizontalPadding * 2), 280)
                let contentWidth = min(availableWidth, 540)
                let compactHeight = geometry.size.height < 760
                let cameraWidth = min(contentWidth, compactHeight ? 388 : 456)

                ZStack {
                    workspaceBackground.ignoresSafeArea()

                    if showsCameraPermissionRecovery {
                        CameraPermissionView(openSystemSettings: viewModel.openSystemSettings)
                            .frame(maxWidth: min(contentWidth, 420))
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .padding(.horizontal, horizontalPadding)
                    } else {
                        VStack(spacing: compactHeight ? 6 : 8) {
                            header
                                .padding(.top, max(topInset - 2, 0))

                            MirrorViewportView(viewModel: viewModel)
                                .frame(width: cameraWidth)

                            Spacer(minLength: 0)

                            VStack(spacing: compactHeight ? 4 : 6) {
                                PrimaryControlsView(viewModel: viewModel)
                                    .frame(maxWidth: contentWidth)

                                LightingPanelView(viewModel: viewModel)
                                    .frame(maxWidth: contentWidth)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                        .padding(.horizontal, horizontalPadding)
                        .padding(.bottom, max(bottomInset, 10))
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .environment(\.locale, Locale(identifier: viewModel.preferredAppLanguage.localeCode ?? Locale.preferredLanguages.first ?? "en"))
        .task {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.handleScenePhaseChange(.background)
        }
        .onChange(of: scenePhase) { newPhase in
            viewModel.handleScenePhaseChange(newPhase)
        }
        .sheet(isPresented: $isShowingSettings) {
            SettingsSheetView(
                defaultZoomPreset: Binding(
                    get: { viewModel.defaultZoomPreset },
                    set: { viewModel.setDefaultZoomPreset($0) }
                ),
                defaultLightingPreset: Binding(
                    get: { viewModel.defaultLightingPreset },
                    set: { viewModel.setDefaultLightingPreset($0) }
                ),
                preferredAppLanguage: Binding(
                    get: { viewModel.preferredAppLanguage },
                    set: { viewModel.setPreferredAppLanguage($0) }
                ),
                remembersLastWorkspaceState: Binding(
                    get: { viewModel.remembersLastWorkspaceState },
                    set: { viewModel.setRemembersLastWorkspaceState($0) }
                )
            )
            .environment(\.locale, Locale(identifier: viewModel.preferredAppLanguage.localeCode ?? Locale.preferredLanguages.first ?? "en"))
        }
    }

    private var header: some View {
        ZStack {
            VStack(spacing: 0) {
                Text(L10n.appName)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.white)

                Text(L10n.appSubtitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white.opacity(0.72))

                Text(L10n.mirrorValueSummary)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.58))
                    .padding(.top, 4)
            }

            HStack {
                Spacer()

                Button {
                    isShowingSettings = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Theme.deepShellColor, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .accessibilityIdentifier("workspace.settings.button")
                .buttonStyle(.plain)
                .overlay {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Theme.strokeColor, lineWidth: 1)
                }
            }
        }
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity, alignment: .top)
    }

    private var showsCameraPermissionRecovery: Bool {
        ProcessInfo.processInfo.arguments.contains("-cameraPermissionDenied")
            || viewModel.cameraAuthorizationState == .denied
            || viewModel.cameraAuthorizationState == .restricted
    }

    private var workspaceBackground: some View {
        let tint = Color(hex: viewModel.workspaceState.activeLightingPreset.tintHex)
        let intensity = max(viewModel.workspaceState.lightingIntensity, 0.62)

        return ZStack {
            tint
                .opacity(0.9 + intensity * 0.08)

            LinearGradient(
                colors: [
                    .white.opacity(0.16 + intensity * 0.2),
                    tint.opacity(0.3 + intensity * 0.36),
                    tint.opacity(0.22 + intensity * 0.18),
                    .black.opacity(0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )

            RadialGradient(
                colors: [
                    .white.opacity(0.28 + intensity * 0.24),
                    tint.opacity(0.32 + intensity * 0.28),
                    .clear
                ],
                center: .top,
                startRadius: 30,
                endRadius: 380
            )

            RadialGradient(
                colors: [
                    .white.opacity(0.12 + intensity * 0.14),
                    tint.opacity(0.18 + intensity * 0.24),
                    .clear
                ],
                center: .center,
                startRadius: 60,
                endRadius: 560
            )
        }
    }
}
