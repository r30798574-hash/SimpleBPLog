import Foundation
import CoreData
import SwiftUI

@MainActor
class HistoryViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext
    
    @Published var selectedDate: Date = Date()
    @Published var records: [BloodPressureRecord] = []
    @Published var calendarRecords: [Date: [BloodPressureRecord]] = [:]
    
    // 設定
    private let settings = AppSettings.shared
    var isPurchased: Bool { settings.isPurchased }
    
    // 無料版の制限
    let freeDaysLimit = 7
    
    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        loadRecords()
    }
    
    // MARK: - データ操作
    
    func loadRecords() {
        let daysLimit = isPurchased ? 365 : freeDaysLimit
        
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -daysLimit, to: Date())!
        
        let request = BloodPressureRecordEntity.records(from: startDate, to: Date())
        
        do {
            let entities = try viewContext.fetch(request)
            records = entities.map { $0.toRecord() }
            
            // カレンダー用の辞書を作成
            calendarRecords = Dictionary(grouping: records) { record in
                calendar.startOfDay(for: record.measuredAt)
            }
            
        } catch {
            print("Error loading records: \(error)")
        }
    }
    
    func recordsFor(date: Date) -> [BloodPressureRecord] {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: date)
        return calendarRecords[startOfDay] ?? []
    }
    
    func deleteRecord(_ record: BloodPressureRecord) {
        let request = BloodPressureRecordEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", record.id as CVarArg)
        
        do {
            let entities = try viewContext.fetch(request)
            if let entity = entities.first {
                viewContext.delete(entity)
                try viewContext.save()
                loadRecords()
            }
        } catch {
            print("Error deleting record: \(error)")
        }
    }
    
    // MARK: - カレンダー表示用
    
    func bloodPressureText(for date: Date) -> String? {
        let records = recordsFor(date: date)
        guard let record = records.first else { return nil }
        return "\(record.systolic)/\(record.diastolic)"
    }
    
    func bloodPressureColor(for date: Date) -> Color? {
        let records = recordsFor(date: date)
        guard let record = records.first else { return nil }
        return record.bpLevel.color
    }
    
    // MARK: - 月移動
    
    var currentMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: selectedDate)
        return calendar.date(from: components) ?? selectedDate
    }
    
    func moveToPreviousMonth() {
        let calendar = Calendar.current
        selectedDate = calendar.date(byAdding: .month, value: -1, to: selectedDate) ?? selectedDate
    }
    
    func moveToNextMonth() {
        let calendar = Calendar.current
        selectedDate = calendar.date(byAdding: .month, value: 1, to: selectedDate) ?? selectedDate
    }
}
