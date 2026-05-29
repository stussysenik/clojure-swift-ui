import SwiftUI
import MetalKit
import MetalKit

struct SpatialFieldView: View {
    @ObservedObject var viewModel: SpatialViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Scalar Field Visualization")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            
            if viewModel.fieldData.isEmpty {
                placeholderView
            } else {
                fieldVisualization
            }
            
            fieldControls
        }
        .padding()
        .onAppear {
            Task { await viewModel.fetchField() }
        }
    }
    
    private var placeholderView: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Color.white.opacity(0.05))
            .overlay {
                Text("Connect to load field data")
                    .foregroundStyle(.gray)
            }
    }
    
    private var fieldVisualization: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let nx = viewModel.fieldDimensions.nx
                let ny = viewModel.fieldDimensions.ny
                let cellWidth = size.width / CGFloat(nx)
                let cellHeight = size.height / CGFloat(ny)
                
                for (i, value) in viewModel.fieldData.enumerated() {
                    let ix = i % nx
                    let iy = i / nx
                    let x = CGFloat(ix) * cellWidth
                    let y = CGFloat(iy) * cellHeight
                    
                    let normalized = min(max(value, 0), 1)
                    let color = Color(
                        red: normalized * 0.2,
                        green: normalized * 0.5 + 0.3,
                        blue: normalized * 0.8 + 0.2
                    )
                    
                    let rect = CGRect(x: x, y: y, width: cellWidth, height: cellHeight)
                    context.fill(Path(rect), with: .color(color))
                }
            }
        }
        .background(Color.black.opacity(0.3))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var fieldControls: some View {
        HStack(spacing: 12) {
            Button("Regenerate") {
                Task { await viewModel.fetchField() }
            }
            .buttonStyle(NeonButtonStyle())
        }
    }
}

struct NeonButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 12, weight: .medium))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                LinearGradient(
                    colors: [Color.cyan.opacity(0.6), Color.purple.opacity(0.6)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(Capsule())
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
    }
}

#Preview {
    SpatialFieldView(viewModel: SpatialViewModel())
        .background(Color(red: 0.05, green: 0.05, blue: 0.08))
}