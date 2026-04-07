require "rails_helper"

RSpec.describe "config/recurring.yml" do
  let(:config) { YAML.load_file(Rails.root.join("config/recurring.yml"), aliases: true) }

  EXPECTED_TASKS = %w[
    lapse_check
    deadline_reminder
    confirmation_overdue
    challenge_expiry
    challenge_check_in
    welcome_check_in
    welcome_weekly_summary
    clear_solid_queue_finished_jobs
  ].freeze

  it "registers all expected recurring tasks under the production environment" do
    production = config["production"]
    expect(production).to be_a(Hash), "expected a 'production:' top-level key"

    EXPECTED_TASKS.each do |task_key|
      expect(production).to have_key(task_key),
        "expected '#{task_key}' to be registered under production: in recurring.yml " \
        "(Solid Queue silently ignores top-level non-environment keys)"
    end
  end

  it "does not have job tasks at the YAML root (Solid Queue would silently ignore them)" do
    job_keys_at_root = config.keys - %w[default production development test staging]
    expect(job_keys_at_root).to be_empty,
      "found tasks at YAML root: #{job_keys_at_root.inspect}. Move them under an environment key."
  end
end
