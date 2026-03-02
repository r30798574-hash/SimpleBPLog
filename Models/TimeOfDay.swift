import Foundation

enum TimeOfDay: String, CaseIterable {
    case morning = "朝"
    case evening = "夜"
    
    var icon: String {
        switch self {
        case .morning:
            return "sunrise"
        case .evening:
            return "moon"
        }
    }
}
