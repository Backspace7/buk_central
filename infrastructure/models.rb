# Este archivo define los modelos de base de datos utilizados por los adaptadores
# Aquí utilizamos ActiveRecord como ORM para interactuar con la base de datos

require 'active_record'

# Modelo para la tabla notifications
class Notification < ActiveRecord::Base
  # Definimos relaciones con otros modelos
  belongs_to :notification_type
  belongs_to :template
  belongs_to :status
  belongs_to :channel, optional: true

  # Validaciones
  validates :notification_type_id, presence: true
  validates :template_id, presence: true
  validates :status_id, presence: true
  validates :date, presence: true
  validates :to, presence: true
  validates :subject, presence: true
  validates :body, presence: true
  validates :hash, presence: true, uniqueness: true

  # Scopes para consultas comunes
  scope :pending, -> { where(status_id: Status.find_by(nombre: 'pendiente').id) }
  scope :hash, ->(hash_value) { where(hash: hash_value) }
  scope :by_channel, ->(channel_id) { where(channel_id: channel_id) }
  scope :by_type, ->(type_id) { where(notification_type_id: type_id) }
  scope :by_date_range, ->(from_date, to_date) { where(date: from_date..to_date) }
  
  # Método de clase para enviar notificaciones
  def self.send_notification(template_name, group_name, channel_name, email)
    # Este método normalmente llamaría al servicio de notificaciones
    # Pero aquí solo lo definimos para que exista el método referenciado en el adaptador
    # La implementación real estaría en el caso de uso
  end
end

# Modelo para la tabla templates
class NotificationTemplate < ActiveRecord::Base
  has_many :notifications
  
  validates :name, presence: true, uniqueness: true
  validates :subject, presence: true
  validates :body, presence: true
  validates :channels, presence: true
end

# Modelo para usuarios y grupos (asumiendo que existen estas tablas)
class User < ActiveRecord::Base
  has_many :group_users
  has_many :groups, through: :group_users
  
  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :last_name, presence: true
end

class Group < ActiveRecord::Base
  has_many :group_users
  has_many :users, through: :group_users
  
  validates :name, presence: true, uniqueness: true
end

class GroupUser < ActiveRecord::Base
  belongs_to :user
  belongs_to :group
end