FactoryBot.define do
  factory :aktion do
    user
    timeslot { Aktion.current_timeslot }
    focus { "Deep work on OCL" }
    choice_confirmed { true }
    completed { false }
  end
end
