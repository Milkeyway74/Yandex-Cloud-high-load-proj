resource "yandex_monitoring_dashboard" "main" {
  name        = "django-app-monitoring"
  description = "Мониторинг Django приложения"

  labels = {
    project = "pinterest"
  }

  parametrization {}
}

# Output с ссылкой на дашборд
output "monitoring_dashboard_url" {
  value = "https://console.cloud.yandex.ru/folders/${var.folder_id}/monitoring/dashboards/${yandex_monitoring_dashboard.main.id}"
}