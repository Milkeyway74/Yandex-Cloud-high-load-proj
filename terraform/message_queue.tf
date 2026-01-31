resource "yandex_message_queue" "tasks" {
  name = "image-tasks"

  access_key = yandex_iam_service_account_static_access_key.mq.access_key
  secret_key = yandex_iam_service_account_static_access_key.mq.secret_key

  #depends_on = [
  #  yandex_resourcemanager_folder_iam_member.mq_admin
  #]
}
