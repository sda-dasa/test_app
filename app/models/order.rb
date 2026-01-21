
class Order < ApplicationRecord
  include Comparable
  

  belongs_to :client
  belongs_to :service
  
  validates :client, :service, :application_date, presence: true
  validates :application_date, date: { before: Proc.new { Time.now } }
  validates :client_id, uniqueness: { 
    scope: [:service_id, :application_date],
    message: "уже есть заказ на эту услугу в эту дату" 
  }
  
  delegate :last_name_initials, to: :client, prefix: true
  delegate :name, to: :service, prefix: true
 
  class << self
    def get_entity_attributes
      "client_id, service_id, application_date"
    end
    
    def unique_requirements
      "the combination of client_id, service_id and application_date must be unique"
    end
  end
  
  
  def execution_date
    service&.current_execution_date(application_date) if application_date
  end
   
  
  def <=>(other)
    return nil unless other.is_a?(Order)
    application_date <=> other.application_date
  end
  
  def ==(other)
    return false unless other.is_a?(Order)
    client_id == other.client_id &&
      service_id == other.service_id &&
      application_date == other.application_date
  end
  
  def to_s
    result = "id: #{id || 'new'}"
    result += "\nclient: #{client_last_name_initials}"
    result += "\nservice: #{service_name}"
    result += "\napplication: #{application_date}"
    result += "\nexecution: #{execution_date}" if execution_date
    result
  end
  
  def short_info
    "id: #{id || 'new'}, client: #{client_last_name_initials}, service: #{service_name}, application: #{application_date.strftime('%d.%m.%Y %H:%M')}"
  end
  
  def to_h
    {
      id: id,
      client_id: client_id,
      service_id: service_id,
      application_date: application_date,
      client_last_name_initials: client_last_name_initials,
      service_name: service_name,
      execution_date: execution_date
    }
  end
  

  validate :check_application_date
  
  private
  
  def check_application_date
    if application_date.present? && application_date > Time.now
      errors.add(:application_date, "не может быть в будущем")
    end
  end
end