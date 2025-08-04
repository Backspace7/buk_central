# importar dominio de status y las interfaces
require 'domain/dictionaries'
require 'interface/notification'  # Este archivo ahora contiene todas las interfaces: NotificationRepository, NotificationUseCase y EmailGateway

class Notification
  include NotificationUseCase
  def initialize(notificationRepository:, emailGateway:)
    # Verificar que el repositorio implementa la interfaz NotificationRepository
    required_methods = [:create, :find, :update_status, :delete, 
                        :find_by_channel, :find_by_type_and_date, 
                        :find_by_status_and_date_range, :pending]
    
    unless required_methods.all? { |method| notificationRepository.respond_to?(method) }
      raise ArgumentError, "El repositorio de notificaciones no implementa la interfaz NotificationRepository"
    end
    
    @repository = notificationRepository
    @mailer = emailGateway
    # @sms = smsGateway
    # @slack = slackGateway
    # @push = pushGateway
  end

  # Crear una nueva notificación
  def create_notification(attrs)
    @repository.create(attrs)
  end

  # Buscar una notificación por ID
  def get_notification(id)
    @repository.find(id)
  end

  # Actualizar el estado de una notificación
  def update_status(id, new_status_id)
    @repository.update_status(id, new_status_id)
  end

  # Eliminar una notificación
  def delete_notification(id)
    @repository.delete(id)
  end

  # Obtener todas las notificaciones para un canal específico
  def notifications_by_channel(channel_id)
    @repository.find_by_channel(channel_id)
  end

  # Obtener notificaciones por tipo y fecha exacta
  def notifications_by_type_and_date(notification_type_id, date)
    @repository.find_by_type_and_date(notification_type_id, date)
  end

  # Obtener notificaciones pendientes (status_id = pendiente)
  def pending_notifications
    @repository.pending()
  end

  # Obtener notificaciones por estado en un rango de fechas
  def notifications_by_status_and_date_range(status_id, from_date, to_date)
    @repository.find_by_status_and_date_range(status_id, from_date, to_date)
  end

  # metodo para envio masivo de notificaciones para todos los usuarios o uno en particular
  def send_notification(templateName, groupName, channelName, email)
    # obtener el group por groupName
    group = Group.find_by(name: groupName)

    # traer los usuario asociados al grupo en la tabla groupUsers
    users = GroupUser.where(group_id: group.id).includes(:user).map(&:user)

    # obtener la plantilla de notificación por templateId
    template = NotificationTemplate.find_by(name: templateName)

    # Obtener los canales a usar desde la plantilla o el parámetro
    channels = template.channels || []
    
    # Si no hay canales definidos en la plantilla, usar el canal especificado en channelName
    if channels.empty? && !channelName.nil? && !channelName.empty?
      channel_symbol = channelName.downcase.to_sym
      if Channels.key?(channel_symbol)
        channels = [Channels[channel_symbol]]
      end
    end
    
    # Si aún no hay canales definidos, usar email como canal predeterminado
    channels = [Channels[:email]] if channels.empty?
    
    # Crear notificaciones para cada usuario
    user_notifications = []
    
    users.each do |user|
      subject = template.subject % { first_name: user.first_name, last_name: user.last_name }
      body = template.body % { first_name: user.first_name, last_name: user.last_name }
      # generar hash con email, fecha, titulo plantilla y body plantilla interpolados
      hash = Digest::SHA256.hexdigest("#{user.email}-#{Date.today}-#{subject}-#{body}")
      # Datos base de la notificación para este usuario
      notification_data = {
        notification_type_id: template.notification_type_id,
        template_id: template.id,
        status_id: Status[:pending],
        date: Date.today,
        to: user.email,
        hash: hash,
        subject: subject,
        body: body
      }
      
      # Para cada canal, crear una notificación específica
      channels.each do |channel|
        # Clonar los datos base y añadir el canal específico
        channel_notification = notification_data.dup
        channel_notification[:channel_id] = channel
        
        # Guardar la notificación en la base de datos
        saved_notification = @repository.create(channel_notification)
        
        # Añadir a la lista de notificaciones a procesar
        user_notifications << saved_notification if saved_notification
      end
    end
    
    # Procesar cada notificación según su canal
    user_notifications.each do |notification|
      begin
        case notification[:channel_id]
        when Channels[:email]
          # verificar en base de datos la existencia del hash
          existing_notification = @repository.find_by_hash(notification[:hash])
          # Si ya existe una notificación con el mismo hash, no enviar de nuevo
          # Si no existe, enviar el email
          if existing_notification.nil?
            # Enviar por email
            @repository.update_status(notification[:id], Status[:sent])
            @mailer.send_email(
              to: notification[:to],
              subject: notification[:subject],
              body: notification[:body],
            )
            # Actualizar estado a enviado
          end
          
        when Channels[:sms]
          # Enviar por SMS si el gateway está disponible
          if defined?(@sms) && @sms
            @sms.call(
              to: notification[:to],
              message: notification[:body].to_s.truncate(160), # Limitar a 160 caracteres para SMS
              metadata: { notification_id: notification[:id] }
            )
            # Actualizar estado a enviado
            @repository.update_status(notification[:id], Status[:sent])
          end
          
        when Channels[:slack]
          # Enviar por Slack si el gateway está disponible
          if defined?(@slack) && @slack
            @slack.call(
              channel: notification[:to], # Asumiendo que to puede ser un canal de Slack
              message: "#{notification[:subject]}\n\n#{notification[:body]}",
              metadata: { notification_id: notification[:id] }
            )
            # Actualizar estado a enviado
            @repository.update_status(notification[:id], Status[:sent])
          end
          
        when Channels[:push]
          # Enviar como notificación push si el gateway está disponible
          if defined?(@push) && @push
            @push.call(
              device_token: notification[:to], # Asumiendo que to puede ser un token de dispositivo
              title: notification[:subject],
              body: notification[:body],
              metadata: { notification_id: notification[:id] }
            )
            # Actualizar estado a enviado
            @repository.update_status(notification[:id], Status[:sent])
          end
        end
      rescue StandardError => e
        # En caso de error, actualizar el estado de la notificación y registrar el error
        @repository.update_status(notification[:id], Status[:error])
        # Aquí podrías añadir logging del error
        puts "Error sending notification #{notification[:id]}: #{e.message}"
      end
    end
  end

  def send(email:)
    to = email
    subject = self.title || 'No title provided'
    body = self.body || 'No content provided'

    unless @mailer.valid_email?(to)
      return { status: 'error', message: 'Email address invalid' }
    end

    # crear notificación en el repositorio
    notification = {
      notification_type_id: NotificationType[:email],
      template_id: nil,  # No se usa plantilla para este envío simple
      status_id: Status[:pending],
      date: Date.today,
      to: to,
      subject: subject,
      body: body,
      channel_id: Channels.email
    }
    notification = @repository.create(notification_attrs)


    # Enviar el correo
    @mailer.send_simple_email(notification)
  end
end