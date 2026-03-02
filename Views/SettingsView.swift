import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    
    var body: some View {
        NavigationStack {
            List {
                // プレミアムセクション
                premiumSection
                
                // リマインダーセクション
                reminderSection
                
                // データ管理セクション
                dataSection
                
                // アプリ情報セクション
                aboutSection
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $viewModel.showingPaywall) {
                PaywallView()
            }
        }
    }
    
    // MARK: - Premium Section
    
    private var premiumSection: some View {
        Section {
            if viewModel.isPurchased {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(.green)
                    
                    VStack(alignment: .leading) {
                        Text("プレミアム版")
                            .fontWeight(.semibold)
                        Text("すべての機能が利用可能")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                Button(action: { viewModel.showingPaywall = true }) {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundStyle(.yellow)
                        
                        VStack(alignment: .leading) {
                            Text("プレミアム版にアップグレード")
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                            Text("¥480 買い切り")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.secondary)
                    }
                }
            }
        } header: {
            Text("プレミアム")
        }
    }
    
    // MARK: - Reminder Section
    
    private var reminderSection: some View {
        Section {
            // 朝のリマインダー
            HStack {
                Image(systemName: "sunrise")
                    .foregroundStyle(.orange)
                    .frame(width: 30)
                
                Toggle("朝のリマインダー", isOn: Binding(
                    get: { viewModel.settings.morningReminderEnabled },
                    set: { _ in viewModel.toggleMorningReminder() }
                ))
                .disabled(!viewModel.isPurchased)
            }
            
            if viewModel.settings.morningReminderEnabled {
                DatePicker(
                    "時刻",
                    selection: Binding(
                        get: { viewModel.settings.morningReminderTime },
                        set: { viewModel.updateMorningReminderTime($0) }
                    ),
                    displayedComponents: .hourAndMinute
                )
                .disabled(!viewModel.isPurchased)
            }
            
            Divider()
            
            // 夜のリマインダー
            HStack {
                Image(systemName: "moon")
                    .foregroundStyle(.purple)
                    .frame(width: 30)
                
                Toggle("夜のリマインダー", isOn: Binding(
                    get: { viewModel.settings.eveningReminderEnabled },
                    set: { _ in viewModel.toggleEveningReminder() }
                ))
                .disabled(!viewModel.isPurchased)
            }
            
            if viewModel.settings.eveningReminderEnabled {
                DatePicker(
                    "時刻",
                    selection: Binding(
                        get: { viewModel.settings.eveningReminderTime },
                        set: { viewModel.updateEveningReminderTime($0) }
                    ),
                    displayedComponents: .hourAndMinute
                )
                .disabled(!viewModel.isPurchased)
            }
        } header: {
            Text("リマインダー")
        } footer: {
            if !viewModel.isPurchased {
                Text("プレミアム版で利用可能")
                    .foregroundStyle(.orange)
            }
        }
    }
    
    // MARK: - Data Section
    
    private var dataSection: some View {
        Section {
            // CSVエクスポート
            Button(action: {
                if let url = viewModel.exportToCSV() {
                    shareFile(url: url)
                }
            }) {
                HStack {
                    Image(systemName: "doc.text")
                        .foregroundStyle(.blue)
                        .frame(width: 30)
                    
                    Text("CSVエクスポート")
                        .foregroundStyle(viewModel.canExport ? .primary : .secondary)
                    
                    Spacer()
                    
                    if !viewModel.canExport {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }
            .disabled(!viewModel.canExport)
            
            // PDFレポート
            Button(action: {
                if let url = viewModel.exportToPDF() {
                    shareFile(url: url)
                }
            }) {
                HStack {
                    Image(systemName: "doc.richtext")
                        .foregroundStyle(.red)
                        .frame(width: 30)
                    
                    Text("PDFレポート出力")
                        .foregroundStyle(viewModel.canExport ? .primary : .secondary)
                    
                    Spacer()
                    
                    if !viewModel.canExport {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(.secondary)
                            .font(.caption)
                    }
                }
            }
            .disabled(!viewModel.canExport)
            
            Divider()
            
            // バックアップ
            Button(action: {
                if let url = viewModel.backupData() {
                    shareFile(url: url)
                }
            }) {
                HStack {
                    Image(systemName: "icloud.and.arrow.up")
                        .foregroundStyle(.green)
                        .frame(width: 30)
                    
                    Text("データバックアップ")
                }
            }
            
            // 復元
            Button(action: {
                // ファイルピッカーを表示
                // TODO: 実装
            }) {
                HStack {
                    Image(systemName: "icloud.and.arrow.down")
                        .foregroundStyle(.green)
                        .frame(width: 30)
                    
                    Text("データ復元")
                }
            }
        } header: {
            Text("データ管理")
        }
    }
    
    // MARK: - About Section
    
    private var aboutSection: some View {
        Section {
            Link(destination: URL(string: "https://example.com/privacy")!) {
                HStack {
                    Image(systemName: "hand.raised.fill")
                        .foregroundStyle(.blue)
                        .frame(width: 30)
                    
                    Text("プライバシーポリシー")
                    
                    Spacer()
                    
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(.secondary)
                }
            }
            
            HStack {
                Image(systemName: "info.circle.fill")
                    .foregroundStyle(.gray)
                    .frame(width: 30)
                
                Text("バージョン")
                
                Spacer()
                
                Text("1.0.0")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("アプリについて")
        }
    }
    
    // MARK: - Helper Methods
    
    private func shareFile(url: URL) {
        // TODO: Share sheetの実装
        print("Sharing file: \(url.path)")
    }
}

// MARK: - Preview

#Preview {
    SettingsView()
}
