# == Schema Information
#
# Table name: notifications
#
#  id                :integer          not null, primary key
#  body              :text             not null
#  notification_type :string           not null
#  read_at           :datetime
#  title             :string           not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  promise_id        :integer
#  user_id           :integer          not null
#
# Indexes
#
#  index_notifications_on_promise_id              (promise_id)
#  index_notifications_on_user_id                 (user_id)
#  index_notifications_on_user_id_and_created_at  (user_id,created_at)
#  index_notifications_on_user_id_and_read_at     (user_id,read_at)
#
# Foreign Keys
#
#  promise_id  (promise_id => promises.id)
#  user_id     (user_id => users.id)
#
require "rails_helper"

RSpec.describe Notification, type: :model do
  describe "validations" do
    it { is_expected.to validate_presence_of(:notification_type) }
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:body) }
  end

  describe "scopes" do
    let(:user) { create(:user) }
    let(:promise) { create(:promise, performer: user) }
    let!(:unread) { create(:notification, user: user, promise: promise) }
    let!(:read) { create(:notification, :read, user: user, promise: promise) }

    it ".unread returns only unread" do
      expect(Notification.unread).to contain_exactly(unread)
    end
  end

  describe "#mark_read!" do
    it "sets read_at" do
      notification = create(:notification)
      notification.mark_read!
      expect(notification.read_at).to be_present
    end

    it "does not update if already read" do
      notification = create(:notification, :read)
      original_read_at = notification.read_at
      notification.mark_read!
      expect(notification.read_at).to eq(original_read_at)
    end
  end
end
