class PagesController < ApplicationController
  def home
    @restaurants = Restaurant.with_attached_photo.order(:name)
    @top_rankings = Restaurant.by_visits.with_attached_photo.limit(3)
  end
end
