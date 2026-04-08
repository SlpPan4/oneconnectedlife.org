# A shared OCL primitive: a 6-value ordered scale for rating importance,
# enthusiasm, or commitment. Used by any module that needs to ask
# "how strong a yes is this?"
#
# Ordered highest → lowest:
#   Hell Yes → Excited Yes → Clear Yes → Sure → Maybe → No
#
# Usage in an ActiveRecord model:
#
#   class MissingManualEntry < ApplicationRecord
#     enum importance: HellYesScale.enum_mapping
#   end
#
# Integer values are assigned low → high (no = 0, hell_yes = 5) so that
# `order(importance: :desc)` puts the strongest yeses first.
module HellYesScale
  VALUES = %i[hell_yes excited_yes clear_yes sure maybe no].freeze

  LABELS = {
    hell_yes:    "Hell Yes",
    excited_yes: "Excited Yes",
    clear_yes:   "Clear Yes",
    sure:        "Sure",
    maybe:       "Maybe",
    no:          "No"
  }.freeze

  DESCRIPTIONS = {
    hell_yes:    "Whole-body yes. Cancel things to make room for it.",
    excited_yes: "Lit up. Looking forward to it.",
    clear_yes:   "A grounded yes. No drama, no doubt.",
    sure:        "Willing. Not particularly moved either way.",
    maybe:       "Honest uncertainty. Not yet a yes.",
    no:          "A clean no. Not now, possibly not ever."
  }.freeze

  # Integer mapping suitable for `enum importance: HellYesScale.enum_mapping`.
  # Low → high so DB sort by DESC returns most-important first.
  ENUM_MAPPING = {
    "no"          => 0,
    "maybe"       => 1,
    "sure"        => 2,
    "clear_yes"   => 3,
    "excited_yes" => 4,
    "hell_yes"    => 5
  }.freeze

  module_function

  def enum_mapping
    ENUM_MAPPING
  end

  def label_for(value)
    LABELS[value.to_sym]
  end

  def description_for(value)
    DESCRIPTIONS[value.to_sym]
  end

  # Highest → lowest, suitable for `f.select :importance, HellYesScale.options_for_select`
  def options_for_select
    VALUES.map { |v| [LABELS[v], v.to_s] }
  end
end
