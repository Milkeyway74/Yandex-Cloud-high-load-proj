variable "cloud_id" {
    default = "b1gmnqfe93l1odtvhigh"
}
variable "folder_id" {
    default = "b1g9ucb2mh6hha6fpl1u"
}
variable "zone" {
  default = "ru-central1-a"
}

variable "ssh_public_key" {
  description = "SSH public key"
  default = ""
}

variable "django_image_id" {
  description = "Full path to Django Docker image"
  default = "cr.yandex/crp32ten7pckehvpt974/django-app:latest"
}

variable "mongodb_image_id" {
  description = "Image ID for DB VM"
  default = "crpuqkkpck1krdsgulpp"
}

variable "bucket_name" {
  default = "project-pinterest"
}

variable "token" {
  default = ""
}
