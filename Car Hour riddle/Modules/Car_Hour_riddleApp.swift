import SwiftUI
import SwiftData

struct Car_Hour_riddleApp: View {
    var body: some View {
        LoadingScreen()
            .preferredColorScheme(.dark)
            .modelContainer(for: [
                UserModel.self,
                
            ])
    }
}
