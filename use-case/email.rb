# encoding: utf-8
# importar el diccionario de status e interfaces
require 'domain/dictionaries'
require 'interface/email'

class Email
  include EmailUseCase
  
  def initialize(emailGateway:, notificationRepository: nil, templateRepository: nil)
    # Verificar que el gateway implementa la interfaz EmailGateway
    required_methods = [:send_email, :call, :send_bulk_email, :valid_email?]
    
    unless required_methods.all? { |method| emailGateway.respond_to?(method) }
      raise ArgumentError, "El gateway de email no implementa la interfaz EmailGateway"
    end
    
    @gateway = emailGateway
    @repository = notificationRepository
    @template_repository = templateRepository
  end
  
  # Envía un correo electrónico simple
  def send_simple_email(notification:)
    unless @gateway.valid_email?(notification[:to])
      return { status: 'error', message: 'Email address invalid' }
    end

    response = @gateway.send_email(
      to: notification[:to],
      subject: notification[:subject],
      body: notification[:body]
    )
    # actualiza en bdd el estado de la notificacion
    if response.status_code == 202 || response.status_code == 200
      @repository.update_status(notification[:id], Status.enviado)
    elsif response.status_code == 400
      @repository.update_status(notification[:id], Status.error)
    elsif response.status_code == 429
      @repository.update_status(notification[:id], Status.pending)
    else
      @repository.update_status(notification[:id], Status.pending)
    end
  end
  
  # Envía un correo usando una plantilla
  def send_templated_email(to:, template_name:, template_data:)
    unless @gateway.valid_email?(to)
      return { status: 'error', message: 'Email address invalid' }
    end
    
    # Verificar si tenemos un repositorio de plantillas
    if @template_repository.nil?
      return { status: 'error', message: 'Repositorio de plantillas no configurado' }
    end
    
    # Obtener la plantilla
    template = @template_repository.find_by_name(template_name)
    
    if template.nil?
      return { status: 'error', message: "Plantilla '#{template_name}' no encontrada" }
    end
    
    # Interpolar los datos en la plantilla
    subject = template.subject % template_data
    body = template.body % template_data
    
    # Enviar el correo
    @gateway.send_email(to: to, subject: subject, body: body, metadata: { html: template.html })
  end
  
  # Envía un correo a todos los miembros de un grupo
  def send_group_email(group_name:, subject:, body:)
    # Este método asume que existe un repositorio de grupos en la aplicación
    
    # Obtener el grupo
    group = Group.find_by(name: group_name)
    
    if group.nil?
      return { status: 'error', message: "Grupo '#{group_name}' no encontrado" }
    end
    
    # Obtener todos los usuarios del grupo
    users = GroupUser.where(group_id: group.id).includes(:user).map(&:user)
    
    if users.empty?
      return { status: 'error', message: "El grupo '#{group_name}' no tiene usuarios" }
    end
    
    # Extraer los emails
    emails = users.map(&:email)
    
    # Enviar el correo a todos los destinatarios
    @gateway.send_bulk_email(to_list: emails, subject: subject, body: body)
  end
  
  # Programar el envío de un correo para una fecha futura
  def schedule_email(to:, subject:, body:, send_at:)
    unless @gateway.valid_email?(to)
      return { status: 'error', message: 'Email address invalid' }
    end
    
    send_time = send_at.is_a?(String) ? DateTime.parse(send_at) : send_at
    
    if send_time < DateTime.now
      return { status: 'error', message: 'Send date cannot be in the past' }
    end
    
    # En un caso real, aquí se guardaría el correo en una cola o base de datos
    # y un trabajo programado lo enviaría en el momento indicado
    
    { status: 'scheduled', to: to, subject: subject, send_at: send_time }
  end
  
  # Método de compatibilidad con la implementación anterior
  def call(notifications)
    results = []
    
    # Preparar las notificaciones para enviar
    notifications.each do |notification|
      notification[:to] ||= 'destinatario@example.com'
      
      # Si tenemos repositorio de notificaciones, intentamos enviar y actualizar el estado
      if @repository
        begin
          result = @gateway.send_email(
            to: notification[:to],
            subject: notification[:subject],
            body: notification[:body]
          )
          
          # Actualiza el estado según el resultado
          if result[:status] == 'sent'
            @repository.update_status(notification[:id], Status.enviado)
          else
            @repository.update_status(notification[:id], Status.error)
          end
          
          results << result
        rescue StandardError => e
          @repository.update_status(notification[:id], Status.error)
          results << { status: 'error', error: e.message, to: notification[:to] }
        end
      else
        # Sin repositorio, solo enviamos
        results << @gateway.send_email(
          to: notification[:to],
          subject: notification[:subject],
          body: notification[:body]
        )
      end
    end
    
    results
  rescue => e
    { success: false, error: e.message }
  end
end