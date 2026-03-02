import SwiftUI

struct RecordView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: RecordViewModel
    
    init() {
        // プレビュー用の初期化
        _viewModel = StateObject(wrappedValue: RecordViewModel(viewContext: PersistenceController.preview.container.viewContext))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 今日のサマリー
                    todaySummaryCard
                    
                    // 入力フォーム
                    inputForm
                    
                    // 血圧レベル表示
                    if let level = viewModel.currentBPLevel {
                        bpLevelIndicator(level: level)
                    }
                    
                    // 保存ボタン
                    saveButton
                }
                .padding()
            }
            .navigationTitle("血圧記録")
            .navigationBarTitleDisplayMode(.large)
            .alert("保存しました", isPresented: $viewModel.showingSaveSuccess) {
                Button("OK", role: .cancel) { }
            }
            .alert("エラー", isPresented: .viewModel.errorMessage != nil, presenting: viewModel.errorMessage) { _ in
                Button("OK", role: .cancel) { }
            } message: { message in
                Text(message)
            }
        }
    }
    
    // MARK: - View Components
    
    private var todaySummaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("今日の記録")
                .font(.headline)
                .foregroundStyle(.secondary)
            
            Text(viewModel.todaySummaryText)
                .font(.title2)
                .fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private var inputForm: some View {
        VStack(spacing: 20) {
            // 朝/夜トグル
            Picker("測定タイミング", selection: $viewModel.selectedTimeOfDay) {
                ForEach(TimeOfDay.allCases, id: \.self) { time in
                    Label(time.rawValue, systemImage: time.icon)
                        .tag(time)
                }
            }
            .pickerStyle(.segmented)
            
            // 血圧入力
            HStack(spacing: 16) {
                // 最高血圧
                VStack {
                    Text("最高血圧")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    TextField("120", text: $viewModel.systolic)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .keyboardType(.numberPad)
                        .frame(width: 100)
                }
                
                Text("/")
                    .font(.system(size: 36, weight: .light))
                    .foregroundStyle(.secondary)
                
                // 最低血圧
                VStack {
                    Text("最低血圧")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    TextField("80", text: $viewModel.diastolic)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .keyboardType(.numberPad)
                        .frame(width: 100)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            // 脈拍（任意）
            VStack(alignment: .leading) {
                Text("脈拍（任意）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                HStack {
                    TextField("60", text: $viewModel.pulse)
                        .font(.system(size: 24, weight: .medium, design: .rounded))
                        .multilineTextAlignment(.center)
                        .keyboardType(.numberPad)
                        .frame(width: 80)
                    
                    Text("bpm")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
            
            // メモ（任意）
            VStack(alignment: .leading) {
                Text("メモ（任意）")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                TextField("体調やメモを入力...", text: $viewModel.memo, axis: .vertical)
                    .lineLimit(2...4)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
    }
    
    private func bpLevelIndicator(level: BPLevel) -> some View {
        HStack {
            Circle()
                .fill(level.color)
                .frame(width: 16, height: 16)
            
            Text(level.rawValue)
                .font(.headline)
                .foregroundStyle(level.color)
        }
        .padding()
        .background(level.color.opacity(0.1))
        .cornerRadius(8)
    }
    
    private var saveButton: some View {
        Button(action: {
            viewModel.saveRecord()
        }) {
            Text("保存")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(viewModel.isValidInput ? Color.red : Color.gray)
                .cornerRadius(12)
        }
        .disabled(!viewModel.isValidInput)
    }
}

// MARK: - Alert Extension

extension Binding where Value == Bool {
    init?<T>(isPresented: Binding<T?>) {
        guard let binding = isPresented.projectedValue as? Binding<Bool> else {
            return nil
        }
        self = binding
    }
}

// MARK: - Preview

#Preview {
    RecordView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
