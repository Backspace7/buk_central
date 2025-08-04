module BirthNotification
  # Envía un correo electrónico de notificación de cumpleaños
  def send()
    raise NotImplementedError
  end

  def get_logs(date_range: nil, status: nil)
    raise NotImplementedError
  end
end