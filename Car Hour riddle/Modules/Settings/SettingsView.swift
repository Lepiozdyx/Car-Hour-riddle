import SwiftUI
import SwiftData
import Combine

struct SettingsView: View {
    @Environment(\.modelContext) var context
    var onBack: () -> Void = {}
    
    @State private var user: UserModel? = nil
    @State private var isSound: Bool = true
    @State private var isVibro: Bool = true
    @State private var now = Date()
    
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    private let neonRed = Color(red: 0.9, green: 0.15, blue: 0.15)
    private let neonBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
    private let cardBg = Color(red: 0.1, green: 0.1, blue: 0.1)
    private let rowBg = Color(red: 0.06, green: 0.06, blue: 0.06)
    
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
            
            VStack(spacing: 0) {
                // Timestamp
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
                .padding(.bottom, 16)
                
                // Back + Title
                HStack(spacing: 16) {
                    Button(action: onBack) {
                        ZStack {
                            Circle()
                                .fill(Color(red: 0.15, green: 0.15, blue: 0.15))
                                .frame(width: 40, height: 40)
                            Image(systemName: "arrow.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(neonRed)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    Text("SETTINGS")
                        .font(.system(size: 28, weight: .black))
                        .tracking(4)
                        .foregroundColor(.white)
                    
                    Spacer()
                }
                .padding(.horizontal, 22)
                .padding(.bottom, 28)
                
                // Audio & Feedback card
                VStack(spacing: 0) {
                    Text("AUDIO & FEEDBACK")
                        .font(.system(size: 14, weight: .bold))
                        .tracking(3)
                        .foregroundColor(.white.opacity(0.9))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                    
                    // Sound row
                    HStack {
                        Text("SOUND")
                            .font(.system(size: 15, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.white)
                        Spacer()
                        Toggle("", isOn: $isSound)
                            .labelsHidden()
                            .tint(.green)
                            .onChange(of: isSound) { _, val in
                                user?.isSound = val
                                save()
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(rowBg)
                    .cornerRadius(10)
                    .padding(.horizontal, 12)
                    
                    Spacer().frame(height: 10)
                    
                    // Vibration row
                    HStack {
                        Text("VIBRATION")
                            .font(.system(size: 15, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.white)
                        Spacer()
                        Toggle("", isOn: $isVibro)
                            .labelsHidden()
                            .tint(.green)
                            .onChange(of: isVibro) { _, val in
                                user?.isVibro = val
                                save()
                            }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(rowBg)
                    .cornerRadius(10)
                    .padding(.horizontal, 12)
                    
                    Spacer().frame(height: 16)
                }
                .background(cardBg)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(neonRed.opacity(0.4), lineWidth: 1)
                )
                .padding(.horizontal, 20)
                
                Spacer().frame(height: 16)
                
                // About card
                VStack(alignment: .leading, spacing: 8) {
                    Text("ABOUT")
                        .font(.system(size: 14, weight: .bold))
                        .tracking(3)
                        .foregroundColor(neonBlue)
                    
                    Text("Car Hour Riddle v1.0.0")
                        .font(.system(size: 14, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.7))
                    
                    Text("Test your automotive knowledge")
                        .font(.system(size: 14, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(cardBg)
                .cornerRadius(14)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(neonBlue.opacity(0.4), lineWidth: 1)
                )
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Back to Home button
                Button(action: onBack) {
                    Text("BACK TO HOME")
                        .font(.system(size: 16, weight: .bold))
                        .tracking(3)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 20)
                        .background(Color.black)
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(neonBlue, lineWidth: 1.5)
                                .shadow(color: neonBlue.opacity(0.8), radius: 6, x: 0, y: 0)
                        )
                        .shadow(color: neonBlue.opacity(0.2), radius: 12, x: 0, y: 0)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .padding(.bottom, 48)
            }
        }
        .bg()
        .onAppear { loadUser() }
        .onReceive(timer) { t in now = t }
    }
    
    // MARK: - Data
    
    private func loadUser() {
        let descriptor = FetchDescriptor<UserModel>()
        if let found = try? context.fetch(descriptor), let u = found.first {
            user = u
            isSound = u.isSound
            isVibro = u.isVibro
        }
    }
    
    private func save() {
        try? context.save()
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
