resource "yandex_storage_bucket" "images" {
  bucket = var.bucket_name

  anonymous_access_flags {
    read = true
  }
}
