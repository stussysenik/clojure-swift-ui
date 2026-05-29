import Foundation
import Combine
import simd

func makeIdentityDouble4x4() -> simd_double4x4 {
    return simd_double4x4(
        SIMD4<Double>(1, 0, 0, 0),
        SIMD4<Double>(0, 1, 0, 0),
        SIMD4<Double>(0, 0, 1, 0),
        SIMD4<Double>(0, 0, 0, 1)
    )
}

@MainActor
class SpatialViewModel: ObservableObject {
    @Published var isConnected = false
    @Published var isLoading = false
    @Published var backendURL = "http://localhost:3000"
    @Published var errorMessage: String?
    
    // Field data
    @Published var fieldData: [Double] = []
    @Published var fieldDimensions: (nx: Int, ny: Int) = (20, 20)
    
    // Grid animation data
    @Published var gridVertices: [SIMD3<Float>] = []
    @Published var gridDimensions: (nx: Int, ny: Int) = (20, 20)
    @Published var animationTime: Double = 0
    
    // Transform data
    @Published var transformMatrix: simd_double4x4 = makeIdentityDouble4x4()
    
    private var cancellables = Set<AnyCancellable>()
    private var animationTimer: Timer?
    
    init() {
        startAnimationLoop()
    }
    
    func connect() {
        Task {
            await fetchIdentity()
            isConnected = true
        }
    }
    
    func disconnect() {
        isConnected = false
        stopAnimation()
    }
    
    private func startAnimationLoop() {
        animationTimer = Timer.scheduledTimer(withTimeInterval: 1.0/60.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.animationTime += 0.016
                if self?.isConnected == true {
                    await self?.fetchAnimatedGrid()
                }
            }
        }
    }
    
    private func stopAnimation() {
        animationTimer?.invalidate()
        animationTimer = nil
    }
    
    // MARK: - API Calls
    
    func fetchIdentity() async {
        await fetch(endpoint: "/api/identity") { [weak self] data in
            if let matrix = data["matrix"] as? [Double] {
                self?.transformMatrix = self?.createMatrix(from: matrix) ?? makeIdentityDouble4x4()
            }
        }
    }
    
    func fetchTransform(tx: Double, ty: Double, tz: Double, rx: Double, ry: Double, rz: Double, sx: Double, sy: Double, sz: Double) async {
        let params = "tx=\(tx)&ty=\(ty)&tz=\(tz)&rx=\(rx)&ry=\(ry)&rz=\(rz)&sx=\(sx)&sy=\(sy)&sz=\(sz)"
        await fetch(endpoint: "/api/transform?\(params)") { [weak self] data in
            if let matrix = data["matrix"] as? [Double] {
                self?.transformMatrix = self?.createMatrix(from: matrix) ?? makeIdentityDouble4x4()
            }
        }
    }
    
    func fetchField(nx: Int = 20, ny: Int = 20, cx: Double = 10, cy: Double = 10, sigma: Double = 5) async {
        let params = "nx=\(nx)&ny=\(ny)&cx=\(cx)&cy=\(cy)&sigma=\(sigma)"
        await fetch(endpoint: "/api/field?\(params)") { [weak self] data in
            if let field = data["field"] as? [Double] {
                self?.fieldData = field
            }
            if let dims = data["dimensions"] as? [String: Int] {
                self?.fieldDimensions = (dims["nx"] ?? 20, dims["ny"] ?? 20)
            }
        }
    }
    
    func fetchAnimatedGrid(nx: Int = 20, ny: Int = 20, spacing: Double = 1.0, amplitude: Double = 1.0, frequency: Double = 0.5) async {
        let params = "nx=\(nx)&ny=\(ny)&spacing=\(spacing)&t=\(animationTime)&amp=\(amplitude)&freq=\(frequency)"
        await fetch(endpoint: "/api/grid/animated?\(params)") { [weak self] data in
            guard let self = self else { return }
            if let vertices = data["vertices"] as? [Double] {
                self.gridVertices = self.parseVertices(vertices)
            }
            if let dims = data["dimensions"] as? [String: Int] {
                self.gridDimensions = (dims["nx"] ?? 20, dims["ny"] ?? 20)
            }
        }
    }
    
    private func fetch(endpoint: String, completion: @escaping ([String: Any]) -> Void) async {
        guard let url = URL(string: backendURL + endpoint) else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    completion(json)
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func createMatrix(from arr: [Double]) -> simd_double4x4 {
        guard arr.count == 16 else { return makeIdentityDouble4x4() }
        
        let c0 = SIMD4<Double>(arr[0], arr[1], arr[2], arr[3])
        let c1 = SIMD4<Double>(arr[4], arr[5], arr[6], arr[7])
        let c2 = SIMD4<Double>(arr[8], arr[9], arr[10], arr[11])
        let c3 = SIMD4<Double>(arr[12], arr[13], arr[14], arr[15])
        
        return simd_double4x4(columns: (c0, c1, c2, c3))
    }
    
    private func parseVertices(_ arr: [Double]) -> [SIMD3<Float>] {
        var result: [SIMD3<Float>] = []
        for i in stride(from: 0, to: arr.count - 2, by: 3) {
            let v = SIMD3<Float>(Float(arr[i]), Float(arr[i+1]), Float(arr[i+2]))
            result.append(v)
        }
        return result
    }
}