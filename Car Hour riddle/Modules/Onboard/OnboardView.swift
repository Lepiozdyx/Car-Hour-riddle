import SwiftUI
import SwiftData
import Observation

@Observable
@MainActor
class OnboardViewModel {
    var state: OnboardState = .first
}

struct OnboardView: View {
    var onEnd: () -> Void
    @Environment(\.modelContext) var context
    
    @State private var viewModel = OnboardViewModel()
    var isSE: Bool { UIScreen.isIphoneSEClassic }
    
    var body: some View {
        VStack {
            if viewModel.state != .changeRegion {
                Image(viewModel.state.rawValue)
                    .resizable()
                    .scaledToFit()
                    .padding()
            } else {
                ChangeRegionView(
                    context: context,
                    currentStep: 4,
                    totalSteps: 5,
                    onSkip: {
                        viewModel.state = .start
                    },
                    onNext: {
                        viewModel.state = .start
                    }
                )
            }
            
            if viewModel.state == .first || viewModel.state == .second || viewModel.state == .third {
                HStack {
                    Button(action: {
                        viewModel.state = .changeRegion
                    }) {
                        Image(.skipBtn)
                            .resizable().scaledToFit().padding()
                    }
                    
                    Button(action: {
                        switch viewModel.state {
                        case .first: viewModel.state = .second
                        case .second: viewModel.state = .third
                        case .third: viewModel.state = .changeRegion
                        case .changeRegion: viewModel.state = .start
                        case .start: onEnd()
                        }
                    }) {
                        Image(.nextBtn)
                            .resizable().scaledToFit().padding()
                    }
                }
            } else if viewModel.state == .start {
                Button(action: {
                    onEnd()
                }) {
                    Image(.startBtn)
                        .resizable().scaledToFit().padding()
                }
            }
        }
        .bg()
    }
}

enum OnboardState: String, CaseIterable {
    case first, second, third, changeRegion, start
}

import SwiftUI
import SwiftData

// MARK: - Region Selection View

struct ChangeRegionView: View {
    var context: ModelContext
    var currentStep: Int = 4
    var totalSteps: Int = 5
    var onSkip: () -> Void
    var onNext: () -> Void
    
    @State private var selectedRegion: Region = .japan
    
    private let neonRed = Color(red: 0.9, green: 0.1, blue: 0.1)
    private let neonPink = Color(red: 0.85, green: 0.15, blue: 0.4)
    private let darkCard = Color(red: 0.12, green: 0.12, blue: 0.12)
    
    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                Spacer()
                
                // Globe icon with gradient ring
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [neonRed.opacity(0.3), Color.clear],
                                center: .center,
                                startRadius: 40,
                                endRadius: 90
                            )
                        )
                        .frame(width: 180, height: 180)
                    
                    // Ring
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [neonRed, neonPink, Color(red: 0.3, green: 0.3, blue: 0.9)],
                                startPoint: .topTrailing,
                                endPoint: .bottomLeading
                            ),
                            lineWidth: 2.5
                        )
                        .frame(width: 86, height: 86)
                    
                    // Dark fill
                    Circle()
                        .fill(Color(red: 0.08, green: 0.08, blue: 0.08))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: "globe")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(.white)
                }
                .padding(.bottom, 28)
                
                // Title
                VStack(spacing: 6) {
                    Text("CHOOSE")
                        .font(.system(size: 42, weight: .black, design: .default))
                        .tracking(4)
                        .foregroundColor(.white)
                    
                    Text("YOUR REGION")
                        .font(.system(size: 42, weight: .black, design: .default))
                        .tracking(4)
                        .foregroundColor(.white)
                }
                .padding(.bottom, 14)
                
                Text("Different cars. Different styles.")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.bottom, 40)
                
                // Region options
                VStack(spacing: 14) {
                    regionButton(region: .japan, flag: "🇯🇵", name: "JAPAN")
                    regionButton(region: .europe, flag: "🇪🇺", name: "EUROPE")
                    regionButton(region: .america, flag: "🇺🇸", name: "USA")
                }
                .padding(.horizontal, 50)
                
                // Skip / Next
                HStack(spacing: 0) {
                    // Skip
                    Button(action: {
                        saveUser()
                        onSkip()
                    }) {
                        Text("SKIP")
                            .font(.system(size: 18, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.white.opacity(0.6))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                    }
                    
                    // Next
                    Button(action: {
                        saveUser()
                        onNext()
                    }) {
                        Text("NEXT")
                            .font(.system(size: 18, weight: .bold))
                            .tracking(2)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 20)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color(red: 0.1, green: 0.1, blue: 0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(neonRed, lineWidth: 1.5)
                                            .shadow(color: neonRed.opacity(0.8), radius: 8, x: 0, y: 0)
                                    )
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(neonRed.opacity(0.5), lineWidth: 1.5)
                                    .blur(radius: 4)
                            )
                    }
                }
                .padding(.top)
                
                Spacer(minLength: 50.fitH)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 36)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    // MARK: - Region Button
    
    private func regionButton(region: Region, flag: String, name: String) -> some View {
        let isSelected = selectedRegion == region
        
        return Button {
            selectedRegion = region
        } label: {
            HStack(spacing: 16) {
                Text(flag)
                    .font(.system(size: 28))
                
                Text(name)
                    .font(.system(size: 18, weight: .bold))
                    .tracking(2)
                    .foregroundColor(.white)
                
                Spacer()
                
                if isSelected {
                    Circle()
                        .fill(neonRed)
                        .frame(width: 10, height: 10)
                        .shadow(color: neonRed, radius: 4)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(darkCard)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(
                                isSelected ? neonRed.opacity(0.7) : Color.white.opacity(0.07),
                                lineWidth: 1.2
                            )
                    )
            )
            .shadow(color: isSelected ? neonRed.opacity(0.15) : .clear, radius: 12, x: 0, y: 0)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Save
    
    private func saveUser() {
        let descriptor = FetchDescriptor<UserModel>()
        if let existing = try? context.fetch(descriptor), let user = existing.first {
            user.regio = selectedRegion
        } else {
            let user = UserModel(isSound: true, isVibro: true, regio: selectedRegion)
            context.insert(user)
        }
        try? context.save()
    }
}
