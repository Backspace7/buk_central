require 'sendgrid-ruby'
require 'interface/email'

class SendgridEmailGateway
  include EmailGateway
  include SendGrid
  
  def initialize(api_key: ENV['SENDGRID_API_KEY'], from_email: ENV['FROM_EMAIL'] || 'notificaciones@buk.cl')
    @api_key = api_key
    @from_email = from_email
    @sg = SendGrid::API.new(api_key: @api_key)
  end

  # Implementación del método send_email según la interfaz EmailGateway
  def send_email(to:, subject:, body:)
    from = Email.new(email: metadata[:from] || @from_email)
    to_email = Email.new(email: to)
    
    # Determinar si el cuerpo es HTML o texto plano
    content_type = metadata[:html] ? 'text/html' : 'text/plain'
    content = Content.new(type: content_type, value: body)

    # Crear el objeto mail
    mail = Mail.new(from, subject, to_email, content)
    
    # Enviar el correo
    response = @sg.client.mail._('send').post(request_body: mail.to_json)

    # Retornar status code del response
    response.status_code
  end
  
  # Implementación de call para mantener compatibilidad con el uso existente
  def call(email:, subject:, message:)
    send_email(to: email, subject: subject, body: message)
  end
  
  # Envío de correo a múltiples destinatarios
  def send_bulk_email(to_list:, subject:, body:)
    results = []
    
    # Podríamos usar SendGrid Personalization para enviar en un solo API call,
    # pero aquí lo hacemos uno por uno para manejar errores individuales
    to_list.each do |to|
      results << send_email(to: to, subject: subject, body: body)
    end
    
    results
  end
  
  # Validación simple de email
  def valid_email?(email)
    # Expresión regular simple para validar emails
    email =~ /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i
  end
end