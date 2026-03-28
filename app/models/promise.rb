# == Schema Information
#
# Table name: promises
#
#  id                         :integer          not null, primary key
#  cancel_proposed_by         :integer
#  conditions_of_satisfaction :text             not null
#  confirmation_note          :text
#  deadline                   :datetime         not null
#  deadline_reminded_at       :datetime
#  decline_note               :text
#  fulfillment_note           :text
#  learning                   :text
#  promise_type               :string           default("self"), not null
#  reflection                 :text
#  renegotiation_proposed_by  :integer
#  so_that                    :text             not null
#  status                     :string           default("acceptance_pending"), not null
#  title                      :string           not null
#  version_number             :integer          default(1), not null
#  created_at                 :datetime         not null
#  updated_at                 :datetime         not null
#  customer_id                :integer          not null
#  performer_id               :integer          not null
#
# Indexes
#
#  index_promises_on_customer_id              (customer_id)
#  index_promises_on_customer_id_and_status   (customer_id,status)
#  index_promises_on_performer_id             (performer_id)
#  index_promises_on_performer_id_and_status  (performer_id,status)
#  index_promises_on_status_and_deadline      (status,deadline)
#
# Foreign Keys
#
#  customer_id   (customer_id => users.id)
#  performer_id  (performer_id => users.id)
#
class Promise < ApplicationRecord
  include PromiseStateMachine

  belongs_to :performer, class_name: "User"
  belongs_to :customer, class_name: "User"
  has_many :versions, class_name: "PromiseVersion", dependent: :destroy

  PROMISE_TYPES = %w[self other].freeze

  validates :title, presence: true
  validates :conditions_of_satisfaction, presence: true
  validates :so_that, presence: true
  validates :deadline, presence: true
  validates :promise_type, inclusion: { in: PROMISE_TYPES }
  validate :deadline_must_be_in_future, on: :create

  after_update_commit :broadcast_status_change, if: :saved_change_to_status?
  after_create_commit -> { Turbo::StreamsChannel.broadcast_action_to("admin_promises", action: "refresh") }
  after_update_commit -> { Turbo::StreamsChannel.broadcast_action_to("admin_promises", action: "refresh") }

  scope :active_promises, -> { where(status: "in_progress") }
  scope :awaiting_acceptance, -> { where(status: "acceptance_pending") }
  scope :awaiting_confirmation, -> { where(status: "fulfilled_pending") }
  scope :resolved, -> { where(status: %w[satisfied cancelled lapsed declined]) }
  scope :satisfied_outcomes, -> { where(status: %w[satisfied cancelled]) }
  scope :for_performer, ->(user) { where(performer: user) }
  scope :for_customer, ->(user) { where(customer: user) }

  def time_remaining
    return nil if terminal?
    return nil if deadline.past?

    deadline - Time.current
  end

  def overdue?
    !terminal? && deadline.past?
  end

  def satisfied_outcome?
    status.in?(%w[satisfied cancelled])
  end

  def renegotiated?
    versions.exists?(action: "renegotiation_confirmed")
  end

  private

  def broadcast_status_change
    Turbo::StreamsChannel.broadcast_action_to("promise_#{id}", action: "refresh")
    Turbo::StreamsChannel.broadcast_action_to("dashboard_user_#{performer_id}", action: "refresh")
    Turbo::StreamsChannel.broadcast_action_to("dashboard_user_#{customer_id}", action: "refresh")
  end

  def deadline_must_be_in_future
    if deadline.present? && deadline <= Time.current
      errors.add(:deadline, "must be in the future")
    end
  end
end
