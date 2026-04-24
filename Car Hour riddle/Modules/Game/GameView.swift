import SwiftUI
import SwiftData
import AudioToolbox
import Combine

// MARK: - Game State

enum GamePhase {
    case playing
    case win
}

// MARK: - Game View

struct GameView: View {
    @Environment(\.modelContext) var context
    @Environment(\.dismiss) var dismiss
    
    // User settings
    @State private var isSound: Bool = true
    @State private var isVibro: Bool = true
    @State private var region: Region = .japan
    @State private var showChangeRegion = false
    
    // Game
    @State private var phase: GamePhase = .playing
    @State private var cars: [String] = []
    @State private var currentCar: String = ""
    @State private var guessedCount: Int = 0
    @State private var wrongAnswer: String? = nil
    
    // Timer
    @State private var seconds: Int = 0
    @State private var timerActive = true
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    // Crop offset for image (random each question)
    @State private var cropOffset: CGSize = .zero
    @State private var now = Date()
    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let neonRed = Color(red: 0.9, green: 0.15, blue: 0.15)
    private let neonBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
    private let neonGreen = Color(red: 0.1, green: 0.9, blue: 0.3)
    private let cardBg = Color(red: 0.12, green: 0.12, blue: 0.12)
    
    private var totalCars: Int { cars.count }
    
    private var timerString: String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
    
    private var finalTimeString: String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
    
    private var dateTimeString: String {
        let f = DateFormatter()
        f.dateFormat = "MM/dd/yyyy, HH:mm:ss"
        return f.string(from: now)
    }
    
    var body: some View {
        ZStack {
            cameraCorners
            
            if phase == .playing {
                playingView
            } else {
                winView
            }
        }
        .onAppear {
            setup()
                
//            DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
//                phase = .win
//            }
        }
        .onReceive(timer) { _ in
            if timerActive { seconds += 1 }
        }
        .onReceive(clockTimer) { t in now = t }
        .fullScreenCover(isPresented: $showChangeRegion) {
            ChangeRegionViewOnGame()
                .onDisappear {
                    reloadRegion()
                }
        }
    }
    
    // MARK: - Playing View
    
    private var playingView: some View {
        VStack(spacing: 0) {
            // Timestamp
            timestampRow
                .padding(.bottom, 8)
            
            // Nav bar
            HStack {
                Button(action: {dismiss()}) {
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
                
                Spacer()
                
                // Timer
                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .foregroundColor(neonBlue)
                        .font(.system(size: 14))
                    Text(timerString)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(cardBg)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(neonBlue.opacity(0.4), lineWidth: 1))
                )
                
                Spacer()
                
                // Score
                Text("\(guessedCount)/\(totalCars)")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(neonGreen)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(cardBg)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(neonGreen.opacity(0.4), lineWidth: 1))
                    )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 14)
            
            // Question
            Text("WHICH CAR IS\nSHOWN?")
                .font(.system(size: 28, weight: .black))
                .tracking(3)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.bottom, 14)
            
            // Car image (cropped)
            carImageView
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            
            // Answer grid
            ScrollView(showsIndicators: false) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                    ForEach(cars, id: \.self) { car in
                        answerButton(car)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
    }
    
    // MARK: - Car Image

    private var carImageView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h: CGFloat = 200
            
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(cardBg)
                
                if !currentCar.isEmpty {
                    Image(currentCar)
                        .resizable()
                        .scaledToFill()
                        .frame(width: w * 0.6, height: h * 1.4)
                        .offset(x: cropOffset.width, y: cropOffset.height)
                        .clipped()
                }
            }
            .frame(width: w, height: h)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
        }
        .frame(height: 200)
    }
    
    // MARK: - Answer Button
    
    private func answerButton(_ car: String) -> some View {
        let isWrong = wrongAnswer == car
        
        return Button {
            handleAnswer(car)
        } label: {
            Text(car)
                .font(.system(size: 11, weight: .semibold))
                .tracking(0.5)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(isWrong ? neonRed.opacity(0.25) : Color(red: 0.13, green: 0.13, blue: 0.13))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isWrong ? neonRed : Color.white.opacity(0.1), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Win View
    
    private var winView: some View {
        ScrollView {
            VStack(spacing: 0) {
                timestampRow
                    .padding(.bottom, 12)
                
                Spacer()
                
                // Trophy circle
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [neonRed.opacity(0.4), Color(red: 0.5, green: 0.1, blue: 0.8).opacity(0.3), Color.clear],
                                center: .center, startRadius: 30, endRadius: 90
                            )
                        )
                        .frame(width: 180, height: 180)
                    
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [neonRed, Color(red: 0.6, green: 0.1, blue: 0.9), neonBlue],
                                startPoint: .topTrailing, endPoint: .bottomLeading
                            ),
                            lineWidth: 2.5
                        )
                        .frame(width: 100, height: 100)
                    
                    Circle()
                        .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                        .frame(width: 94, height: 94)
                    
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.yellow)
                }
                .padding(.bottom, 16)
                
                Text("WIN!")
                    .font(.system(size: 52, weight: .black))
                    .tracking(4)
                    .foregroundColor(.white)
                    .padding(.bottom, 8)
                
                HStack(spacing: 6) {
                    Text("✦")
                        .foregroundColor(neonGreen)
                    Text("YOU ARE A TRUE CAR EXPERT!")
                        .font(.system(size: 13, weight: .bold))
                        .tracking(2)
                        .foregroundColor(neonGreen)
                    Text("✦")
                        .foregroundColor(neonGreen)
                }
                .padding(.bottom, 24)
                
                // Stats card
                VStack(spacing: 0) {
                    Text("GAME STATS")
                        .font(.system(size: 13, weight: .bold))
                        .tracking(3)
                        .foregroundColor(neonGreen)
                        .padding(.vertical, 14)
                    
                    Divider().background(Color.white.opacity(0.08))
                    
                    statsRow(icon: "scope", label: "Guessed", value: "\(guessedCount)/\(totalCars)", color: neonBlue)
                    Divider().background(Color.white.opacity(0.08)).padding(.horizontal, 16)
                    statsRow(icon: "clock", label: "Time", value: finalTimeString, color: neonBlue)
                    Divider().background(Color.white.opacity(0.08)).padding(.horizontal, 16)
                    statsRow(icon: "trophy", label: "Category", value: region.rawValue.uppercased(), color: .yellow)
                }
                .background(Color(red: 0.1, green: 0.1, blue: 0.1))
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.1), lineWidth: 1))
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
                
                // Buttons
                VStack(spacing: 12) {
                    neonWinButton(title: "PLAY AGAIN", color: neonGreen) {
                        restartGame()
                    }
                    
                    HStack(spacing: 12) {
                        neonWinButton(title: "CHANGE\nCATEGORY", color: neonBlue) {
                            showChangeRegion = true
                        }
                        neonWinButton(title: "MAIN\nMENU", color: .white) {
                            dismiss()
                        }
                    }
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
    
    private func statsRow(icon: String, label: String, value: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 16))
                .frame(width: 24)
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(value)
                .font(.system(size: 15, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }
    
    private func neonWinButton(title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .tracking(2)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color.black)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color, lineWidth: 1.5)
                        .shadow(color: color.opacity(0.7), radius: 6, x: 0, y: 0)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Timestamp Row
    
    private var timestampRow: some View {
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
    }
    
    // MARK: - Camera Corners
    
    private var cameraCorners: some View {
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
    }
    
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
    
    // MARK: - Logic
    
    private func setup() {
        let descriptor = FetchDescriptor<UserModel>()
        if let user = (try? context.fetch(descriptor))?.first {
            isSound = user.isSound
            isVibro = user.isVibro
            region = user.regio
        }
        
        cars = carList(for: region)
        pickNewCar()
    }
    
    private func carList(for region: Region) -> [String] {
        switch region {
        case .japan: return Cars.japan
        case .europe: return Cars.europe.filter { !$0.isEmpty }
        case .america: return Cars.america.filter { !$0.isEmpty }
        }
    }
    
    private func pickNewCar() {
        currentCar = cars.randomElement() ?? ""
        randomizeCrop()
    }
    
    private func randomizeCrop() {
        let xRange: [CGFloat] = [-60, -40, -20, 0, 20, 40, 60]
        let yRange: [CGFloat] = [-50, -30, -10, 0, 10, 30, 50]
        cropOffset = CGSize(
            width: xRange.randomElement() ?? 0,
            height: yRange.randomElement() ?? 0
        )
    }
    
    private func handleAnswer(_ selected: String) {
        if selected == currentCar {
            guessedCount += 1
            if guessedCount >= totalCars {
                timerActive = false
                phase = .win
            } else {
                pickNewCar()
            }
        } else {
            // Wrong answer feedback
            wrongAnswer = selected
            
            if isVibro {
                AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
            }
            if isSound {
                AudioServicesPlaySystemSound(1053) // system "Tock" sound
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                wrongAnswer = nil
            }
        }
    }
    
    private func reloadRegion() {
        let descriptor = FetchDescriptor<UserModel>()
        if let user = (try? context.fetch(descriptor))?.first {
            region = user.regio
            cars = carList(for: region)
        }
        restartGame()
    }
    
    private func restartGame() {
        guessedCount = 0
        seconds = 0
        timerActive = true
        wrongAnswer = nil
        phase = .playing
        pickNewCar()
    }
}

struct ChangeRegionViewOnGame: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    
    @State private var now = Date()
    private let clockTimer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    private let neonRed = Color(red: 0.9, green: 0.15, blue: 0.15)
    private let cardBg = Color(red: 0.1, green: 0.1, blue: 0.1)
    
    private var dateTimeString: String {
        let f = DateFormatter()
        f.dateFormat = "MM/dd/yyyy, HH:mm:ss"
        return f.string(from: now)
    }
    
    var body: some View {
        ZStack {
            // Camera corners
            VStack {
                HStack {
                    cameraCorner()
                    Spacer()
                    cameraCorner().rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                }
                Spacer()
                HStack {
                    cameraCorner().rotation3DEffect(.degrees(180), axis: (x: 1, y: 0, z: 0))
                    Spacer()
                    cameraCorner().rotation3DEffect(.degrees(180), axis: (x: 1, y: 1, z: 0))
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
                
                // Back button
                HStack {
                    Button {
                        dismiss()
                    } label: {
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
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
                
                // Title
                VStack(spacing: 10) {
                    Text("CHOOSE REGION")
                        .font(.system(size: 34, weight: .black))
                        .tracking(3)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Select your preferred car category")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundColor(.white.opacity(0.5))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
                
                // Region cards
                VStack(spacing: 16) {
                    regionCard(region: .japan,   title: "JAPANESE\nCARS",  subtitle: "Toyota • Honda •\nNissan",   flag: "🇯🇵")
                    regionCard(region: .europe,  title: "EUROPEAN\nCARS",  subtitle: "BMW • Audi •\nMercedes",     flag: "🇪🇺")
                    regionCard(region: .america, title: "AMERICAN\nCARS",  subtitle: "Ford • Chevrolet\n• Dodge",  flag: "🇺🇸")
                }
                .padding(.horizontal, 20)
                
                Spacer()
                
                // Pro tip
                HStack(spacing: 8) {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                        .font(.system(size: 13))
                    Text("Pro Tip:")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.yellow)
                    Text("Start with your favorite region!")
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.75))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(red: 0.1, green: 0.1, blue: 0.15))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .bg()
        .onReceive(clockTimer) { t in now = t }
    }
    
    // MARK: - Region Card
    
    private func regionCard(region: Region, title: String, subtitle: String, flag: String) -> some View {
        Button {
            saveRegion(region)
            dismiss()
        } label: {
            HStack(spacing: 16) {
                // Flag
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                    .frame(width: 90, height: 80)
                    .overlay(
                        Text(flag)
                            .font(.system(size: 52))
                    )
                
                // Text
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .black))
                        .tracking(2)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                    
                    Text(subtitle)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white.opacity(0.5))
            }
            .padding(16)
            .background(cardBg)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(neonRed.opacity(0.3), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Camera Corner
    
    private func cameraCorner() -> some View {
        ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: CGPoint(x: 0, y: 22))
                path.addLine(to: CGPoint(x: 0, y: 0))
                path.addLine(to: CGPoint(x: 22, y: 0))
            }
            .stroke(neonRed, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            .shadow(color: neonRed, radius: 4)
        }
        .frame(width: 22, height: 22)
    }
    
    // MARK: - Save
    
    private func saveRegion(_ region: Region) {
        let descriptor = FetchDescriptor<UserModel>()
        if let user = (try? context.fetch(descriptor))?.first {
            user.regio = region
        } else {
            let user = UserModel(isSound: true, isVibro: true, regio: region)
            context.insert(user)
        }
        try? context.save()
    }
}
