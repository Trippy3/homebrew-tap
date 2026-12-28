# Neu Edit for Homebrew

[Neu Edit](https://github.com/Trippy3/neuedit) is a text editor for reading Markdown, HTML and code.
This tap installs the DMG of its releases. It needs a Mac with Apple silicon and macOS 15 or later.

```bash
brew install trippy3/tap/neuedit
```

Neu Edit is not notarized by Apple, so macOS stops it the first time. The
[README of Neu Edit](https://github.com/Trippy3/neuedit#readme) tells how to allow it.

| To | Quit Neu Edit, then run |
|---|---|
| Update | `brew upgrade --cask neuedit` |
| Remove | `brew uninstall --cask neuedit` |
| Take over an app of the same version that you installed from the DMG | `brew install --cask --adopt trippy3/tap/neuedit` |

- While Neu Edit runs, updating and removing stop, and the app stays as it was: it may hold unsaved edits.
- If Homebrew then says that the cask is not trusted, run `brew trust --cask trippy3/tap/neuedit`.
- Your settings in `~/.config/neuedit` are never removed.

Problems with Neu Edit itself belong in [its issues](https://github.com/Trippy3/neuedit/issues).

## 日本語

[Neu Edit](https://github.com/Trippy3/neuedit) を Homebrew で入れるための tap です。リリースの DMG をそのまま使います。Apple シリコンの Mac と macOS 15 以降が必要です。

```bash
brew install trippy3/tap/neuedit
```

Apple の公証を受けていないため、最初の起動は macOS が止めます。許可の手順は [Neu Edit の README](https://github.com/Trippy3/neuedit/blob/main/README.ja.md) にあります。

| したいこと | Neu Edit を終了してから実行 |
|---|---|
| 更新 | `brew upgrade --cask neuedit` |
| 削除 | `brew uninstall --cask neuedit` |
| DMG で入れた同じ版を引き継ぐ | `brew install --cask --adopt trippy3/tap/neuedit` |

- 起動中は、未保存の編集を守るため、更新も削除も途中で止まり、アプリは元のまま残ります。
- その後に「信頼されていない」と断られたら、`brew trust --cask trippy3/tap/neuedit` を実行してください。
- `~/.config/neuedit` の設定は消えません。
