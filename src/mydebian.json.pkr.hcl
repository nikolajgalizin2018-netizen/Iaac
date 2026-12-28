packer {
  required_version = ">= 1.9.0"
  required_plugins {
    yandex = {
      source  = "github.com/hashicorp/yandex"
      version = ">= 1.0.0"
    }
  }
}

source "yandex" "debian" {
  service_account_key_file = "xxxxx"
  folder_id = "b1gibihuk405q7d14k3e"

  zone                = "ru-central1-a"
  source_image_family = "debian-12"
  image_name          = "mydebian-docker-{{timestamp}}"
  image_family        = "mydebian-docker"
  image_description   = "Debian 12 + docker + docker compose + htop + tmux"

  ssh_username = "debian"
  platform_id  = "standard-v3"
  disk_size_gb = 20
  disk_type    = "network-hdd"
  use_ipv4_nat = true
  metadata = {
    user-data = "#cloud-config\nwrite_files:\n  - path: /etc/ssh/sshd_config.d/99-ssh-port.conf\n    content: |\n      Port 2222\nruncmd:\n  - systemctl restart ssh\n"
  }
  ssh_port = 2222
  subnet_id          = "e9bkd10mni9h6sp4grph"
  security_group_ids = ["enp3d9oc5nrjsbuqs09l"]
}

build {
  name    = "mydebian-docker"
  sources = ["source.yandex.debian"]

  provisioner "shell" {
    script           = "scripts/install-docker.sh"
    environment_vars = ["DEBIAN_FRONTEND=noninteractive"]
  }
}
