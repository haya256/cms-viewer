# app.rb
# Sinatra のメインファイル。ルーティングとビューの定義

require "sinatra"
require_relative "parser"

# ----------------------------
# 起動時に XML を読み込む
# ----------------------------
XML_PATH = File.join(__dir__, "data", "export.xml")

if File.exist?(XML_PATH)
  PARSER = WxrParser.new(XML_PATH)
  puts "XML loaded: #{XML_PATH}"
else
  # ファイルが無くてもサーバーは起動できるようにしておく
  PARSER = nil
  puts "WARNING: #{XML_PATH} が見つかりません。data/ に export.xml を置いてください。"
end

# ----------------------------
# ヘルパーメソッド
# ----------------------------
helpers do
  # XMLが読み込まれていなければエラーページを返す
  def require_parser!
    halt 503, erb(:no_xml) if PARSER.nil?
  end

  # 日時文字列を読みやすい形式に変換する（例: "2024-01-15 12:00:00" → "2024-01-15"）
  def format_date(date_str)
    date_str.to_s[0, 10]
  end
end

# ----------------------------
# ルーティング
# ----------------------------

# トップページ：公開済み記事の一覧
get "/" do
  require_parser!
  @posts = PARSER.posts
  erb :index
end

# 記事詳細ページ
get "/post/:slug" do
  require_parser!
  @post = PARSER.find_by_slug(params[:slug])

  # 記事が見つからなければ 404
  halt 404, erb(:not_found) if @post.nil?

  erb :post
end
