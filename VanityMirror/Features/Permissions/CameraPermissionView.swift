import SwiftUI

struct CameraPermissionView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("Camera Access Needed")
                .font(.headline)
            Text("Allow camera access to use the mirror workspace.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
