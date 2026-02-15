# iOS Dependabot Sampler

GitHub Dependabot が Xcode + iOS + SwiftPM 構成で Swift パッケージのアップデートを検知し、PR を自動作成する仕組みの最小検証プロジェクト。

## 構成

Dependabot の Swift エコシステムサポートは `Package.swift`（マニフェスト）と `Package.resolved`（ロックファイル）のみで動作する。Xcode プロジェクト（`.xcodeproj`）は不要。

```
.
├── .github/dependabot.yml    # Dependabot 設定
├── Package.swift             # 依存定義（iOS platform 宣言付き）
├── Package.resolved          # ロックファイル（コミット必須）
└── Sources/                  # 最小ソース
```

## 依存ライブラリ

Dependabot が即座にアップデート PR を作成することを検証するため、意図的に古いマイナーバージョンに固定している。

| ライブラリ | ピン留め | 制約範囲 | 最新 |
|-----------|---------|---------|------|
| [Alamofire](https://github.com/Alamofire/Alamofire) | 5.10.0 | 5.10.0..<5.11.0 | 5.11.1 |
| [Kingfisher](https://github.com/onevcat/Kingfisher) | 8.5.0 | 8.5.0..<8.6.0 | 8.6.2 |

## Dependabot が動作する条件

1. `Package.swift` が指定ディレクトリに存在すること
2. `Package.resolved` が同じディレクトリに存在し、git にコミットされていること
3. `Package.swift` の `url` と `Package.resolved` の `location` が完全一致すること（`.git` 接尾辞含む）
4. URL は `https://` 形式であること（`git@` scp 形式は不可）

## 検証手順

1. GitHub リポジトリの **Settings > Code security and analysis** で Dependabot version updates が有効か確認
2. **Insights > Dependency graph > Dependabot** で swift エコシステムのステータス確認
3. スケジュール時刻（09:00 JST）以降に PR が作成されることを確認

## 注意事項

- Xcode の GUI で追加した SPM 依存は `.xcodeproj` 内部に `Package.resolved` が格納されるため、Dependabot は検知できない（[dependabot-core #7694](https://github.com/dependabot/dependabot-core/issues/7694)）
- GitHub UI の「Check for updates」ボタンでは PR は生成されない。スケジュール実行を待つ必要がある

## 参考

- [GitHubのDependabotでSwift Packageのアップデート監視](https://zenn.dev/kyome/articles/95cb3c551bf466)
- [Dependabotの導入について](https://zenn.dev/coconala/articles/1bf6256bf11ec2)
