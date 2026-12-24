class PagesController < ApplicationController
  def home
    @restaurants = Restaurant.with_attached_photo.order(:name)
  end
end
