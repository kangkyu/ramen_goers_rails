require "ostruct"

class RankingsController < ApplicationController
  def index
    @rankings = Restaurant.by_visits.limit(10).map.with_index do |restaurant, index|
      OpenStruct.new(
        rank: index + 1,
        restaurant: restaurant,
        total_visits: restaurant.total_visits,
        unique_visitors: restaurant.unique_visitors
      )
    end
  end
end
