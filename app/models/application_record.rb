require "uuid7"
class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class

  self.implicit_order_column = "created_at"
  before_create :generate_uuid_v7_id

  private

  def generate_uuid_v7_id
    return if id.present?
    self.id = UUID7.generate
  end
end
