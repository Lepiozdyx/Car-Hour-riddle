import SwiftData
import Foundation

@Model
class UserModel {
    var id = UUID()
    
    var isSound: Bool
    var isVibro: Bool
    
    var regio: Region
    
    init(id: UUID = UUID(), isSound: Bool, isVibro: Bool, regio: Region) {
        self.id = id
        self.isSound = isSound
        self.isVibro = isVibro
        self.regio = regio
    }
}

enum Region: String, Codable {
    case europe, america, japan
}
