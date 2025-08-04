# Controlador para gestionar notificaciones
require 'interface/notification'  # Importa las interfaces
require 'use-case/notification'   # Importa el caso de uso
require 'adapters/notification'   # Importa el adaptador de repositorio
require 'adapters/email'          # Importa el adaptador de email
require 'domain/dictionaries'     # Importa los diccionarios del dominio
require 'use-case/central'       # Importa el caso de uso central

class NotificationController < ApplicationController
  # Inicializa las dependencias para el caso de uso
  def initialize
    # Crear instancia del adaptador de repositorio
    repository = ActiveRecordNotificationRepository.new
    
    # Crear instancia del adaptador de email
    email_gateway = SendgridEmailGateway.new
    
    # Inyectar dependencias al caso de uso
    @notification_service = Notification.new(
      notificationRepository: repository,
      emailGateway: email_gateway
    )

    @BirthNotification = BirthNotification.new(
      notification_use_case: @notification_service
    )
  end

  def send_simple_email
    begin
      # Llamar al método del caso de uso
      result = @notification_service.send_simple_email('franciscoolivaresrivera@gmail.com')
      render json: { success: true, message: "Email sent successfully", result: result }
    rescue StandardError => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end

  # Enviar una notificación a un grupo usando una plantilla
  def send_notification
    template_name = params[:template_name]
    group_name = params[:group_name]
    channel_name = params[:channel_name] || 'email'
    email = params[:email]
    
    begin
      # Llamar al método del caso de uso
      @notification_service.send_notification(
        template_name, 
        group_name, 
        channel_name, 
        email
      )
      
      render json: { success: true, message: "Notification sent successfully" }
    rescue StandardError => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end
  
  # Obtener todas las notificaciones pendientes
  def pending_notifications
    begin
      notifications = @notification_service.pending_notifications
      render json: { success: true, notifications: notifications }
    rescue StandardError => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end
  
  # Obtener notificaciones por canal
  def notifications_by_channel
    begin
      channel_id = params[:channel_id]
      notifications = @notification_service.notifications_by_channel(channel_id)
      render json: { success: true, notifications: notifications }
    rescue StandardError => e
      render json: { success: false, error: e.message }, status: :unprocessable_entity
    end
  end

end