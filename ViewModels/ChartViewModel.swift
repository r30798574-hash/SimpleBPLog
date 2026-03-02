import Foundation
import CoreData
import SwiftUI
import Charts

@MainActor
class ChartViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext
    
    @Published var selectedPeriod: ChartPeriod = .sevenDays
    @Published var records: [BloodPressureRecord] = []
    
    // 設定
    private let settings = AppSettings.shared
    var isPurchased: Bool { settings.isPurchased }
    
    // 無料版の制限
    let freeDaysLimit = 7
    
    // Paywall表示
    @Published var showingPaywall: Bool = false
    
    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        loadRecords()
    }
    
    // MARK: - 期間管理
    
    enum ChartPeriod: String, CaseIterable {
        case sevenDays = "7日間"
        case thirtyDays = "30日間"
        case ninetyDays = "90日間"
        case all = "全期間"
        
        var days: Int? {
            switch self {
            case .sevenDays: return 7
            case .thirtyDays: return 30
            case .ninetyDays: return 90
            case .all: return nil
            }
        }
    }
    
    // MARK: - データ操作
    
    func loadRecords() {
        let daysLimit: Int
        
        if isPurchased {
            daysLimit = selectedPeriod.days ?? 365
        } else {
            daysLimit = freeDaysLimit
        }
        
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -daysLimit, to: Date())!
        
        let request = BloodPressureRecordEntity.records(from: startDate, to: Date())
        
        do {
            let entities = try viewContext.fetch(request)
            records = entities.map { $0.toRecord() }
        } catch {
            print("Error loading records: \(error)")
        }
    }
    
    func selectPeriod(_ period: ChartPeriod) {
        // 無料版で7日超を選択した場合はPaywall表示
        if !isPurchased && period != .sevenDays {
            showingPaywall = true
            return
        }
        
        selectedPeriod = period
        loadRecords()
    }
    
    // MARK: - グラフデータ
    
    var chartData: [ChartDataPoint] {
        records.map { record in
            ChartDataPoint(
                date: record.measuredAt,
                systolic: record.systolic,
                diastolic: record.diastolic,
                pulse: record.pulse,
                timeOfDay: record.timeOfDay
            )
        }
    }
    
    // WHO基準ライン
    let whoNormalSystolic = 120
    let whoNormalDiastolic = 80
    let whoHighSystolic = 140
    let whoHighDiastolic = 90
    
    // MARK: - 統計
    
    var averageSystolic: Double? {
        guard !records.isEmpty else { return nil }
        let sum = records.reduce(0) { $0 + $1.systolic }
        return Double(sum) / Double(records.count)
    }
    
    var averageDiastolic: Double? {
        guard !records.isEmpty else { return nil }
        let sum = records.reduce(0) { $0 + $1.diastolic }
        return Double(sum) / Double(records.count)
    }
    
    var averagePulse: Double? {
        let pulseRecords = records.compactMap { $0.pulse }
        guard !pulseRecords.isEmpty else { return nil }
        let sum = pulseRecords.reduce(0, +)
        return Double(sum) / Double(pulseRecords.count)
    }
}

// MARK: - チャートデータポイント

struct ChartDataPoint: Identifiable {
    let id = UUID()
    let date: Date
    let systolic: Int
    let diastolic: Int
    let pulse: Int?
    let timeOfDay: TimeOfDay
}
