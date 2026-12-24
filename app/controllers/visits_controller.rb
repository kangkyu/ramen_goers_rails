class VisitsController < ApplicationController
  before_action :require_login

  def index
    @visit_stats = current_user.visits.includes(restaurant: { photo_attachment: :blob }).group_by(&:restaurant).map do |restaurant, visits|
      {
        restaurant: restaurant,
        visit_count: visits.count,
        first_visit: visits.min_by(&:visit_date).visit_date,
        last_visit: visits.max_by(&:visit_date).visit_date
      }
    end.sort_by { |stat| -stat[:visit_count] }
  end

  def create
    restaurant = Restaurant.find(params[:restaurant_id])
    visit = current_user.visits.build(visit_params)
    visit.restaurant = restaurant
    visit.visit_date ||= Time.current

    if visit.save
      redirect_back_or_to restaurant, notice: "Successfully checked in to #{restaurant.name}!"
    else
      redirect_back_or_to restaurant, alert: "Failed to check in. Please try again."
    end
  end

  def destroy
    @visit = current_user.visits.find(params[:id])
    @visit.destroy
    redirect_to my_visits_path, notice: "Visit deleted"
  end

  private

  def visit_params
    params.require(:visit).permit(:visit_date, :notes)
  end
end
