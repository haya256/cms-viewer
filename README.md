# cms-viewer

CMSのエクスポートデータを閲覧できるビューア
まずは、WordPressのエクスポートXML（WXR形式）への対応をちょっとずつやってみています。

## 技術スタック

- Ruby 3.3
- Sinatra
- Nokogiri
- ERB

## セットアップ

```bash
bundle install
```

## XMLファイルの配置

WordPressの管理画面から `ツール → エクスポート → すべてのコンテンツ` でXMLをダウンロードし、`data/export.xml` として配置する。

## 起動

```bash
ruby app.rb
```

ブラウザで http://localhost:4567 を開く。

## 機能

- 公開済み記事の一覧表示（タイトル・日付・カテゴリ）
- 記事詳細ページ（`/post/:slug`）
