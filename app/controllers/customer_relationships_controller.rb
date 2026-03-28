class CustomerRelationshipsController < ApplicationController
  include RequireModule
  requires_module :promise_tracker
  def index
    @as_customer = Current.user.customer_relationships_as_customer.includes(:performer).where.not(performer: { bot: true })
    @as_performer = Current.user.customer_relationships_as_performer.includes(:customer)
  end

  def new
  end

  def create
    if params[:email_address].present?
      invite_by_email
    else
      redirect_to customer_relationships_path, alert: "Please provide an email address."
    end
  end

  def update
    relationship = find_pending_relationship
    return redirect_to customer_relationships_path, alert: "Relationship not found." unless relationship

    relationship.accept!
    redirect_to customer_relationships_path, notice: "Relationship accepted."
  end

  def destroy
    relationship = Current.user.customer_relationships_as_customer.find_by(id: params[:id]) ||
                   Current.user.customer_relationships_as_performer.find_by(id: params[:id])

    if relationship&.customer&.bot?
      redirect_to customer_relationships_path, alert: "Cannot remove Fernando Flores."
      return
    end

    if relationship
      relationship.destroy
      redirect_to customer_relationships_path, notice: "Relationship ended.", status: :see_other
    else
      redirect_to customer_relationships_path, alert: "Relationship not found."
    end
  end

  private

  def invite_by_email
    other_user = User.find_by(email_address: params[:email_address]&.strip&.downcase)
    unless other_user
      redirect_to new_customer_relationship_path, alert: "No user found with that email."
      return
    end

    if other_user == Current.user
      redirect_to new_customer_relationship_path, alert: "You can't create a relationship with yourself."
      return
    end

    role = params[:role] # "customer" or "performer"

    relationship = if role == "customer"
      # I want this person to be my customer (accept my promises)
      CustomerRelationship.new(
        customer: other_user,
        performer: Current.user,
        status: "pending",
        initiated_by: "performer"
      )
    else
      # I want to be this person's customer (accept their promises)
      CustomerRelationship.new(
        customer: Current.user,
        performer: other_user,
        status: "pending",
        initiated_by: "customer"
      )
    end

    if relationship.save
      redirect_to customer_relationships_path, notice: "Invitation sent to #{other_user.display_name}."
    else
      redirect_to new_customer_relationship_path, alert: relationship.errors.full_messages.first
    end
  end

  def find_pending_relationship
    Current.user.customer_relationships_as_customer.pending.find_by(id: params[:id]) ||
      Current.user.customer_relationships_as_performer.pending.find_by(id: params[:id])
  end
end
