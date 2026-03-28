module PromisesHelper
  STATUS_STYLES = {
    "acceptance_pending" => "bg-blue-100 text-blue-700",
    "in_progress" => "bg-green-100 text-green-700",
    "fulfilled_pending" => "bg-yellow-100 text-yellow-700",
    "satisfied" => "bg-emerald-100 text-emerald-700",
    "declined" => "bg-gray-100 text-gray-500",
    "renegotiating" => "bg-purple-100 text-purple-700",
    "cancel_proposed" => "bg-orange-100 text-orange-700",
    "cancelled" => "bg-gray-100 text-gray-500",
    "lapsed" => "bg-red-100 text-red-700"
  }.freeze

  STATUS_LABELS = {
    "acceptance_pending" => "Acceptance Pending",
    "in_progress" => "In Progress",
    "fulfilled_pending" => "Awaiting Confirmation",
    "satisfied" => "Satisfied",
    "declined" => "Declined",
    "renegotiating" => "Renegotiating",
    "cancel_proposed" => "Cancellation Proposed",
    "cancelled" => "Cancelled",
    "lapsed" => "Lapsed"
  }.freeze

  def status_badge(promise)
    style = STATUS_STYLES[promise.status] || "bg-gray-100 text-gray-700"
    label = STATUS_LABELS[promise.status] || promise.status.humanize
    tag.span label, class: "text-xs font-medium px-2.5 py-0.5 rounded-full #{style}"
  end

  def time_remaining_text(promise)
    return "Overdue" if promise.overdue?

    remaining = promise.time_remaining
    return nil unless remaining

    time_str = if remaining > 1.day
      "#{(remaining / 1.day).floor}d"
    elsif remaining > 1.hour
      "#{(remaining / 1.hour).floor}h"
    else
      "#{(remaining / 1.minute).floor}m"
    end

    if promise.status == "fulfilled_pending"
      "Completed #{time_str} early"
    else
      "#{time_str} remaining"
    end
  end

  def promise_role(promise)
    if promise.performer_id == Current.user.id
      "performer"
    else
      "customer"
    end
  end
end
