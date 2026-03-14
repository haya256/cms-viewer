# config.ru
# RackがSinatraアプリを起動するためのエントリーポイント
require_relative "app"
run Sinatra::Application
