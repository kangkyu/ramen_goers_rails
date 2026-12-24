class RestaurantsController < ApplicationController
  before_action :require_login, except: :show
  before_action :set_restaurant, only: [:show, :edit, :update]

  def show
  end

  def new
    @restaurant = Restaurant.new
  end

  def create
    @restaurant = Restaurant.new(restaurant_params)

    if @restaurant.save
      redirect_to @restaurant, notice: "Added #{@restaurant.name}"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @restaurant.update(restaurant_params)
      redirect_to @restaurant, notice: "Updated"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_restaurant
    @restaurant = Restaurant.find(params[:id])
  end

  def restaurant_params
    params.require(:restaurant).permit(
      :name, :address, :cuisine, :phone, :website, :image,
      :google_maps_url, :yelp_url, :price_level, :opening_hours_text,
      :photo_upload, :remove_photo
    )
  end
end
