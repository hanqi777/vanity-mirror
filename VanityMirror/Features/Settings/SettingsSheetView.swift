import SwiftUI

struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var defaultZoomPreset: ZoomPreset
    @Binding var defaultLightingPreset: LightingPreset
    @Binding var remembersLastWorkspaceState: Bool

    var body: some View {
        NavigationStack {
            Form {
                Section("默认缩放") {
                    Picker("默认缩放", selection: $defaultZoomPreset) {
                        ForEach(ZoomPreset.allCases, id: \.rawValue) { preset in
                            Text(preset.label).tag(preset)
                        }
                    }
                    .labelsHidden()
                    .pickerStyle(.segmented)
                    .accessibilityIdentifier("settings.defaultZoom.segmentedControl")
                }

                Section("默认补光") {
                    Picker(
                        "默认补光",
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

                Section {
                    Toggle("记住上次设置", isOn: $remembersLastWorkspaceState)
                        .accessibilityIdentifier("settings.rememberLastState.toggle")
                } footer: {
                    Text("只影响下一次进入工作区时的默认值，不覆盖当前会话中的实时缩放与补光选择。")
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                    .accessibilityIdentifier("settings.done.button")
                }
            }
        }
    }
}
