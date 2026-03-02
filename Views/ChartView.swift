import SwiftUI
import Charts

struct ChartView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: ChartViewModel
    
    init() {
        _viewModel = StateObject(wrappedValue: ChartViewModel(viewContext: PersistenceController.preview.container.viewContext))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // 期間選択
                    periodPicker
                    
                    // 統計サマリー
                    if viewModel.isPurchased {
                        statisticsCards
                    }
                    
                    // 血圧グラフ
                    bloodPressureChart
                    
                    // 脈拍グラフ
                    if viewModel.chartData.contains(where: { $0.pulse != nil }) {
                        pulseChart
                    }
                    
                    // WHO基準説明
                    whoLegend
                }
                .padding()
            }
            .navigationTitle("グラフ")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $viewModel.showingPaywall) {
                PaywallView()
            }
        }
    }
    
    // MARK: - Period Picker
    
    private var periodPicker: some View {
        HStack(spacing: 8) {
            ForEach(ChartViewModel.ChartPeriod.allCases, id: \.self) { period in
                Button(action: {
                    viewModel.selectPeriod(period)
                }) {
                    Text(period.rawValue)
                        .font(.subheadline)
                        .fontWeight(viewModel.selectedPeriod == period ? .semibold : .regular)
                        .foregroundStyle(viewModel.selectedPeriod == period ? .white : .primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(viewModel.selectedPeriod == period ? Color.red : Color(.systemGray5))
                        )
                }
            }
        }
    }
    
    // MARK: - Statistics Cards
    
    private var statisticsCards: some View {
        HStack(spacing: 12) {
            if let avgSystolic = viewModel.averageSystolic,
               let avgDiastolic = viewModel.averageDiastolic {
                StatCard(
                    title: "平均血圧",
                    value: "\(Int(avgSystolic))/\(Int(avgDiastolic))",
                    unit: "mmHg"
                )
            }
            
            if let avgPulse = viewModel.averagePulse {
                StatCard(
                    title: "平均脈拍",
                    value: "\(Int(avgPulse))",
                    unit: "bpm"
                )
            }
        }
    }
    
    // MARK: - Blood Pressure Chart
    
    private var bloodPressureChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("血圧推移")
                .font(.headline)
            
            Chart {
                // WHO基準ライン
                RuleMark(y: .value("WHO正常", viewModel.whoNormalSystolic))
                    .foregroundStyle(.green.opacity(0.3))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                
                RuleMark(y: .value("WHO高血圧", viewModel.whoHighSystolic))
                    .foregroundStyle(.red.opacity(0.3))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                
                // 最高血圧
                ForEach(viewModel.chartData) { point in
                    LineMark(
                        x: .value("日付", point.date, unit: .day),
                        y: .value("最高血圧", point.systolic)
                    )
                    .foregroundStyle(.red)
                    
                    PointMark(
                        x: .value("日付", point.date, unit: .day),
                        y: .value("最高血圧", point.systolic)
                    )
                    .foregroundStyle(.red)
                }
                
                // 最低血圧
                ForEach(viewModel.chartData) { point in
                    LineMark(
                        x: .value("日付", point.date, unit: .day),
                        y: .value("最低血圧", point.diastolic)
                    )
                    .foregroundStyle(.blue)
                    
                    PointMark(
                        x: .value("日付", point.date, unit: .day),
                        y: .value("最低血圧", point.diastolic)
                    )
                    .foregroundStyle(.blue)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .frame(height: 250)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - Pulse Chart
    
    private var pulseChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("脈拍推移")
                .font(.headline)
            
            Chart {
                ForEach(viewModel.chartData.filter { $0.pulse != nil }) { point in
                    if let pulse = point.pulse {
                        LineMark(
                            x: .value("日付", point.date, unit: .day),
                            y: .value("脈拍", pulse)
                        )
                        .foregroundStyle(.orange)
                        
                        PointMark(
                            x: .value("日付", point.date, unit: .day),
                            y: .value("脈拍", pulse)
                        )
                        .foregroundStyle(.orange)
                    }
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month().day())
                }
            }
            .frame(height: 200)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    // MARK: - WHO Legend
    
    private var whoLegend: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("WHO基準")
                .font(.headline)
            
            HStack(spacing: 16) {
                LegendItem(color: .green, text: "正常 (<120/80)")
                LegendItem(color: .yellow, text: "高め (120-129/<80)")
            }
            
            HStack(spacing: 16) {
                LegendItem(color: .orange, text: "高血圧1度 (130-139/80-89)")
                LegendItem(color: .red, text: "高血圧2度 (≥140/90)")
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Supporting Views

struct StatCard: View {
    let title: String
    let value: String
    let unit: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct LegendItem: View {
    let color: Color
    let text: String
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(text)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Preview

#Preview {
    ChartView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
