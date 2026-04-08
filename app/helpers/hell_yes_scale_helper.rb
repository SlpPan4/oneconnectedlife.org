module HellYesScaleHelper
  def hell_yes_label(value)
    HellYesScale.label_for(value)
  end

  def hell_yes_description(value)
    HellYesScale.description_for(value)
  end

  def hell_yes_options
    HellYesScale.options_for_select
  end
end
