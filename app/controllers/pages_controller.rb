class PagesController < ApplicationController
  def home
    @restaurants = Restaurant.order(:name)
    @top_rankings = Restaurant.by_visits.limit(3)
  end
end
