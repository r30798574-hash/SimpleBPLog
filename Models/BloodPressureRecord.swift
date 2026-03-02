import Foundation

struct BloodPressureRecord: Identifiable {
    let id: UUID
    let measuredAt: Date
    let systolic: Int         // 最高血圧（収縮期）mmHg
    let diastolic: Int        // 最低血圧（拡張期）mmHg
    let pulse: Int?           // 脈拍（任意）bpm
    let timeOfDay: TimeOfDay
    let memo: String?
    
    init(
        id: UUID = UUID(),
        measuredAt: Date = Date(),
        systolic: Int,
        diastolic: Int,
        pulse: Int? = nil,
        timeOfDay: TimeOfDay = .morning,
        memo: String? = nil
    ) {
        self.id = id
        self.measuredAt = measuredAt
        self.systolic = systolic
        self.diastolic = diastolic
        self.pulse = pulse
        self.timeOfDay = timeOfDay
        self.memo = memo
    }
    
    // WHO基準による血圧レベル判定
    var bpLevel: BPLevel {
        if systolic < 120 && diastolic < 80 {
            return .normal
        } else if systolic < 130 && diastolic < 85 {
            return .elevated
        } else if systolic < 140 || diastolic < 90 {
            return .highStage1
        } else if systolic < 180 || diastolic < 120 {
            return .highStage2
        } else {
            return .crisis
        }
    }
}

enum BPLevel: String {
    case normal = "正常"
    case elevated = "高め"
    case highStage1 = "高血圧1度"
    case highStage2 = "高血圧2度"
    case crisis = "高血圧緊急症"
    
    var color: Color {
        switch self {
        case .normal:
            return .green
        case .elevated:
            return .yellow
        case .highStage1:
            return .orange
        case .highStage2:
            return .red
        case .crisis:
            return .purple
        }
    }
}

import SwiftUI
