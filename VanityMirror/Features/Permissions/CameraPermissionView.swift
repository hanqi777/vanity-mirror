import SwiftUI

struct CameraPermissionView: View {
    let openSystemSettings: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Text("需要相机权限")
                .font(.headline)
            Text("请在系统设置中允许相机访问，才能继续使用镜像工作区。")
                .font(.subheadline)
                .multilineTextAlignment(.center)

            Button("去设置开启") {
                openSystemSettings()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
