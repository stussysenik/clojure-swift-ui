import SwiftUI

struct TransformControlView: View {
    @ObservedObject var viewModel: SpatialViewModel
    
    @State private var translateX: Double = 0
    @State private var translateY: Double = 0
    @State private var translateZ: Double = 0
    @State private var rotateX: Double = 0
    @State private var rotateY: Double = 0
    @State private var rotateZ: Double = 0
    @State private var scaleX: Double = 1
    @State private var scaleY: Double = 1
    @State private var scaleZ: Double = 1
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Spatial Transform Controls")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            
            transformSliders
            
            applyButton
            
            matrixPreview
        }
        .padding()
    }
    
    private var transformSliders: some View {
        VStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Translation")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.cyan)
                HStack {
                    Slider(value: $translateX, in: -50...50) { Text("X") }
                    Slider(value: $translateY, in: -50...50) { Text("Y") }
                    Slider(value: $translateZ, in: -50...50) { Text("Z") }
                }
                .tint(.cyan)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Rotation (radians)")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.purple)
                HStack {
                    Slider(value: $rotateX, in: -Double.pi...Double.pi) { Text("X") }
                    Slider(value: $rotateY, in: -Double.pi...Double.pi) { Text("Y") }
                    Slider(value: $rotateZ, in: -Double.pi...Double.pi) { Text("Z") }
                }
                .tint(.purple)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Scale")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.orange)
                HStack {
                    Slider(value: $scaleX, in: 0.1...3) { Text("X") }
                    Slider(value: $scaleY, in: 0.1...3) { Text("Y") }
                    Slider(value: $scaleZ, in: 0.1...3) { Text("Z") }
                }
                .tint(.orange)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var applyButton: some View {
        Button(action: applyTransform) {
            HStack {
                Image(systemName: "arrow.triangle.2.circlepath")
                Text("Compute Transform")
            }
            .font(.system(size: 14, weight: .semibold))
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    colors: [.cyan, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(Capsule())
        }
    }
    
    private var matrixPreview: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("4x4 Matrix (from Fortran)")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.gray)
            
            Text(viewModel.transformMatrixDescription)
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.white.opacity(0.8))
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.black.opacity(0.3))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
    
    private func applyTransform() {
        Task {
            await viewModel.fetchTransform(
                tx: translateX, ty: translateY, tz: translateZ,
                rx: rotateX, ry: rotateY, rz: rotateZ,
                sx: scaleX, sy: scaleY, sz: scaleZ
            )
        }
    }
}

extension SpatialViewModel {
    var transformMatrixDescription: String {
        let m = transformMatrix
        return """
        [\(String(format: "%.2f", m.columns.0.x)), \(String(format: "%.2f", m.columns.1.x)), \(String(format: "%.2f", m.columns.2.x)), \(String(format: "%.2f", m.columns.3.x))]
        [\(String(format: "%.2f", m.columns.0.y)), \(String(format: "%.2f", m.columns.1.y)), \(String(format: "%.2f", m.columns.2.y)), \(String(format: "%.2f", m.columns.3.y))]
        [\(String(format: "%.2f", m.columns.0.z)), \(String(format: "%.2f", m.columns.1.z)), \(String(format: "%.2f", m.columns.2.z)), \(String(format: "%.2f", m.columns.3.z))]
        [\(String(format: "%.2f", m.columns.0.w)), \(String(format: "%.2f", m.columns.1.w)), \(String(format: "%.2f", m.columns.2.w)), \(String(format: "%.2f", m.columns.3.w))]
        """
    }
}

#Preview {
    TransformControlView(viewModel: SpatialViewModel())
        .background(Color(red: 0.05, green: 0.05, blue: 0.08))
}