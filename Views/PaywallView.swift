import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var storeKitManager = StoreKitManager()
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // ヒーローセクション
                    heroSection
                    
                    // 価値訴求
                    valuePropsSection
                    
                    // 機能比較
                    comparisonSection
                    
                    // 価格・購入ボタン
                    purchaseSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    // MARK: - Hero Section
    
    private var heroSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart.text.square.fill")
                .font(.system(size: 64))
                .foregroundStyle(.red)
            
            Text("プレミアム版")
                .font(.title)
                .fontWeight(.bold)
            
            Text("個人情報ゼロ・広告ゼロの\n安心な血圧記録")
                .font(.headline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 24)
    }
    
    // MARK: - Value Props
    
    private var valuePropsSection: some View {
        VStack(spacing: 16) {
            ValuePropRow(
                icon: "lock.shield.fill",
                iconColor: .green,
                title: "個人情報ゼロ",
                description: "年収・家族構成などは聞きません"
            )
            
            ValuePropRow(
                icon: "eye.slash.fill",
                iconColor: .blue,
                title: "広告ゼロ",
                description: "操作を邪魔する広告は表示されません"
            )
            
            ValuePropRow(
                icon: "chart.line.uptrend.xyaxis",
                iconColor: .orange,
                title: "全期間グラフ",
                description: "過去のデータをいつでも確認"
            )
            
            ValuePropRow(
                icon: "square.and.arrow.up",
                iconColor: .purple,
                title: "データエクスポート",
                description: "医師に見せるPDF/CSV出力"
            )
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Comparison
    
    private var comparisonSection: some View {
        VStack(spacing: 0) {
            // ヘッダー
            HStack {
                Text("機能比較")
                    .font(.headline)
                
                Spacer()
                
                Text("無料版")
                    .font(.caption)
                    .frame(width: 60)
                
                Text("プレミアム")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .frame(width: 60)
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
            .background(Color(.systemGray6))
            
            Divider()
            
            // 機能リスト
            VStack(spacing: 0) {
                ComparisonRow(feature: "血圧記録", free: true, premium: true)
                ComparisonRow(feature: "7日間グラフ", free: true, premium: true)
                ComparisonRow(feature: "全期間グラフ", free: false, premium: true)
                ComparisonRow(feature: "CSVエクスポート", free: false, premium: true)
                ComparisonRow(feature: "PDFレポート", free: false, premium: true)
                ComparisonRow(feature: "リマインダー", free: false, premium: true)
            }
        }
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Purchase Section
    
    private var purchaseSection: some View {
        VStack(spacing: 16) {
            // 価格
            VStack(spacing: 8) {
                Text("¥480")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(.red)
                
                Text("買い切り")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            // 購入ボタン
            Button(action: {
                Task {
                    await storeKitManager.purchase()
                }
            }) {
                if storeKitManager.isPurchasing {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding()
                } else {
                    Text("購入する")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                }
            }
            .disabled(storeKitManager.isPurchasing)
            
            // 復元ボタン
            Button(action: {
                Task {
                    await storeKitManager.restorePurchases()
                }
            }) {
                Text("購入を復元")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 8)
            
            // 注記
            Text("購入は一度だけ。追加料金はありません。")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Supporting Views

struct ValuePropRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(iconColor)
                .frame(width: 32)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .fontWeight(.semibold)
                
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct ComparisonRow: View {
    let feature: String
    let free: Bool
    let premium: Bool
    
    var body: some View {
        HStack {
            Text(feature)
                .font(.subheadline)
            
            Spacer()
            
            // 無料版
            Image(systemName: free ? "checkmark" : "xmark")
                .foregroundStyle(free ? .green : .secondary)
                .frame(width: 60)
            
            // プレミアム
            Image(systemName: premium ? "checkmark" : "xmark")
                .foregroundStyle(premium ? .green : .secondary)
                .frame(width: 60)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        
        Divider()
            .padding(.leading)
    }
}

// MARK: - Preview

#Preview {
    PaywallView()
}
