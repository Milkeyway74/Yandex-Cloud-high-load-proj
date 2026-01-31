resource "yandex_compute_instance" "mongodb" {
  name        = "mongodb-server"
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 20
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.main.id
    nat       = true
  }

  metadata = {
    ssh-keys  = "ubuntu:${var.ssh_public_key}"
    user-data = <<EOF
#cloud-config
packages:
  - docker.io

write_files:
  - path: /root/start-mongodb.sh
    content: |
      #!/bin/bash
      set -e
      
      # Создаём директорию для данных MongoDB
      mkdir -p /data/mongodb
      
      # Запускаем MongoDB в Docker
      docker run -d \
        --name mongodb \
        --restart unless-stopped \
        -p 27017:27017 \
        -v /data/mongodb:/data/db \
        mongo:7.0
    permissions: '0755'

runcmd:
  - systemctl start docker
  - systemctl enable docker
  - sleep 5
  - /root/start-mongodb.sh
EOF
  }
}

output "mongodb_internal_ip" {
  value = yandex_compute_instance.mongodb.network_interface[0].ip_address
}

output "mongodb_external_ip" {
  value = yandex_compute_instance.mongodb.network_interface[0].nat_ip_address
}
