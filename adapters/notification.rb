# importar el dominio de status
require 'domain/dictionaries'
require 'interface/notification'
require 'infrastructure/models' # Asumimos que aquí está definido el modelo Notification

# Para evitar conflictos con la clase Notification del caso de uso,
# podemos usar una referencia explícita o un alias
class ActiveRecordNotificationRepository
  include NotificationRepository
  
  # Alias para el modelo de notificación en la base de datos
  NotificationModel = ::Notification
  
  def create(attrs)
    # Si es un array, usamos insert_all para crear múltiples registros eficientemente
    if attrs.is_a?(Array)
      NotificationModel.insert_all(attrs)
    else
      NotificationModel.create!(attrs)
    end
  end

  def find(id)
    NotificationModel.find_by(id: id)
  end

  def update_status(id, status_id)
    notif = NotificationModel.find_by(id: id)
    return nil unless notif

    notif.update!(status_id: status_id)
    notif
  end

  def delete(id)
    NotificationModel.find_by(id: id)&.destroy
  end

  def find_by_channel(channel_id)
    NotificationModel.where(channel_id: channel_id)
  end

  def find_by_type_and_date(notification_type_id, date)
    NotificationModel.where(notification_type_id: notification_type_id, date: date)
  end

  def find_by_status_and_date_range(status_id, from_date, to_date)
    NotificationModel.where(status_id: status_id, date: from_date..to_date)
  end

  def pending_notifications
    NotificationModel.where(status_id: Status.pendiente)
  end

  def find_by_hash(hash_value)
    NotificationModel.where(hash: hash_value)
  end
end