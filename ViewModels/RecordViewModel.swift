import Foundation
import CoreData
import SwiftUI

@MainActor
class RecordViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext
    
    // 入力値
    @Published var systolic: String = ""
    @Published var diastolic: String = ""
    @Published var pulse: String = ""
    @Published var selectedTimeOfDay: TimeOfDay = .morning
    @Published var memo: String = ""
    
    // 今日の記録
    @Published var todayMorningRecord: BloodPressureRecord?
    @Published var todayEveningRecord: BloodPressureRecord?
    
    // UI状態
    @Published var showingSaveSuccess: Bool = false
    @Published var errorMessage: String?
    
    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        loadTodayRecords()
    }
    
    // MARK: - 入力バリデーション
    
    var isValidInput: Bool {
        guard let systolicValue = Int(systolic),
              let diastolicValue = Int(diastolic),
              systolicValue >= 60 && systolicValue <= 250,
              diastolicValue >= 40 && diastolicValue <= 150 else {
            return false
        }
        
        // 脈拍は任意
        if !pulse.isEmpty {
            guard let pulseValue = Int(pulse),
                  pulseValue >= 30 && pulseValue <= 200 else {
                return false
            }
        }
        
        return true
    }
    
    var validationError: String? {
        guard let systolicValue = Int(systolic) else {
            return "最高血圧を入力してください"
        }
        guard let diastolicValue = Int(diastolic) else {
            return "最低血圧を入力してください"
        }
        
        if systolicValue < 60 || systolicValue > 250 {
            return "最高血圧は60-250の範囲で入力してください"
        }
        if diastolicValue < 40 || diastolicValue > 150 {
            return "最低血圧は40-150の範囲で入力してください"
        }
        
        if !pulse.isEmpty {
            guard let pulseValue = Int(pulse), pulseValue >= 30 && pulseValue <= 200 else {
                return "脈拍は30-200の範囲で入力してください"
            }
        }
        
        return nil
    }
    
    // MARK: - データ操作
    
    func loadTodayRecords() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        let request = BloodPressureRecordEntity.records(from: startOfDay, to: endOfDay)
        
        do {
            let records = try viewContext.fetch(request)
            
            // 朝・夜の最新レコードを抽出
            todayMorningRecord = records
                .filter { $0.timeOfDay == "morning" }
                .last?
                .toRecord()
            
            todayEveningRecord = records
                .filter { $0.timeOfDay == "evening" }
                .last?
                .toRecord()
            
            // 時間帯を自動判定
            let hour = calendar.component(.hour, from: Date())
            selectedTimeOfDay = hour >= 6 && hour < 18 ? .morning : .evening
            
        } catch {
            print("Error loading today's records: \(error)")
            errorMessage = "記録の読み込みに失敗しました"
        }
    }
    
    func saveRecord() {
        guard isValidInput else { return }
        
        let systolicValue = Int(systolic)!
        let diastolicValue = Int(diastolic)!
        let pulseValue = pulse.isEmpty ? nil : Int(pulse)
        
        let record = BloodPressureRecordEntity(
            context: viewContext,
            systolic: systolicValue,
            diastolic: diastolicValue,
            pulse: pulseValue,
            timeOfDay: selectedTimeOfDay,
            memo: memo.isEmpty ? nil : memo
        )
        
        do {
            try viewContext.save()
            
            // 入力をクリア
            systolic = ""
            diastolic = ""
            pulse = ""
            memo = ""
            
            // 今日の記録を再読み込み
            loadTodayRecords()
            
            // 成功フィードバック
            showingSaveSuccess = true
            errorMessage = nil
            
        } catch {
            print("Error saving record: \(error)")
            errorMessage = "保存に失敗しました。もう一度お試しください。"
        }
    }
    
    func clearInput() {
        systolic = ""
        diastolic = ""
        pulse = ""
        memo = ""
    }
    
    // MARK: - 便利な計算プロパティ
    
    var currentBPLevel: BPLevel? {
        guard let systolicValue = Int(systolic),
              let diastolicValue = Int(diastolic) else {
            return nil
        }
        
        let record = BloodPressureRecord(
            systolic: systolicValue,
            diastolic: diastolicValue
        )
        return record.bpLevel
    }
    
    var todaySummaryText: String {
        var parts: [String] = []
        
        if let morning = todayMorningRecord {
            parts.append("朝: \(morning.systolic)/\(morning.diastolic)")
        }
        
        if let evening = todayEveningRecord {
            parts.append("夜: \(evening.systolic)/\(evening.diastolic)")
        }
        
        return parts.isEmpty ? "今日の記録はまだありません" : parts.joined(separator: " | ")
    }
}
