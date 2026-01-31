resource "yandex_storage_bucket_grant" "public_read" {
  bucket = yandex_storage_bucket.images.bucket

  grant {
    type       = "Group"
    permissions = ["READ"]
    uri        = "http://acs.amazonaws.com/groups/global/AllUsers"
  }
}
