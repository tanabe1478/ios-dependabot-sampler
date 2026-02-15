# iOS Dependabot Sampler

GitHub Dependabot が iOS + SwiftPM 構成で Swift パッケージのアップデートを検知し、PR を自動作成する仕組みの最小検証プロジェクト。

実際にこのリポジトリで Dependabot が PR を自動作成することを確認済み（プッシュ後数分で検知・PR 作成された）。

## 前提知識

- Dependabot は `package-ecosystem: "swift"` で SwiftPM をサポートしている
- Dependabot が認識するのは `Package.swift` + `Package.resolved` のペアのみ
- Xcode の GUI（File > Add Package Dependencies）で追加した依存は `.xcodeproj` 内部に `Package.resolved` が格納されるため、**Dependabot は検知できない**（[dependabot-core #7694](https://github.com/dependabot/dependabot-core/issues/7694)）
- そのため、ルートまたはサブディレクトリに独立した `Package.swift` を配置するアプローチが必要

## 自分のプロジェクトで再現する手順

### Step 1: Package.swift を作成する

リポジトリのルート（またはサブディレクトリ）に `Package.swift` を配置する。

```swift
// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "IOSDependabotSampler",
    platforms: [
        .iOS(.v15),
    ],
    products: [
        .library(
            name: "IOSDependabotSampler",
            targets: ["IOSDependabotSampler"]
        ),
    ],
    dependencies: [
        // 意図的に古いマイナーバージョンに固定して Dependabot の検知を確認する
        .package(
            url: "https://github.com/Alamofire/Alamofire.git",
            .upToNextMinor(from: "5.10.0")
        ),
        .package(
            url: "https://github.com/onevcat/Kingfisher.git",
            .upToNextMinor(from: "8.5.0")
        ),
    ],
    targets: [
        .target(
            name: "IOSDependabotSampler",
            dependencies: [
                "Alamofire",
                "Kingfisher",
            ]
        ),
    ]
)
```

ポイント:
- URL は **`https://`** 形式で **`.git` 接尾辞**を付ける（`git@` scp 形式は不可）
- `.upToNextMinor(from:)` で意図的に古いバージョンに固定すると、Dependabot が即座に更新 PR を作成してくれるので動作確認しやすい

### Step 2: Package.resolved を生成する

```bash
swift package resolve
```

生成後、以下を必ず確認する:

- `Package.resolved` の `location` と `Package.swift` の `url` が**完全一致**していること（`.git` の有無を含む）
- 一致していないと Dependabot が**黙ってスキップ**する

```bash
# 確認例
cat Package.resolved | grep location
# "location" : "https://github.com/Alamofire/Alamofire.git",
# "location" : "https://github.com/onevcat/Kingfisher.git",
```

### Step 3: .github/dependabot.yml を作成する

```yaml
version: 2
updates:
  - package-ecosystem: "swift"
    directory: "/"
    schedule:
      interval: "daily"
      timezone: "Asia/Tokyo"
      time: "09:00"
    open-pull-requests-limit: 10
    labels:
      - "dependencies"
      - "swift"
```

- `directory` は `Package.swift` が置かれたディレクトリを指定する（サブディレクトリなら `"/AppPackage"` 等）
- `interval` は `"daily"`, `"weekly"`, `"monthly"` から選択

### Step 4: Package.resolved をコミットしてプッシュする

```bash
git add Package.swift Package.resolved .github/dependabot.yml Sources/
git commit -m "feat: add Dependabot configuration for SwiftPM"
git push
```

**重要**: `Package.resolved` は `.gitignore` に追加しないこと。Dependabot はこのファイルがないと動作しない。

### Step 5: 動作確認

1. GitHub リポジトリの **Insights > Dependency graph > Dependabot** タブを開く
2. `swift` エコシステムのエントリが表示されていることを確認する
3. 初回はプッシュ後数分で Dependabot が実行され、PR が自動作成される

## 検証結果

このリポジトリでは、プッシュ後数分で以下の PR が自動作成された:

| PR | 内容 | バージョン更新 |
|----|------|-------------|
| [#2](https://github.com/tanabe1478/ios-dependabot-sampler/pull/2) | Bump Alamofire | 5.10.2 → 5.11.1 |
| [#1](https://github.com/tanabe1478/ios-dependabot-sampler/pull/1) | Bump Kingfisher | 8.5.0 → 8.6.2 |

## ファイル構成

```
.
├── .github/
│   └── dependabot.yml          # Dependabot 設定
├── .gitignore                   # Package.resolved は除外しない
├── Package.swift                # 依存定義（iOS platform 宣言付き）
├── Package.resolved             # ロックファイル（コミット必須）
└── Sources/
    └── IOSDependabotSampler/
        └── IOSDependabotSampler.swift
```

## よくあるハマりどころ

| 問題 | 原因 | 対策 |
|------|------|------|
| Dependabot が依存を検知しない | `Package.resolved` が未コミット | `.gitignore` を確認し、`git ls-files Package.resolved` で追跡されているか確認 |
| 特定の依存だけ PR が作られない | `Package.swift` の URL と `Package.resolved` の location が不一致 | `.git` 接尾辞の有無を統一する |
| Dependabot がエラーになる | `git@github.com:` 形式の URL を使用 | `https://github.com/` 形式に変更する |
| `upToNextMajor` で PR が来ない | 制約範囲内の最新バージョンに既に解決済み | 検証目的なら `.upToNextMinor` で古いバージョンに固定する |
| Xcode プロジェクトの依存が検知されない | Xcode GUI で追加した依存は `.xcodeproj` 内に Package.resolved が格納される | ルートまたはサブディレクトリに独立した `Package.swift` を配置する |

## 参考

- [GitHubのDependabotでSwift Packageのアップデート監視](https://zenn.dev/kyome/articles/95cb3c551bf466)
- [Dependabotの導入について](https://zenn.dev/coconala/articles/1bf6256bf11ec2)
- [dependabot-core: Support projects with Package.resolved but using .xcodeproj](https://github.com/dependabot/dependabot-core/issues/7694)
