import CoreData
import Foundation

@objc(BloodPressureRecordEntity)
public class BloodPressureRecordEntity: NSManagedObject, Identifiable {
    
    // 便利な初期化メソッド
    convenience init(
        context: NSManagedObjectContext,
        systolic: Int,
        diastolic: Int,
        pulse: Int? = nil,
        timeOfDay: TimeOfDay = .morning,
        memo: String? = nil
    ) {
        self.init(context: context)
        self.id = UUID()
        self.measuredAt = Date()
        self.systolic = Int16(systolic)
        self.diastolic = Int16(diastolic)
        self.pulse = pulse != nil ? Int16(pulse!) : 0
        self.timeOfDay = timeOfDay.rawValue
        self.memo = memo
    }
    
    // BloodPressureRecord（値型）への変換
    func toRecord() -> BloodPressureRecord {
        BloodPressureRecord(
            id: id,
            measuredAt: measuredAt,
            systolic: Int(systolic),
            diastolic: Int(diastolic),
            pulse: pulse > 0 ? Int(pulse) : nil,
            timeOfDay: TimeOfDay(rawValue: timeOfDay ?? "morning") ?? .morning,
            memo: memo
        )
    }
    
    // WHO基準による血圧レベル判定
    var bpLevel: BPLevel {
        let record = toRecord()
        return record.bpLevel
    }
}

// MARK: - Core Data プロパティ
extension BloodPressureRecordEntity {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<BloodPressureRecordEntity> {
        return NSFetchRequest<BloodPressureRecordEntity>(entityName: "BloodPressureRecordEntity")
    }
    
    @NSManaged public var id: UUID
    @NSManaged public var measuredAt: Date
    @NSManaged public var systolic: Int16
    @NSManaged public var diastolic: Int16
    @NSManaged public var pulse: Int16
    @NSManaged public var timeOfDay: String
    @NSManaged public var memo: String?
}

// MARK: - 便利なFetchRequest
extension BloodPressureRecordEntity {
    
    /// 全レコードを日付降順で取得
    static var allRecords: NSFetchRequest<BloodPressureRecordEntity> {
        let request = fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \BloodPressureRecordEntity.measuredAt, ascending: false)]
        return request
    }
    
    /// 指定期間のレコードを取得
    static func records(from startDate: Date, to endDate: Date) -> NSFetchRequest<BloodPressureRecordEntity> {
        let request = fetchRequest()
        request.predicate = NSPredicate(
            format: "measuredAt >= %@ AND measuredAt <= %@",
            startDate as NSDate,
            endDate as NSDate
        )
        request.sortDescriptors = [NSSortDescriptor(keyPath: \BloodPressureRecordEntity.measuredAt, ascending: true)]
        return request
    }
    
    /// 今日のレコードを取得
    static var todayRecords: NSFetchRequest<BloodPressureRecordEntity> {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!
        
        return records(from: startOfDay, to: endOfDay)
    }
    
    /// 直近N日間のレコードを取得
    static func recentDays(_ days: Int) -> NSFetchRequest<BloodPressureRecordEntity> {
        let calendar = Calendar.current
        let startDate = calendar.date(byAdding: .day, value: -days, to: Date())!
        
        return records(from: startDate, to: Date())
    }
}
