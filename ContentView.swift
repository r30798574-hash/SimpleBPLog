import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            RecordView()
                .tabItem {
                    Label("記録", systemImage: "plus.circle.fill")
                }
            
            HistoryView()
                .tabItem {
                    Label("履歴", systemImage: "calendar")
                }
            
            ChartView()
                .tabItem {
                    Label("グラフ", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            SettingsView()
                .tabItem {
                    Label("設定", systemImage: "gearshape")
                }
        }
        .tint(.red)
    }
}

#Preview {
    ContentView()
}
