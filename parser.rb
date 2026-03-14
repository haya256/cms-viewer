# parser.rb
# WordPressエクスポートXML（WXR形式）を読み込み、記事データを返すクラス

require "nokogiri"

class WxrParser
  # 記事1件を表すシンプルな構造体
  Post = Struct.new(:id, :title, :slug, :date, :content, :categories, keyword_init: true)

  def initialize(filepath)
    file = File.read(filepath)
    @doc = Nokogiri::XML(file)

    # wp:, content: などの名前空間を除去して、タグ名だけで検索できるようにする
    @doc.remove_namespaces!
  end

  # 公開済みの投稿記事を全件返す
  def posts
    # <item> 要素をすべて取得し、投稿かつ公開済みのものだけ絞り込む
    @doc.xpath("//item").each_with_object([]) do |item, result|
      next unless item.at_xpath("post_type")&.text == "post"
      next unless item.at_xpath("status")&.text == "publish"

      result << build_post(item)
    end
  end

  # slug で記事を1件検索して返す。見つからなければ nil
  def find_by_slug(slug)
    posts.find { |post| post.slug == slug }
  end

  private

  # Nokogiri の item ノードから Post オブジェクトを組み立てる
  def build_post(item)
    id    = item.at_xpath("post_id")&.text.to_i
    title = item.at_xpath("title")&.text.to_s.strip
    date  = item.at_xpath("post_date")&.text.to_s

    # slug が空の場合は ID を文字列にしてフォールバック
    raw_slug = item.at_xpath("post_name")&.text.to_s.strip
    slug = raw_slug.empty? ? id.to_s : raw_slug

    # content:encoded の中身をそのまま取得（CDATA含む）
    content = item.at_xpath("encoded")&.text.to_s

    # カテゴリ名を配列で取得（domain="category" の <category> タグ）
    categories = item.xpath("category[@domain='category']").map(&:text)

    Post.new(id: id, title: title, slug: slug, date: date, content: content, categories: categories)
  end
end
