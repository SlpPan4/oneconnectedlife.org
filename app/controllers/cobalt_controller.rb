class CobaltController < ApplicationController
  allow_unauthenticated_access only: :initiation

  def initiation
  end
end
