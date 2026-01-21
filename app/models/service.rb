
class Service < ApplicationRecord
  include Comparable
  
  NAME_REGEX = /\A[А-ЯЁA-Za-zа-яё][А-ЯЁA-Za-zа-яё\-\s\t\n0-9()%*,.]{3,250}\z/
  DUE_DATE_REGEX = /^([0-9]{1,2}([,.][0,5])?\s*(h|H|ч|Ч)|[0-9]{1,6}\s*(m|M|м|М)|[0-9]{1,2}\s*(D|d|д|Д))$/i
  PRICE_REGEX = /\A[0-9]{2,4}([,.][0-9]{1,2})?\z/
    
  attr_accessor :due_date_input

  validates :name, presence: true, format: { with: NAME_REGEX }
  validates :price, presence: true, numericality: { 
    greater_than_or_equal_to: 10, 
    less_than: 10000 
  }
  validates :due_date_minutes, presence: true, numericality: { greater_than: 0 }
  validates :name, uniqueness: { scope: :price }

  before_validation :parse_due_date, if: -> { due_date_input.present? }
  
  class << self
    def get_entity_attributes
      "name, due_date, price"
    end
    
    def unique_requirements
      "the combination of name and price is required to be unique"
    end
    
    def valid_name?(value)
      value.present? && value.match?(NAME_REGEX)
    end
    
    def valid_due_date?(value)
      value.present? && value.to_s.match?(DUE_DATE_REGEX)
    end
    
    def valid_price?(value)
      value.present? && value.to_s.match?(PRICE_REGEX) && 
      value.to_f >= 10 && value.to_f < 10000
    end
  end
  

  def due_date
    return nil unless due_date_minutes
    
    if due_date_minutes >= 1440
      days = due_date_minutes / 1440
      "#{days}D"
    elsif due_date_minutes >= 60
      hours = due_date_minutes / 60
      "#{hours}H"
    else
      "#{due_date_minutes}M"
    end
  end
  

  def due_date=(value)
    self.due_date_input = value
  end
  

  def <=>(other)
    return nil unless other.is_a?(Service)
    due_date_minutes <=> other.due_date_minutes
  end
  
  def ==(other)
    return false unless other.is_a?(Service)
    name == other.name && price == other.price
  end
  
  def current_execution_date(date_of_application = Time.now)
    raise ArgumentError, "no due_date specified" unless due_date_minutes
    
    execution_date = date_of_application + due_date_minutes * 60
    
    
    unless (9..18).cover?(execution_date.hour)
      execution_date = execution_date.change(hour: 9) + 1.day
    end
    
    "#{execution_date.strftime("%d.%m.%Y")} после #{execution_date.hour}:00"
  end
  
  def to_s
    result = "id: #{id || 'new'}"
    result += "\nname: #{name}"
    result += "\ndue_date: #{due_date}" if due_date
    result += "\nprice: #{price}" if price
    result
  end
  
  def short_info
    "id: #{id || 'new'}, name: #{name}, price: #{price}, execution: #{current_execution_date}"
  end
  
  def to_h
    {
      id: id,
      name: name,
      price: price,
      due_date: due_date
    }
  end
  
  private
  
  def parse_due_date
    return unless due_date_input && self.class.valid_due_date?(due_date_input)
    
    value = due_date_input.gsub(/\s+/, '').sub(',', '.')
    value = value.sub("М", "M").sub("м", "M").sub("m", "M")
    value = value.sub("Ч", "H").sub("ч", "H").sub("h", "H")
    value = value.sub("Д", "D").sub("д", "D").sub("d", "D")
    
    numeric_part = value[/\d+([,.]\d+)?/].to_f
    
    case value[/[A-Z]/]
    when 'M'
      self.due_date_minutes = numeric_part.to_i
    when 'H'
      self.due_date_minutes = (numeric_part * 60).to_i
    when 'D'
      self.due_date_minutes = (numeric_part * 24 * 60).to_i
    end
    
    if due_date_minutes <= 0
      errors.add(:due_date_input, "must be positive")
    end
  end
end