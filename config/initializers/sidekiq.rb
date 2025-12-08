require "sidekiq"
require "sidekiq-cron"

schedule_file = Rails.root.join("config/sidekiq_cron.yml")

if File.exist?(schedule_file)
  schedule = YAML.load_file(schedule_file)
  Sidekiq::Cron::Job.load_from_hash!(schedule)
end
