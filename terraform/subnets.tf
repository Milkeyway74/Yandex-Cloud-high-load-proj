resource "yandex_vpc_subnet" "main" {
  name           = "project-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}