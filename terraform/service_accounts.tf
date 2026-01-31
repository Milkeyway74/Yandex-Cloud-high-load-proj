resource "yandex_iam_service_account" "app" {
  name = "terraform-sa"
}

resource "yandex_iam_service_account_static_access_key" "mq" {
  service_account_id = yandex_iam_service_account.app.id
}