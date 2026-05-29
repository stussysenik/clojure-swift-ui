import SwiftUI
import simd

struct AnimatedGridView: View {
    @ObservedObject var viewModel: SpatialViewModel
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Animated Grid (Canvas)")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            
            gridCanvas
                .frame(height: 250)
                .background(Color.black.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            Text("Wave animated via Fortran compute")
                .font(.system(size: 11))
                .foregroundStyle(.gray)
        }
        .padding()
        .onAppear {
            Task { await viewModel.fetchAnimatedGrid() }
        }
    }
    
    private var gridCanvas: some View {
        GeometryReader { geo in
            Canvas { context, size in
                let nx = viewModel.gridDimensions.nx
                let ny = viewModel.gridDimensions.ny
                guard nx > 0, ny > 0 else { return }
                
                let cellWidth = size.width / CGFloat(nx)
                let cellHeight = size.height / CGFloat(ny)
                
                for (i, vertex) in viewModel.gridVertices.enumerated() {
                    let ix = i % nx
                    let iy = i / nx
                    let x = CGFloat(ix) * cellWidth + cellWidth / 2
                    let y = CGFloat(iy) * cellHeight + cellHeight / 2
                    
                    let normalizedHeight = min(max(Float(vertex.z) * 0.5 + 0.5, 0), 1)
                    let color = Color(
                        red: Double(0.1 + normalizedHeight * 0.8),
                        green: Double(0.4 - normalizedHeight * 0.1),
                        blue: Double(0.8 - normalizedHeight * 0.3)
                    )
                    
                    let radius = 4 + CGFloat(normalizedHeight) * 6
                    let point = CGPoint(x: x, y: y)
                    context.fill(
                        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                        with: .color(color)
                    )
                }
            }
        }
    }
}

#Preview {
    AnimatedGridView(viewModel: SpatialViewModel())
        .background(Color(red: 0.05, green: 0.05, blue: 0.08))
}