resource "yandex_compute_instance_group" "django" {
  name               = "django-group"
  service_account_id = yandex_iam_service_account.app.id

  depends_on = [
    yandex_resourcemanager_folder_iam_member.ig_editor
  ]

  instance_template {
    resources {
      cores  = 2
      memory = 4
    }

    boot_disk {
      initialize_params {
        image_id = data.yandex_compute_image.ubuntu.id
      }
    }

    network_interface {
      subnet_ids         = [yandex_vpc_subnet.main.id]
      nat                = true
      security_group_ids = [yandex_vpc_security_group.web.id]
    }

    metadata = {
      ssh-keys  = "ubuntu:${var.ssh_public_key}"
      user-data = <<EOF
#cloud-config
packages:
  - docker.io
  - curl

write_files:
  - path: /root/sa-key-base64.txt
    content: ${base64encode(file("${path.module}/terraform-sa-key.json"))}
    permissions: '0600'
  - path: /root/start-app.sh
    content: |
      #!/bin/bash
      set -e
      export HOME=/root
      
      # Создаём директории для данных
      mkdir -p /data/django/files
      chmod -R 777 /data/django
      
      # Декодируем ключ для Docker
      base64 -d /root/sa-key-base64.txt > /root/sa-key.json
      
      # Логин в Docker Registry
      cat /root/sa-key.json | docker login --username json_key --password-stdin cr.yandex
      
      # Устанавливаем yc CLI
      curl -sSL https://storage.yandexcloud.net/yandexcloud-yc/install.sh | bash
      export PATH=$PATH:/root/yandex-cloud/bin
      
      # Настраиваем yc CLI
      yc config set service-account-key /root/sa-key.json
      yc config set cloud-id b1guctohajkg4im9rc7g
      yc config set folder-id b1g9ucb2mh6hha6fpl1u
      
      # Получаем секреты из Lockbox
      export AWS_ACCESS_KEY_ID=$(yc lockbox payload get --id e6qd9j5n94lj9ao60vb7 --key AWS_ACCESS_KEY_ID)
      export AWS_SECRET_ACCESS_KEY=$(yc lockbox payload get --id e6qd9j5n94lj9ao60vb7 --key AWS_SECRET_ACCESS_KEY)
      export DJANGO_SECRET_KEY=$(yc lockbox payload get --id e6qd9j5n94lj9ao60vb7 --key DJANGO_SECRET_KEY)
      
      # Запускаем контейнер с volumes
      docker run -d -p 8000:8000 \
        -v /data/django:/app/data \
        -v /data/django/files:/app/files \
        -e ENVIRONMENT=production \
        -e MONGO_HOST=10.10.0.24 \
        -e MONGO_DB=django_db \
        -e AWS_ACCESS_KEY_ID="$AWS_ACCESS_KEY_ID" \
        -e AWS_SECRET_ACCESS_KEY="$AWS_SECRET_ACCESS_KEY" \
        -e DJANGO_SECRET_KEY="$DJANGO_SECRET_KEY" \
        cr.yandex/crp32ten7pckehvpt974/django-app:latest
      
      # Удаляем временные файлы
      rm -f /root/sa-key.json /root/sa-key-base64.txt
    permissions: '0755'

runcmd:
  - systemctl start docker
  - systemctl enable docker
  - sleep 5
  - /root/start-app.sh > /var/log/start-app.log 2>&1
EOF
    }
  }

  scale_policy {
    fixed_scale {
      size = 2
    }
  }

  allocation_policy {
    zones = [var.zone]
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 1
  }

  load_balancer {
    target_group_name = "django-tg"
  }

  timeouts {
    create = "45m"
    update = "30m"
    delete = "15m"
  }
}
