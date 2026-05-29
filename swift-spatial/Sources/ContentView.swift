import SwiftUI
import MetalKit

struct ContentView: View {
    @StateObject private var viewModel = SpatialViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerView
                
                TabView(selection: $selectedTab) {
                    SpatialFieldView(viewModel: viewModel)
                        .tag(0)
                    
                    AnimatedGridView(viewModel: viewModel)
                        .tag(1)
                    
                    TransformControlView(viewModel: viewModel)
                        .tag(2)
                }
                .tabViewStyle(.automatic)
                
                connectionStatusView
            }
            .background(Color(red: 0.05, green: 0.05, blue: 0.08))
        }
        .preferredColorScheme(.dark)
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Spatial Engine")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Clojure → Fortran → SwiftUI")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.gray)
            }
            
            Spacer()
            
            Button(action: { viewModel.connect() }) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(viewModel.isConnected ? Color.green : Color.red)
                        .frame(width: 8, height: 8)
                    Text(viewModel.isConnected ? "Connected" : "Connect")
                        .font(.system(size: 12, weight: .medium))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(red: 0.08, green: 0.08, blue: 0.12))
    }
    
    private var connectionStatusView: some View {
        HStack {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 10))
                .foregroundStyle(.gray)
            Text("Backend: \(viewModel.backendURL)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(.gray)
            Spacer()
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(0.6)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color(red: 0.05, green: 0.05, blue: 0.08))
    }
}

#Preview {
    ContentView()
}