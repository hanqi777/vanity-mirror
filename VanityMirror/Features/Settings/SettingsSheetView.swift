import SwiftUI

struct SettingsSheetView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var defaultZoomPreset: ZoomPreset
    @Binding var defaultLightingPreset: LightingPreset
    @Binding var remembersLastWorkspaceState: Bool
    @State private var showingRatingPlaceholder = false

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
                    Text("开启后会恢复上次使用的缩放、补光预设和亮度强度；冻结画面与标记仍只保留在当前会话。")
                }

                Section {
                    Text("Vanity Mirror 仅在本机使用相机画面，不会上传或保存实时预览。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("settings.privacy.note")

                    Button("评分与反馈") {
                        showingRatingPlaceholder = true
                    }
                    .accessibilityIdentifier("settings.rating.button")
                } header: {
                    Text("隐私与支持")
                } footer: {
                    Text("评分入口占位，后续可接入 App Store 原生评分流程。")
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
            .alert("评分与反馈", isPresented: $showingRatingPlaceholder) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text("这里预留给系统评分或反馈入口。")
            }
        }
    }
}
