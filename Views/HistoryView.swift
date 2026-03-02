import SwiftUI

struct HistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: HistoryViewModel
    
    init() {
        _viewModel = StateObject(wrappedValue: HistoryViewModel(viewContext: PersistenceController.preview.container.viewContext))
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // カレンダー
                calendarView
                
                Divider()
                
                // 選択日の記録リスト
                recordsList
            }
            .navigationTitle("履歴")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    monthNavigationButtons
                }
            }
        }
    }
    
    // MARK: - Calendar View
    
    private var calendarView: some View {
        VStack(spacing: 16) {
            // 月表示
            Text(viewModel.currentMonth, formatter: monthFormatter)
                .font(.title2)
                .fontWeight(.semibold)
            
            // 曜日ヘッダー
            HStack {
                ForEach(weekdaySymbols, id: \.self) { symbol in
                    Text(symbol)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                }
            }
            
            // カレンダーグリッド
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 8) {
                ForEach(calendarDays, id: \.self) { date in
                    if let date = date {
                        calendarCell(for: date)
                    } else {
                        Color.clear
                            .frame(height: 60)
                    }
                }
            }
        }
        .padding()
    }
    
    private func calendarCell(for date: Date) -> some View {
        let isSelected = Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate)
        let isToday = Calendar.current.isDateInToday(date)
        let records = viewModel.recordsFor(date: date)
        let bpText = viewModel.bloodPressureText(for: date)
        let bpColor = viewModel.bloodPressureColor(for: date)
        
        return VStack(spacing: 2) {
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.system(size: 14, weight: isSelected ? .bold : .regular))
                .foregroundStyle(isSelected ? .white : .primary)
            
            if let bpText = bpText {
                Text(bpText)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(isSelected ? .white : (bpColor ?? .primary))
                    .lineLimit(1)
            }
        }
        .frame(height: 60)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.red : (isToday ? Color.red.opacity(0.1) : Color.clear))
        )
        .onTapGesture {
            viewModel.selectedDate = date
        }
    }
    
    // MARK: - Records List
    
    private var recordsList: some View {
        let records = viewModel.recordsFor(date: viewModel.selectedDate)
        
        return Group {
            if records.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    
                    Text("この日の記録はありません")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(records) { record in
                        RecordRowView(record: record)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            viewModel.deleteRecord(records[index])
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
    }
    
    // MARK: - Month Navigation
    
    private var monthNavigationButtons: some View {
        HStack(spacing: 16) {
            Button(action: { viewModel.moveToPreviousMonth() }) {
                Image(systemName: "chevron.left")
            }
            
            Button(action: { viewModel.moveToNextMonth() }) {
                Image(systemName: "chevron.right")
            }
        }
    }
    
    // MARK: - Helper Properties
    
    private var monthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy年M月"
        return formatter
    }
    
    private var weekdaySymbols: [String] {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ja_JP")
        return formatter.shortWeekdaySymbols ?? []
    }
    
    private var calendarDays: [Date?] {
        let calendar = Calendar.current
        let month = viewModel.currentMonth
        
        let range = calendar.range(of: .day, in: .month, for: month)!
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: month))!
        let firstWeekday = calendar.component(.weekday, from: firstDay)
        
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                // 無料版の制限チェック
                let daysAgo = calendar.dateComponents([.day], from: date, to: Date()).day ?? 0
                
                if viewModel.isPurchased || daysAgo <= viewModel.freeDaysLimit {
                    days.append(date)
                } else {
                    days.append(nil)
                }
            }
        }
        
        return days
    }
}

// MARK: - Record Row View

struct RecordRowView: View {
    let record: BloodPressureRecord
    
    var body: some View {
        HStack(spacing: 16) {
            // アイコン
            Image(systemName: record.timeOfDay.icon)
                .font(.title2)
                .foregroundStyle(record.timeOfDay == .morning ? .orange : .purple)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                // 血圧値
                HStack(spacing: 4) {
                    Text("\(record.systolic)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    
                    Text("/")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(.secondary)
                    
                    Text("\(record.diastolic)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                }
                .foregroundStyle(record.bpLevel.color)
                
                // 時刻
                Text(record.measuredAt, formatter: timeFormatter)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // 脈拍
            if let pulse = record.pulse {
                VStack(alignment: .trailing) {
                    Text("\(pulse)")
                        .font(.system(size: 20, weight: .semibold, design: .rounded))
                    Text("bpm")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    private var timeFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter
    }
}

// MARK: - Preview

#Preview {
    HistoryView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
