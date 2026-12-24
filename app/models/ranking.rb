# A restaurant's place in the rankings
class Ranking
  attr_reader :rank, :restaurant

  delegate :total_visits, :unique_visitors, to: :restaurant

  def self.top(limit)
    Restaurant.by_visits.with_attached_photo.limit(limit).map.with_index(1) do |restaurant, rank|
      new(rank, restaurant)
    end
  end

  def initialize(rank, restaurant)
    @rank = rank
    @restaurant = restaurant
  end
end
