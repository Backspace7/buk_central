# Este archivo define las interfaces relacionadas con el manejo de emails
# siguiendo el patrón de puertos y adaptadores (arquitectura hexagonal)
module EmailGateway
  # Envía un correo electrónico con los parámetros dados
  def send_email(to:, subject:, body:, metadata: {})
    raise NotImplementedError
  end
  
  # Versión alternativa que sigue la convención de call para servicios
  # Esta es la que se usa en el caso de uso de notificaciones
  def call(email:, subject:, message:, metadata: {})
    raise NotImplementedError
  end
  
  # Envía un correo a múltiples destinatarios
  def send_bulk_email(to_list:, subject:, body:, metadata: {})
    raise NotImplementedError
  end
  
  # Verifica si una dirección de email es válida
  def valid_email?(email)
    raise NotImplementedError
  end
end


module EmailUseCase
  # Envía un correo electrónico simple
  def send_simple_email(to:, subject:, body:)
    raise NotImplementedError
  end
  
  # Envía un correo usando una plantilla
  def send_templated_email(to:, template_name:, template_data:)
    raise NotImplementedError
  end
  
  # Envía un correo a todos los miembros de un grupo
  def send_group_email(group_name:, subject:, body:)
    raise NotImplementedError
  end
  
  # Programar el envío de un correo para una fecha futura
  def schedule_email(to:, subject:, body:, send_at:)
    raise NotImplementedError
  end
end