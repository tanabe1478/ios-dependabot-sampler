# iOS Dependabot Sampler

## Overview

GitHub Dependabot + SwiftPM の最小検証プロジェクト。

## Key Files

- `Package.swift` - 依存定義。URL は https:// + .git 接尾辞で統一
- `Package.resolved` - ロックファイル。git にコミット必須
- `.github/dependabot.yml` - Dependabot 設定（swift エコシステム、daily、JST 09:00）

## Important Notes

- Package.resolved を .gitignore に追加しないこと
- Package.swift の url と Package.resolved の location は完全一致が必要
- Dependabot は .xcodeproj 内の Package.resolved を検知できない
