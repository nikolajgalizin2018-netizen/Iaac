# Домашнее задание: Vagrant + Packer + Yandex Cloud

**Выполнил: Галицин Николай**

## Задача 1. Установка сервисов на локальный Linux-компьютер (Ubuntu 26.04)

| Сервис | Версия |
|---|---|
| VirtualBox | 7.2.6 (`VBoxManage --version` → 7.2.6_Ubuntur172322) |
| Vagrant | 2.3.4 |
| Packer | 1.9.5 + плагин github.com/hashicorp/yandex v1.1.3 |
| Yandex Cloud CLI | 1.47.0 |

`yc init`: cloud `cloud-galitsin-kolyan`, каталог `default` (id `b1gibihuk405q7d14k3e`), зона по умолчанию `ru-central1-a`.

## Задача 2. VirtualBox + Vagrant

`src/Vagrantfile`: box `bento/ubuntu-24.04`, shell-провижининг ставит Docker Engine и compose-плагин.

| Проверка (внутри ВМ) | Результат |
|---|---|
| `docker version` | Docker Engine - Community 29.10.2 (Client и Server) |
| `docker compose version` | Docker Compose version v5.8.1 |

## Задача 3. Образ в Yandex Cloud через Packer

`src/mydebian.json.pkr.hcl` — builder `yandex`:

- `source_image_family = "debian-12"`
- `image_name = "mydebian-docker-{{timestamp}}"`, `image_family = "mydebian-docker"`
- provisioner `shell` → `src/scripts/install-docker.sh` (инструкция Docker для Debian + `htop`, `tmux`, `DEBIAN_FRONTEND=noninteractive`)

Результат сборки и проверки образа:

| Параметр | Значение |
|---|---|
| Образ | mydebian-docker-1798462540 |
| ID образа | fd827gpvs1vucui9tk74 |
| Family | mydebian-docker |
| `sudo docker version` (в ВМ из образа) | Docker Engine 29.10.2 |
| `docker compose version` | Docker Compose version v5.8.1 |
| `htop --version` | 3.2.2 |
| `tmux -V` | 3.3a |

Проверка образа: `yc compute image list --folder-id b1gibihuk405q7d14k3e`.
Из образа создана минимальная ВМ (2 vCPU, 2 GiB), вход по ssh.
ВМ и образ после проверки удалены.

## Особенности стенда

- OAuth-токены, выданные после 01.06.2026, не обмениваются на IAM-токен → использован сервисный аккаунт (`service_account_key_file`; в репозитории значение заменено на `xxxxx`, ключ удалён).
- Квота network-ssd в зоне исчерпана → `disk_type = "network-hdd"`.
- Собственные subnet и security group; `use_ipv4_nat = true`, иначе у ВМ нет внешнего IP.
- Провайдер режет входящий TCP/22 → sshd переведён на порт 2222 (`ssh_port = 2222` + cloud-init `Port 2222`), пользователь образа — `yc-user`.

## Файлы

- `src/Vagrantfile`
- `src/mydebian.json.pkr.hcl`
- `src/scripts/install-docker.sh`
- `src/cloud-init-sshport.yaml`

## Скриншоты

![screenshot-1](screenshot-1.png)

![screenshot-2](screenshot-2.png)