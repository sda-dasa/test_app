
class Client < ApplicationRecord
  include Comparable
  
  NAME_REGEX = /\A[A-ZА-ЯЁ][a-zа-яё]{1,160}\z/
  PHONE_REGEX = /\A(\+7|8|7)?[\s\-\(\)\d]+\z/
  TELEGRAM_REGEX = /\A@[a-zA-Z0-9_]{3,32}\z/
  EMAIL_REGEX = /\A[\w+\-.\+]+@[a-z\d\-]+(\.[a-z]+)+\z/i


  validates :last_name, :first_name, presence: true, format: { with: NAME_REGEX }
  validates :patronymic, format: { with: NAME_REGEX }, allow_blank: true
  validates :phone, format: { with: PHONE_REGEX }, allow_blank: true, uniqueness: { allow_blank: true }
  validates :email, format: { with: EMAIL_REGEX }, allow_blank: true, uniqueness: { allow_blank: true }
  validates :telegram, format: { with: TELEGRAM_REGEX }, allow_blank: true, uniqueness: { allow_blank: true }
  

  before_validation :normalize_attributes
  

  class << self
    def get_entity_attributes
      "first_name, last_name, patronymic, phone, email, telegram"
    end
    
    def unique_requirements
      "phone, email, telegram are required to be unique"
    end
    
    def valid_name?(value)
      value.present? && value.match?(NAME_REGEX)
    end
    
    def valid_phone?(value)
      value.blank? || value.match?(PHONE_REGEX)
    end
    
    def valid_email?(value)
      value.blank? || value.match?(EMAIL_REGEX)
    end
    
    def valid_telegram?(value)
      value.blank? || value.match?(TELEGRAM_REGEX)
    end
  end
  
  def contact
    return "telegram - #{telegram}" if telegram.present?
    return "email - #{email}" if email.present?
    return "phone - #{phone}" if phone.present?
    nil
  end
    
  
  def last_name_initials
    if patronymic.blank?
      "#{last_name} #{first_name[0]}."
    else
      "#{last_name} #{first_name[0]}. #{patronymic[0]}."
    end
  end
  
  def <=>(other)
    return nil unless other.is_a?(Client)
    last_name_initials <=> other.last_name_initials
  end
  
  def ==(other)
    return false unless other.is_a?(Client)
    
    (phone.present? && phone == other.phone) ||
    (telegram.present? && telegram == other.telegram) ||
    (email.present? && email == other.email)
  end
  
  def to_s
    result = "id: #{id || 'new'}"
    result += "\nfio: #{last_name} #{first_name} #{patronymic || 'нет'}"
    result += "\nphone: #{phone}" if phone.present?
    result += "\ntelegram: #{telegram}" if telegram.present?
    result += "\nemail: #{email}" if email.present?
    result
  end
  
  def short_info
    "id: #{id || 'new'}, fio: #{last_name_initials}" + (contact ? ", contact: #{contact}" : "")
  end
  
  def to_h
    {
      id: id,
      first_name: first_name,
      last_name: last_name,
      patronymic: patronymic,
      phone: phone.presence,
      email: email.presence,
      telegram: telegram.presence
    }
  end
  
  def has_contact?
    phone.present? || email.present? || telegram.present?
  end
  
  private
  
  def normalize_attributes
    
    if phone.present?
      self.phone = phone.strip
      normalize_phone
    end
    
    
    self.email = email.strip.downcase if email.present?
    
    
    if telegram.present?
      self.telegram = telegram.strip.downcase
      self.telegram = "@#{telegram}" unless telegram.start_with?('@')
    end
  end
  
  def normalize_phone
    digits = phone.gsub(/[^\d+]/, '')
    
    if digits.start_with?('+7') && digits.length == 12
      format_phone(digits, '+7')
    elsif digits.start_with?('8') && digits.length == 11
      format_phone(digits[1..-1], '8')
    elsif digits.start_with?('7') && digits.length == 11
      format_phone(digits[1..-1], '+7')
    elsif digits.length == 10
      format_phone(digits, '8')
    else
      errors.add(:phone, "неверный формат телефона")
    end
  end
  
  def format_phone(digits, prefix)
    code = digits[0..2]
    part1 = digits[3..5]
    part2 = digits[6..7]
    part3 = digits[8..9]
    
    self.phone = "#{prefix} (#{code}) #{part1}-#{part2}-#{part3}"
  end
end