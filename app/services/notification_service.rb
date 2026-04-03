class NotificationService
  class << self
    def promise_offered(promise)
      return if promise.customer.bot?

      create(
        user: promise.customer,
        promise: promise,
        type: "offer",
        title: "New promise from #{promise.performer.display_name}",
        body: promise.conditions_of_satisfaction
      )
    end

    def promise_accepted(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "accept",
        title: "#{promise.customer.display_name} accepted your promise",
        body: promise.conditions_of_satisfaction
      )
    end

    def promise_declined(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "decline",
        title: "#{promise.customer.display_name} declined your promise",
        body: [ promise.conditions_of_satisfaction, promise.decline_note ].compact.join(" - ")
      )
    end

    def fulfillment_reported(promise)
      return if promise.customer.bot?

      create(
        user: promise.customer,
        promise: promise,
        type: "fulfillment",
        title: "#{promise.performer.display_name} reports fulfillment",
        body: "#{promise.conditions_of_satisfaction} - please confirm satisfaction"
      )
    end

    def promise_satisfied(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "satisfied",
        title: "#{promise.customer.display_name} confirmed satisfied",
        body: promise.conditions_of_satisfaction
      )
    end

    def promise_not_satisfied(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "not_satisfied",
        title: "#{promise.customer.display_name} was not satisfied",
        body: [ promise.conditions_of_satisfaction, promise.confirmation_note ].compact.join(" - ")
      )
    end

    def renegotiation_proposed(promise, proposer)
      other = proposer.id == promise.performer_id ? promise.customer : promise.performer
      return if other.bot?

      create(
        user: other,
        promise: promise,
        type: "renegotiation",
        title: "#{proposer.display_name} proposed renegotiation",
        body: promise.conditions_of_satisfaction
      )
    end

    def renegotiation_confirmed(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "renegotiation_confirmed",
        title: "Renegotiation confirmed",
        body: "New terms: #{promise.conditions_of_satisfaction}"
      )
    end

    def cancellation_proposed(promise, proposer)
      other = proposer.id == promise.performer_id ? promise.customer : promise.performer
      return if other.bot?

      create(
        user: other,
        promise: promise,
        type: "cancellation",
        title: "#{proposer.display_name} proposed cancellation",
        body: promise.conditions_of_satisfaction
      )
    end

    def promise_cancelled(promise)
      [ promise.performer, promise.customer ].reject(&:bot?).each do |user|
        create(
          user: user,
          promise: promise,
          type: "cancelled",
          title: "Promise cancelled by mutual agreement",
          body: promise.conditions_of_satisfaction
        )
      end
    end

    def deadline_approaching(promise)
      create(
        user: promise.performer,
        promise: promise,
        type: "deadline_approaching",
        title: "Deadline approaching",
        body: "#{promise.conditions_of_satisfaction} - due #{promise.deadline.in_time_zone.strftime('%l:%M %p %Z')}"
      )
    end

    def promise_lapsed(promise)
      [ promise.performer, promise.customer ].reject(&:bot?).each do |user|
        create(
          user: user,
          promise: promise,
          type: "lapse",
          title: "Promise lapsed",
          body: promise.conditions_of_satisfaction
        )
      end
    end

    def confirmation_overdue(promise)
      return if promise.customer.bot?

      create(
        user: promise.customer,
        promise: promise,
        type: "confirmation_overdue",
        title: "Please confirm fulfillment",
        body: "#{promise.performer.display_name} reported completing: #{promise.conditions_of_satisfaction}"
      )
    end

    def customer_probation(relationship)
      [ relationship.customer, relationship.performer ].each do |user|
        create(
          user: user,
          type: "probation",
          title: "Customer on probation",
          body: "#{relationship.customer.display_name} has missed 2 fulfillment confirmations"
        )
      end
    end

    def customer_suspended(relationship)
      [ relationship.customer, relationship.performer ].each do |user|
        create(
          user: user,
          type: "suspension",
          title: "Customer role suspended",
          body: "#{relationship.customer.display_name}'s customer role has been suspended"
        )
      end
    end

    private

    def create(user:, type:, title:, body:, promise: nil)
      Notification.create!(
        user: user,
        promise: promise,
        notification_type: type,
        title: title,
        body: body
      )
    end
  end
end
