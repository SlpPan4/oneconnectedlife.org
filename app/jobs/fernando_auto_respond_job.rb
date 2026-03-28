class FernandoAutoRespondJob < ApplicationJob
  queue_as :default

  def perform(promise_id)
    promise = Promise.find_by(id: promise_id)
    return unless promise

    FernandoAutoResponder.handle(promise)
  end
end
