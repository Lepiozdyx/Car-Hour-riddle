import SwiftUI
import SwiftData

@main
struct Car_Hour_riddleApp: App {
    var body: some Scene {
        WindowGroup {
            LoadingScreen()
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            UserModel.self,
            
        ])
    }
}
