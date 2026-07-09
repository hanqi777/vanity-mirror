import SwiftUI

struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var defaultZoomPreset: ZoomPreset
    @Binding var defaultLightingPreset: LightingPreset
    @Binding var preferredAppLanguage: AppLanguage
    @Binding var remembersLastWorkspaceState: Bool
    @State private var showingRatingPlaceholder = false

    var body: some View {
        NavigationStack {
            Form {
                Section(L10n.defaultZoom) {
                    Picker(L10n.defaultZoom, selection: $defaultZoomPreset) {
                        ForEach(ZoomPreset.allCases, id: \.rawValue) { preset in
                            Text(preset.label).tag(preset)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    .accessibilityIdentifier("settings.defaultZoom.segmentedControl")
                }

                Section(L10n.defaultLighting) {
                    Picker(
                        L10n.defaultLighting,
                        selection: Binding(
                            get: { defaultLightingPreset.id },
                            set: { selectedID in
                                guard let preset = LightingPreset.releaseOneCatalog.first(where: { $0.id == selectedID }) else {
                                    return
                                }
                                defaultLightingPreset = preset
                            }
                        )
                    ) {
                        ForEach(LightingPreset.releaseOneCatalog) { preset in
                            Text(preset.name).tag(preset.id)
                        }
                    }
                    .labelsHidden()
                    .accessibilityIdentifier("settings.defaultLighting.picker")
                }

                Section(L10n.appLanguage) {
                    Picker(L10n.appLanguage, selection: $preferredAppLanguage) {
                        Text(L10n.languageSystem).tag(AppLanguage.system)
                        Text(L10n.languageChinese).tag(AppLanguage.chinese)
                        Text(L10n.languageEnglish).tag(AppLanguage.english)
                    }
                    .accessibilityIdentifier("settings.appLanguage.picker")
                }

                Section {
                    Toggle(L10n.rememberLastState, isOn: $remembersLastWorkspaceState)
                        .accessibilityIdentifier("settings.rememberLastState.toggle")
                } footer: {
                    Text(L10n.rememberLastStateFooter)
                }

                Section {
                    Text(L10n.privacyNote)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("settings.privacy.note")

                    Button(L10n.feedback) {
                        showingRatingPlaceholder = true
                    }
                    .accessibilityIdentifier("settings.rating.button")
                } header: {
                    Text(L10n.privacySupport)
                } footer: {
                    Text(L10n.feedbackFooter)
                }
            }
            .navigationTitle(L10n.settings)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L10n.done) {
                        dismiss()
                    }
                    .accessibilityIdentifier("settings.done.button")
                }
            }
            .alert(L10n.feedbackAlertTitle, isPresented: $showingRatingPlaceholder) {
                Button(L10n.understood, role: .cancel) {}
            } message: {
                Text(L10n.feedbackAlertMessage)
            }
        }
    }
}
