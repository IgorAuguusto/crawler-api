namespace :dev do
  desc "Initializer Redis, Sidekiq and Rails server"
  task up: :environment do
    puts "Initializer Redis..."
    system("redis-server --daemonize yes")

    puts "Initializer Sidekiq..."
    Thread.new do
      system("bundle exec sidekiq -C config/sidekiq.yml")
    end

    puts "Initializer Rails..."
    exec("rails s")  
  end
end
