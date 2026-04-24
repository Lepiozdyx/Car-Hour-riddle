import SwiftUI
import Combine

struct HomeView: View {
    var onPlay: () -> Void = {}
    
    @State private var showSettings = false
    @State var showInstructions: Bool = false
    @State var showPlay = false
    
    @State private var now = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let neonRed = Color(red: 0.9, green: 0.15, blue: 0.15)
    private let neonBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
    
    private var dateTimeString: String {
        let f = DateFormatter()
        f.dateFormat = "MM/dd/yyyy, HH:mm:ss"
        return f.string(from: now)
    }
    
    var body: some View {
        ZStack {
            // Camera overlay corners
            VStack {
                HStack {
                    cameraCorner(neonRed)
                    Spacer()
                    cameraCorner(neonRed).rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                }
                Spacer()
                HStack {
                    cameraCorner(neonRed).rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))
                    Spacer()
                    cameraCorner(neonRed).rotation3DEffect(.degrees(180), axis: (x: 1, y: 1, z: 0))
                }
            }
            .padding(12)
            .ignoresSafeArea()
            
            // Timestamp
            VStack {
                HStack {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(neonRed)
                            .frame(width: 7, height: 7)
                            .shadow(color: neonRed, radius: 4)
                        Text(dateTimeString)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    Spacer()
                }
                .padding(.horizontal, 22)
                .padding(.top, 52)
                
                Spacer()
            }
            
            // Main content
            VStack(spacing: 0) {
                Spacer()
                
                // Icons
                ZStack {
                    // Camera icon (top right)
                    Image(systemName: "camera")
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(neonBlue)
                        .offset(x: 28, y: -18)
                    
                    // Car icon
                    Image(systemName: "car")
                        .font(.system(size: 44, weight: .thin))
                        .foregroundColor(neonRed)
                }
                .padding(.bottom, 20)
                
                // Title
                VStack(spacing: 0) {
                    Text("CAR HOUR")
                        .font(.system(size: 46, weight: .black, design: .default))
                        .tracking(4)
                        .foregroundColor(.white)
                    
                    Text("RIDDLE")
                        .font(.system(size: 46, weight: .black, design: .default))
                        .tracking(6)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [neonRed, Color(red: 0.7, green: 0.2, blue: 0.9), neonBlue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                }
                .padding(.bottom, 16)
                
                // Tagline
                HStack(spacing: 8) {
                    Text("IDENTIFY")
                    Circle().fill(.white.opacity(0.5)).frame(width: 4, height: 4)
                    Text("MATCH")
                    Circle().fill(.white.opacity(0.5)).frame(width: 4, height: 4)
                    Text("WIN")
                }
                .font(.system(size: 14, weight: .semibold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.65))
                .padding(.bottom, 50)
                
                // Buttons
                VStack(spacing: 14) {
                    // PLAY
                    neonButton(title: "PLAY", color: neonRed, wide: true) { showPlay = true }
                    
                    // SETTINGS + INSTRUCTIONS
                    HStack(spacing: 12) {
                        neonButton(title: "SETTINGS", color: neonBlue, wide: false) { showSettings = true }
                        neonButton(title: "INSTRUCTIONS", color: .white, wide: false) { showInstructions = true }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .onReceive(timer) { t in now = t }
        .fullScreenCover(isPresented: $showSettings) {
            SettingsView(onBack: { showSettings = false })
        }
        .fullScreenCover(isPresented: $showInstructions ) {
            HowToPlayView()
        }
        .fullScreenCover(isPresented: $showPlay) {
            GameView()
        }
    }
    
    // MARK: - Neon Button
    
    private func neonButton(title: String, color: Color, wide: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .tracking(3)
                .foregroundColor(.white)
                .frame(maxWidth: wide ? .infinity : nil)
                .frame(height: 54)
                .frame(minWidth: wide ? nil : 0, maxWidth: wide ? .infinity : .infinity)
                .background(Color.black)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(color, lineWidth: 1.5)
                        .shadow(color: color.opacity(0.9), radius: 6, x: 0, y: 0)
                )
                .cornerRadius(10)
                .shadow(color: color.opacity(0.25), radius: 12, x: 0, y: 0)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Camera Corner
    
    private func cameraCorner(_ color: Color) -> some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: 22))
                path.addLine(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 22, y: 0))
            }
            .stroke(color, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .shadow(color: color, radius: 4)
        }
        .frame(width: 22, height: 22)
    }
}
