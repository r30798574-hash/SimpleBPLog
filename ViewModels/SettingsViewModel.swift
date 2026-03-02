import Foundation
import SwiftUI
import UserNotifications

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var settings: AppSettings
    @Published var showingPaywall: Bool = false
    
    init() {
        self.settings = AppSettings.shared
    }
    
    // MARK: - 購入状態
    
    var isPurchased: Bool {
        settings.isPurchased
    }
    
    func restorePurchases() {
        // StoreKit 2の復元処理は別途実装
        // TODO: StoreKitManagerを実装後に連携
    }
    
    // MARK: - リマインダー設定
    
    func toggleMorningReminder() {
        if !isPurchased {
            showingPaywall = true
            return
        }
        
        settings.morningReminderEnabled.toggle()
        settings.save()
        updateNotifications()
    }
    
    func toggleEveningReminder() {
        if !isPurchased {
            showingPaywall = true
            return
        }
        
        settings.eveningReminderEnabled.toggle()
        settings.save()
        updateNotifications()
    }
    
    func updateMorningReminderTime(_ date: Date) {
        if !isPurchased {
            showingPaywall = true
            return
        }
        
        settings.morningReminderTime = date
        settings.save()
        updateNotifications()
    }
    
    func updateEveningReminderTime(_ date: Date) {
        if !isPurchased {
            showingPaywall = true
            return
        }
        
        settings.eveningReminderTime = date
        settings.save()
        updateNotifications()
    }
    
    // MARK: - 通知管理
    
    private func updateNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
        
        if settings.morningReminderEnabled {
            scheduleReminder(
                id: "morning-reminder",
                title: "朝の血圧測定",
                body: "血圧を測定して記録しましょう",
                time: settings.morningReminderTime
            )
        }
        
        if settings.eveningReminderEnabled {
            scheduleReminder(
                id: "evening-reminder",
                title: "夜の血圧測定",
                body: "血圧を測定して記録しましょう",
                time: settings.eveningReminderTime
            )
        }
    }
    
    private func scheduleReminder(id: String, title: String, body: String, time: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: time)
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Error scheduling notification: \(error)")
            }
        }
    }
    
    // MARK: - エクスポート機能
    
    func canExport: Bool {
        isPurchased
    }
    
    func exportToCSV() -> URL? {
        // TODO: CSVエクスポート実装
        // Day 10で実装予定
        return nil
    }
    
    func exportToPDF() -> URL? {
        // TODO: PDFレポート出力実装
        // Day 10で実装予定
        return nil
    }
    
    // MARK: - データ管理
    
    func backupData() -> URL? {
        // TODO: バックアップ実装
        // Day 11で実装予定
        return nil
    }
    
    func restoreData(from url: URL) -> Bool {
        // TODO: 復元実装
        // Day 11で実装予定
        return false
    }
}
