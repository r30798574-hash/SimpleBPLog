import CoreData

struct PersistenceController {
    static let shared = PersistenceController()
    
    let container: NSPersistentContainer
    
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "SimpleBPLog")
        
        if inMemory {
            container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
        }
        
        container.loadPersistentStores { description, error in
            if let error = error as NSError? {
                // 本番では適切なエラーハンドリングが必要
                // 例: クラッシュレポート送信、ユーザー通知など
                print("Core Data error: \(error), \(error.userInfo)")
                
                // 回復不可能なエラーの場合はクラッシュ
                fatalError("Unresolved Core Data error \(error)")
            }
        }
        
        // マージポリシー設定（複数スレッドからのアクセス対応）
        container.viewContext.mergePolicy = NSMergeByPolicy(merge: .mergeByPropertyObjectTrumpMergePolicyType)
        
        // 自動保存を有効化
        container.viewContext.automaticallyMergesChangesFromParent = true
    }
    
    // プレビュー用のサンプルデータ
    static var preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let viewContext = controller.container.viewContext
        
        // サンプルデータ作成
        let now = Date()
        let calendar = Calendar.current
        
        for i in 0..<14 {
            let record = BloodPressureRecordEntity(context: viewContext)
            record.id = UUID()
            record.measuredAt = calendar.date(byAdding: .day, value: -i, to: now) ?? now
            record.systolic = Int16(110 + Int.random(in: -10...20))
            record.diastolic = Int16(70 + Int.random(in: -10...15))
            record.pulse = Int16(60 + Int.random(in: -5...20))
            record.timeOfDay = i % 2 == 0 ? "morning" : "evening"
            record.memo = nil
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        
        return controller
    }()
    
    // 保存メソッド
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Error saving context: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}
