import SwiftUI

struct HowToPlayView: View {
    private let neonRed = Color(red: 0.9, green: 0.15, blue: 0.15)
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack {
            HStack(spacing: 16) {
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
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 28)
            
            ScrollView {
                Image(.howToPlay)
                    .resizable().scaledToFit().padding()
                
                Button(action: {
                    dismiss()
                }) {
                    Image(.startPlaying)
                        .resizable().scaledToFit().padding()
                }
            }
        }
        .bg()
    }
}

#Preview {
    HowToPlayView()
}
