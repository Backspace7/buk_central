# encoding: UTF-8
# Este archivo contiene todas las interfaces relacionadas con notificaciones
# Siguiendo el patrón de puertos y adaptadores (arquitectura hexagonal)
# Puerto de salida: Define cómo los casos de uso interactúan con el almacenamiento de notificaciones
module NotificationRepository
  # Crea una nueva notificación con los atributos dados
  def create(attrs)
    raise NotImplementedError
  end

  # Encuentra una notificación por ID
  def find(id)
    raise NotImplementedError
  end

  def find_by_hash(id)
    raise NotImplementedError
  end
  # Actualiza el estado (status_id) de una notificación
  def update_status(id, status_id)
    raise NotImplementedError
  end

  # Elimina una notificación por ID
  def delete(id)
    raise NotImplementedError
  end

  # Busca todas las notificaciones por canal
  def find_by_channel(channel_id)
    raise NotImplementedError
  end

  # Busca notificaciones por tipo y fecha exacta
  def find_by_type_and_date(notification_type_id, date)
    raise NotImplementedError
  end

  # Busca notificaciones en un rango de fechas, filtradas por estado
  def find_by_status_and_date_range(status_id, from_date, to_date)
    raise NotImplementedError
  end

  # Devuelve todas las notificaciones pendientes (status_id = pendiente)
  def pending_notifications
    raise NotImplementedError
  end
end

# Puerto de entrada: Define cómo los controladores u otros agentes externos interactúan con el caso de uso
module NotificationUseCase
  # Crea una nueva notificación con atributos dados
  def self.title
    'Título de la notificación'
  end
  def self.body
    'Este es el contenido de la notificación'
  end

  # Crear una nueva notificación
  def create_notification(attrs)
    raise NotImplementedError
  end

  # Buscar una notificación por ID
  def get_notification(id)
    raise NotImplementedError
  end

  # Actualizar el estado de una notificación
  def update_status(id, new_status_id)
    raise NotImplementedError
  end

  # Eliminar una notificación
  def delete_notification(id)
    raise NotImplementedError
  end

  # Obtener todas las notificaciones para un canal específico
  def notifications_by_channel(channel_id)
    raise NotImplementedError
  end

  # Obtener notificaciones por tipo y fecha exacta
  def notifications_by_type_and_date(notification_type_id, date)
    raise NotImplementedError
  end

  # Obtener notificaciones pendientes
  def pending_notifications
    raise NotImplementedError
  end

  # Obtener notificaciones por estado en un rango de fechas
  def notifications_by_status_and_date_range(status_id, from_date, to_date)
    raise NotImplementedError
  end

  # Envío masivo de notificaciones
  def send_notification(templateName, groupName, channelName, email)
    raise NotImplementedError
  end
end

