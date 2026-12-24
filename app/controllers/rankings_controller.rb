class RankingsController < ApplicationController
  def index
    @rankings = Ranking.top(10)
  end
end
