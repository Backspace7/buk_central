module BirthNotification
  #include NotificationUseCase
  def initialize(notification_use_case:)
    # Verificar que el notification_use_case implementa la interfaz NotificationUseCase
    required_methods = [:send_email, :call, :send_bulk_email, :valid_email?]
    
    unless required_methods.all? { |method| notification_use_case.respond_to?(method) }
      raise ArgumentError, "El notification_use_case no implementa la interfaz NotificationUseCase"
    end
    
    @notification_use_case = notification_use_case
  end


  # Envía un correo electrónico de notificación de cumpleaños
  def send()
    # consultamos a la base de datos todos los usuarios con cumpleaños hoy
    users = @notification_use_case.notifications_by_type_and_date('birthday', Date.today)

    #usamos el title y body del caso de uso de notificaciones
    title = NotificationUseCase.title
    body = NotificationUseCase.body

    # creamos las notificaciones en la base de datos para todos lo usuarios
    users.each do |user|
      notification = {
        user_id: user.id,
        title: title,
        body: body,
        status_id: Status.pending, # Asumimos que el estado inicial es pendiente
        channel_id: Channel.email # Asumimos que el canal es email
      }
      @notification_use_case.create_notification(notification)
    end

    # Enviamos las notificaciones por email
    users.each do |user|
      notification = {
        to: user.email,
        subject: title,
        body: body,
      }
      response = @mailer.send_simple_email(notification)
      if response[:status] == 'error'
        # actualizamos el estado de la notificación a error en la base de datos
        @notification_use_case.update_status(user.id, Status.error)
      else
        # actualizamos el estado de la notificación a enviado en la base de datos
        @notification_use_case.update_status(user.id, Status.enviado)
      end
    end
  end


  def get_logs(date_range: nil, status: nil)
    # Aquí podríamos implementar la lógica para obtener los logs de las notificaciones enviadas
    # Por ejemplo, podríamos consultar un modelo de logs o una tabla específica en la base de datos
    # Asumimos que tenemos un método en el notification_use_case para obtener las notificaciones por rango de fechas
    if date_range
      @notification_use_case.notifications_by_status_and_date_range(Status.enviado, date_range[:from], date_range[:to])
    else
      @notification_use_case.pending_notifications
    end
  end

  def get_logs_by_group(group_name, date_range: nil)
    # Aquí podríamos implementar la lógica para obtener los logs de las notificaciones enviadas a un grupo específico
    # Asumimos que tenemos un método en el notification_use_case para obtener las notificaciones por grupo
    @notification_use_case.notifications_by_channel(date_range, group_name)
  end

  def get_logs_by_user(user_id, date_range: nil)
    # Aquí podríamos implementar la lógica para obtener los logs de las notificaciones enviadas a un usuario específico
    # Asumimos que tenemos un método en el notification_use_case para obtener las notificaciones por usuario
    @notification_use_case.get_notification(date_range, user_id)
  end

  def get_logs_by_group_and_user(group_name, user_id, date_range: nil)
    # Aquí podríamos implementar la lógica para obtener los logs de las notificaciones enviadas a un usuario específico en un grupo
    # Asumimos que tenemos un método en el notification_use_case para obtener las notificaciones por grupo y usuario
    @notification_use_case.notifications_by_channel(date_range, group_name).find { |notif| notif.user_id == user_id }
  end
end