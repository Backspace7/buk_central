# define el dominio de valores para el estado de las notificaciones
Status = {
  pending: 0,
  sent: 1,
  error: 2
}

Channels = {
  email: 0,
  sms: 1,
  push: 2,
  slack: 3
}

NotificationType = {
  urgent: 0,
  informational: 1,
  promotional: 2,
  alert: 3,
  birthday: 4,
  event: 5,
  reminder: 6,
  system: 7,
}