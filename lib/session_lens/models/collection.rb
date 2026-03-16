# frozen_string_literal: true

class Collection < Array
  module GroupingMethods
    def count
      transform_values(&:count)
    end
  end

  def group(attr)
    h = group_by { |i| i.send(attr) }
    h.extend(GroupingMethods)
    h
  end

  def where(filters = {})
    Collection.new(select { |i| filters.all? { |k, v| i.send(k) == v } })
  end

  def sum(&block)
    map(&block).inject(0, :+)
  end
end
