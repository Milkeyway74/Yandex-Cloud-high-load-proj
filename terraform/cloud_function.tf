resource "yandex_function" "image_processor" {
  name      = "image-processor"
  runtime   = "python311"
  entrypoint = "index.handler"
  memory    = 128
  user_hash = "v1"

  content {
    zip_filename = "${path.module}/functions/function.zip"
  }
}
