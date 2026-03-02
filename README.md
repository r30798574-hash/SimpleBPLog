# SimpleBPLog

シンプル血圧記録 - iOSアプリ

## プロジェクト構成

```
SimpleBPLog/
├── SimpleBPLogApp.swift          # アプリエントリーポイント
├── ContentView.swift             # タブビュー（メイン画面）
│
├── Models/                       # データモデル
│   ├── BloodPressureRecord.swift # 血圧記録（値型）
│   ├── TimeOfDay.swift           # 朝/夜のEnum
│   └── AppSettings.swift         # アプリ設定
│
├── Data/                         # データ層
│   ├── PersistenceController.swift         # Core Dataスタック
│   ├── BloodPressureRecordEntity+CoreDataClass.swift
│   └── SimpleBPLog.xcdatamodeld/           # Core Dataモデル
│
├── ViewModels/                   # ビューモデル（MVVM）
│   ├── RecordViewModel.swift     # 記録画面
│   ├── HistoryViewModel.swift    # 履歴画面
│   ├── ChartViewModel.swift      # グラフ画面
│   └── SettingsViewModel.swift   # 設定画面
│
├── Views/                        # ビュー
│   ├── RecordView.swift          # 記録画面（ホーム）
│   ├── HistoryView.swift         # 履歴（カレンダー+リスト）
│   ├── ChartView.swift           # グラフ
│   ├── SettingsView.swift        # 設定
│   └── PaywallView.swift         # 課金画面
│
└── Services/                     # サービス層
    └── StoreKitManager.swift     # 課金管理
```

## 技術スタック

- **UI**: SwiftUI
- **データベース**: Core Data
- **グラフ**: Swift Charts (iOS 16+)
- **課金**: StoreKit 2
- **通知**: UserNotifications

## 対応OS

- iOS 16.0以上

## Xcode プロジェクト作成手順

このファイルはコードのみです。Xcodeでプロジェクトを作成してください：

1. Xcodeを開く
2. File → New → Project
3. iOS → App を選択
4. Product Name: **SimpleBPLog**
5. Interface: **SwiftUI**
6. Language: **Swift**
7. Storage: **Core Data**（チェックを入れる）
8. 作成したプロジェクトフォルダに、このフォルダ内のファイルをコピー

## 進捗

### ✅ Week 1: 基本機能
- [x] Day 1: プロジェクト作成、Core Dataモデル、MVVMアーキテクチャ
- [x] Day 2: 記録画面UI + 入力バリデーション
- [x] Day 3: Core Data保存・読み込み・編集・削除
- [x] Day 4: 履歴画面（カレンダー + リスト表示）
- [x] Day 5: グラフ画面（Swift Charts + WHO基準ライン）
- [x] Day 6-7: 設定画面、リマインダー通知
- [x] Day 8: StoreKit 2 買い切り課金実装
- [x] Day 9: Paywall画面

### 🚧 Week 2: 機能完成
- [ ] Day 10: CSVエクスポート + PDFレポート出力
- [ ] Day 11: データバックアップ・復元
- [ ] Day 12: テスト・バグ修正・アクセシビリティ
- [ ] Day 13-14: App Store申請準備

## 次のステップ

1. **Xcodeでプロジェクト作成**（上記手順）
2. **コードをコピー**
3. **ビルドして動作確認**
4. **Day 10以降の実装**（CSV/PDF出力、バックアップ）

---

作成日: 2026-03-02
