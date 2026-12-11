# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
# Prevent database truncation if the environment is production
abort("The Rails environment is running in production mode!") if Rails.env.production?
# Uncomment the line below in case you have `--require rails_helper` in the `.rspec` file
# that will avoid rails generators crashing because migrations haven't been run yet
# return unless Rails.env.test?
require 'rspec/rails'

# WebMock（偽のHTTPリクエストを使うためのgem）をRSpecで使えるようにする設定
require 'webmock/rspec'
# WebMockはデフォルトの設定で、全てのリクエストをブロックしてしまう。ということはシステムテストができなくなるため、リクエストをtrueにする
WebMock.allow_net_connect!
# Add additional requires below this line. Rails is not loaded until this point!

# Requires supporting ruby files with custom matchers and macros, etc, in
# spec/support/ and its subdirectories. Files matching `spec/**/*_spec.rb` are
# run as spec files by default. This means that files in spec/support that end
# in _spec.rb will both be required and run as specs, causing the specs to be
# run twice. It is recommended that you do not name files matching this glob to
# end with _spec.rb. You can configure this pattern with the --pattern
# option on the command line or in ~/.rspec, .rspec or `.rspec-local`.
#
# The following line is provided for convenience purposes. It has the downside
# of increasing the boot-up time by auto-requiring all files in the support
# directory. Alternatively, in the individual `*_spec.rb` files, manually
# require only the support files necessary.
#
Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

# Ensures that the test database schema matches the current schema file.
# If there are pending migrations it will invoke `db:test:prepare` to
# recreate the test database by loading the schema.
# If you are not using ActiveRecord, you can remove these lines.
begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  # Remove this line if you're not using ActiveRecord or ActiveRecord fixtures
  config.fixture_paths = [
    Rails.root.join('spec/fixtures')
  ]

  # RSpecで時間を操作するためのTimeHelpersを使えるように設定
  config.include ActiveSupport::Testing::TimeHelpers
  # If you're not using ActiveRecord, or you'd prefer not to run each of your
  # examples within a transaction, remove the following line or assign false
  # instead of true.
  config.use_transactional_fixtures = true

  # You can uncomment this line to turn off ActiveRecord support entirely.
  # config.use_active_record = false

  # RSpec Rails uses metadata to mix in different behaviours to your tests,
  # for example enabling you to call `get` and `post` in request specs. e.g.:
  #
  #     RSpec.describe UsersController, type: :request do
  #       # ...
  #     end
  #
  # The different available types are documented in the features, such as in
  # https://rspec.info/features/8-0/rspec-rails
  #
  # You can also infer these behaviours automatically by location, e.g.
  # /spec/models would pull in the same behaviour as `type: :model` but this
  # behaviour is considered legacy and will be removed in a future version.
  #
  # To enable this behaviour uncomment the line below.
  # ディレクトリからテストの種類を自動で決める設定
  # https://relishapp.com/rspec/rspec-rails/docs/view-specs/view-spec
  config.infer_spec_type_from_file_location!

  # Filter lines from Rails gems in backtraces.
  config.filter_rails_from_backtrace!
  # arbitrary gems may also be filtered via:
  # config.filter_gems_from_backtrace("gem name")

  # system specでテストを動かすブラウザの設定
  config.before(:each, type: :system) do
    # CIのシステムテストがかなりの頻度でNet::ReadTimeout with #<TCPSocket:(closed)>エラーになる
    # これはシステムテストがブラウザへの通信がタイムアウトしているためらしい
    # seleniumはChromeと通信していて、その通信がタイムアウトしているからかもしれない
    # https://qiita.com/kazutosato/items/5e123aaa6d37c8486053#:~:text=system%E3%83%86%E3%82%B9%E3%83%88%E3%81%A7%20Net%3A%3AReadTimeout%20%E3%81%8C%E5%87%BA%E3%82%8B%E3%81%A8%E3%81%8D%E3%81%AE%E5%AF%BE%E5%BF%9C
    driven_by :remote_chrome # ,options: { timeout: 60 }
    Capybara.server_host = IPSocket.getaddress(Socket.gethostname)
    Capybara.server_port = 4444
    Capybara.app_host = "http://#{Capybara.server_host}:#{Capybara.server_port}"
    Capybara.ignore_hidden_elements = false
    # https://github.com/teamcapybara/capybara#:~:text=Capybara.default_max_wait_time%20%3D%205
    # CIのシステムテストがかなりの頻度でNet::ReadTimeout with #<TCPSocket:(closed)>エラーになる
    # これはシステムテストがブラウザへの通信がタイムアウトしているためらしい
    # capybaraはテストの書き方を提供する道具（visitなど）だが、その命令が終わるまでまつという時間を伸ばすことで変わるか
    # 最大60秒まつ設定にして、どうなるか確認
    Capybara.default_max_wait_time = 60
  end

  config.include FactoryBot::Syntax::Methods
end
