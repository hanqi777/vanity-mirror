import SwiftUI

struct CameraPermissionView: View {
    let openSystemSettings: () -> Void

    var body: some View {
        VStack {
            Spacer(minLength: 0)

            VStack(spacing: 16) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.secondary)

                Text("需要相机权限")
                    .font(.headline)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("cameraPermission.title")

                Text("请在系统设置中允许相机访问，才能继续使用镜像工作区。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("cameraPermission.message")

                Button("去设置开启") {
                    openSystemSettings()
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("cameraPermission.openSettings.button")
            }
            .frame(maxWidth: 320)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
