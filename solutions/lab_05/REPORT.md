# ПРАКТИЧЕСКАЯ РАБОТА №5

**Дисциплина:** «Введение в OC Linux»
**Тема:** Основы контейнеризации в Linux: Docker

**Выполнила:** Гейко Валерия Игоревна
**Проверил:** Береснев Артем Дмитриевич

**Дата**: 16.12.2026
**Санкт-Петербург 2026**

---
# Артефакты

## Часть 1

Вывод `docker version`:
```bash
Client: Docker Engine - Community
 Version:           29.10.2
 API version:       1.57
 Go version:        go1.27.5
 Git commit:        57d3ebd
 Built:             Thu Dec 10 20:26:19 2026
 OS/Arch:           linux/amd64
 Context:           default

Server: Docker Engine - Community
 Engine:
  Version:          29.10.2
  API version:      1.57 (minimum version 1.40)
  Go version:       go1.27.5
  Git commit:       d47b472
  Built:            Thu Dec 10 20:26:11 2026
  OS/Arch:          linux/amd64
  Experimental:     false
 containerd:
  Version:          v2.4.3
  GitCommit:        4c315d1b6e22360ebab31214e9e4302f503988df
 runc:
  Version:          1.5.3
  GitCommit:        v1.5.3-0-g46365c62
 docker-init:
  Version:          0.19.0
  GitCommit:        de40ad0
```

Вывод фрагментов `docker system info`
```bash
Client: Docker Engine - Community
 Version:    29.10.2

Server:
 Containers: 2
  Running: 0
  Paused: 0
  Stopped: 2
 Images: 5
 Storage Driver: overlayfs
  driver-type: io.containerd.snapshotter.v1
```

Вывод `hello-world`
```bash
Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (amd64)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/
```
## Часть 2. Первые контейнеры 

Вывод `sudo docker top web2`
```bash
UID                 PID                 PPID                C                   STIME               TTY                 TIME                CMD
root                2194                2171                0                   12:26               ?                   00:00:00            nginx: master process nginx -g daemon off;
101                 2241                2194                0                   12:26               ?                   00:00:00            nginx: worker process
101                 2242                2194                0                   12:26               ?                   00:00:00            nginx: worker process
```
Вывод `sudo ps -ef | grep '[n]ginx'`
```bash
root        2194    2171  0 12:26 ?        00:00:00 nginx: master process nginx -g daemon off;
101         2241    2194  0 12:26 ?        00:00:00 nginx: worker process
101         2242    2194  0 12:26 ?        00:00:00 nginx: worker process
root        2543    2518  0 12:30 ?        00:00:00 nginx: master process nginx -g daemon off;
101         2591    2543  0 12:30 ?        00:00:00 nginx: worker process
101         2592    2543  0 12:30 ?        00:00:00 nginx: worker process
```


Вывод `sudo docker inspect -f '{{.State.Pid}}' web2`
```bash
2194
```

Фрагмент вывода `sudo docker inspect web3`
```bash
[
    {
        "HostConfig": {
            "Memory": 268435456
        },
        "NetworkSettings": {
            "Networks": {
                "bridge": {
                    "IPAddress": "172.17.0.3"
                }
            }
        }
    }
]
```


Вывод `sudo grep NSpid /proc/2194/status`
```bash
NSpid:	2194	1
```
Вывод `sudo docker stats --no-stream`
```bash
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT     MEM %     NET I/O         BLOCK I/O         PIDS
4a31662b3698   web3      0.00%     3.344MiB / 256MiB     1.31%     1.08kB / 126B   0B / 12.3kB       3
79b82551c536   web2      0.00%     4.926MiB / 1.927GiB   0.25%     1.59kB / 126B   1.73MB / 16.4kB   3
```


Однострочник из задания 8:
```bash
read -rp "Type I AM SURE to delete ALL containers: " ans; if [ "$ans" = "I AM SURE" ]; then sudo docker ps -aq | xargs -r sudo docker rm -f; else echo "CANCELED"; fi
```
Вывод `pstree -sp 2194`

```
systemd(1)---containerd-shim(2171)---nginx(2194)-+-nginx(2241)
                                                 -nginx(2242)
```
## Часть 3.

Вывод `sudo docker diff base | head -20`
```bash
C /usr/share
C /usr/share/doc-base
A /usr/share/doc-base/nano.nano
A /usr/share/doc-base/nano.nano-faq
C /usr/share/lintian
C /usr/share/lintian/overrides
A /usr/share/lintian/overrides/nano
C /usr/share/doc
A /usr/share/doc/nano
A /usr/share/doc/nano/changelog.Debian.gz
A /usr/share/doc/nano/copyright
A /usr/share/doc/nano/examples
A /usr/share/nano
A /usr/share/nano/ruby.nanorc
A /usr/share/nano/tcl.nanorc
A /usr/share/nano/texinfo.nanorc
A /usr/share/nano/cmake.nanorc
A /usr/share/nano/css.nanorc
A /usr/share/nano/haskell.nanorc
```
`sudo docker run --rm ubuntu which nano`
Образ ubuntu не изменился. Установка nano в контейнере base затронула только изменяемый слой этого контейнера, а не образ.
`sudo docker images`
```
IMAGE                         ID             DISK USAGE   CONTENT SIZE   EXTRA
hello-world:latest            8c1bdbe92e92       25.9kB         9.49kB        
my_ubuntu_nano:latest         34c440fc87b6        240MB         75.6MB        
mysql:8.0                     7dcddc01f13b        1.1GB          249MB        
nginx:latest                  de707b1306d4        255MB         69.8MB        
ubuntu:latest                 a8417def3fc3        163MB         45.9MB   U    
wordpress:6.8-php8.3-apache   30bff39330d1       1.06GB          272MB        
```
`sudo docker image history my_ubuntu_nano`
```
IMAGE          CREATED       CREATED BY                                      SIZE      COMMENT
34c440fc87b6   2 hours ago   /bin/bash                                       47.7MB    
a8417def3fc3   3 weeks ago   umoci raw add-layer --image /home/buildd/roc…   12.3kB    Add rock control metadata
<missing>      3 weeks ago   umoci config --image /home/buildd/rockcraft-…   0B        Set annotations
<missing>      3 weeks ago   umoci config --image /home/buildd/rockcraft-…   0B        Set labels
<missing>      3 weeks ago   umoci config --image /home/buildd/rockcraft-…   0B        Set default PATH for bare-based rock
<missing>      3 weeks ago   umoci config --image /home/buildd/rockcraft-…   0B        Set default commands
<missing>      3 weeks ago   umoci config --image /home/buildd/rockcraft-…   0B        Set entrypoint
<missing>      3 weeks ago   umoci raw add-layer --image /home/buildd/roc…   117MB     
```
`sudo docker image history my-ubuntu:1.0`
```
IMAGE          CREATED             CREATED BY                                      SIZE      COMMENT
c586ec6e5136   About an hour ago   CMD ["/bin/bash"]                               0B        buildkit.dockerfile.v0
<missing>      About an hour ago   RUN /bin/sh -c apt-get update && apt-get ins…   2.45MB    buildkit.dockerfile.v0
<missing>      3 weeks ago         /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B        
<missing>      3 weeks ago         /bin/sh -c #(nop) ADD file:99999b0090aa60eb3…   87.7MB    
<missing>      3 weeks ago         /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B        
<missing>      3 weeks ago         /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B        
<missing>      3 weeks ago         /bin/sh -c #(nop)  ARG RELEASE                  0B        
```
## Часть 4. Данные и сеть

Команды:
```bash
sudo docker run -dit --name base ubuntu
sudo docker exec -it base bash
sudo docker diff base | head -20 | tee -a rep5.md
sudo docker run --rm ubuntu which nano
sudo docker commit base my_ubuntu_nano
sudo docker image history my_ubuntu_nano | tee -a rep5.md
sudo docker run --rm my_ubuntu_nano which nano
sudo docker rm -f base
cat Dockerfile
sudo docker build -t my-ubuntu:1.0 .
sudo docker run --rm my-ubuntu:1.0 which nano
sudo docker run --rm my-ubuntu:1.0 which ping
sudo docker images | grep -E 'my_ubuntu_nano|my-ubuntu' | tee -a rep5.md
sudo docker image history my-ubuntu:1.0 | tee -a rep5.md
sudo docker rmi my_ubuntu_nano
```

`docker volume ls`
```
DRIVER    VOLUME NAME
local     my_data
```
`docker volume inspect my_data`
```
[
    {
        "CreatedAt": "2026-12-16T16:13:14+03:00",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/my_data/_data",
        "Name": "my_data",
        "Options": null,
        "Scope": "local"
    }
]
```
`docker network ls`
```
NETWORK ID     NAME         DRIVER    SCOPE
4f24abd834c4   bridge       bridge    local
a496baa594bc   host         host      local
184033c14598   my_network   bridge    local
1b9d849bffe6   none         null      local
```
`docker network inspect my_network`
```
[
    {
        "Name": "my_network",
        "Id": "184033c14598bedb51494dfc0cf5b325e9ae051b0a713618be67ed3c86613515",
        "Created": "2026-12-16T16:27:10.522679426+03:00",
        "Scope": "local",
        "Driver": "bridge",
        "EnableIPv4": true,
        "EnableIPv6": false,
        "IPAM": {
            "Driver": "default",
            "Options": {},
            "Config": [
                {
                    "Subnet": "172.18.0.0/16",
                    "Gateway": "172.18.0.1"
                }
            ]
        },
        "Internal": false,
        "Attachable": false,
        "Ingress": false,
        "ConfigFrom": {
            "Network": ""
        },
        "ConfigOnly": false,
        "Options": {},
        "Labels": {},
        "Containers": {
            "1bbfb1c1b735ca2c762748a8cb6818ba6df3e7227822d68461ff5b4ceea08c82": {
                "Name": "u2",
                "EndpointID": "fa1cd4215aa59544da33084e620bb8475c8ef9704cd8edac2a7740f1b1aaaa65",
                "MacAddress": "76:e5:fa:b4:e1:05",
                "IPv4Address": "172.18.0.3/16",
                "IPv6Address": ""
            },
            "c846457e7922454f073d8f0753e704e56197b30cd10c18880701030e0235326c": {
                "Name": "u1",
                "EndpointID": "14c5c28d5025e1e345c26d1bb55f7a6e92a97b760d8018b4c2a180bcc45420d5",
                "MacAddress": "c2:82:a1:54:a2:b7",
                "IPv4Address": "172.18.0.2/16",
                "IPv6Address": ""
            }
        },
        "Status": {
            "IPAM": {
                "Subnets": {
                    "172.18.0.0/16": {
                        "IPsInUse": 5,
                        "DynamicIPsAvailable": 65531
                    }
                }
            }
        }
    }
]
```

## Часть 5. Практика: WordPress и MySQL
Команды:
```bash
sudo docker network create wp_net
mkdir -p /wp/db_data /wp/wp_data
sudo mkdir -p /wp/db_data /wp/wp_data
sudo docker run -d --name wp_db   --network wp_net   -v /wp/db_data:/var/lib/mysql   -e MYSQL_ROOT_PASSWORD=rootpass   -e MYSQL_DATABASE=wordpress   -e MYSQL_USER=wpuser   -e MYSQL_PASSWORD=wppass   mysql:8.0
sudo docker run -d --name wp_web   --network wp_net   -p 8080:80   -v /wp/wp_data:/var/www/html/wp-content   -e WORDPRESS_DB_HOST=wp_db   -e WORDPRESS_DB_NAME=wordpress   -e WORDPRESS_DB_USER=wpuser   -e WORDPRESS_DB_PASSWORD=wppass   wordpress:6.8-php8.3-apache
sudo docker ps
sudo docker stats --no-stream
curl -I http://localhost:8080
sudo docker start wp_db wp_web
curl -I http://localhost:8080
history
history | tail -30 | tee -a rep5.md 
```

```bash
docker run -d --name wp_db \
--network wp_net \
-v /wp/db_data:/var/lib/mysql \
-e MYSQL_ROOT_PASSWORD=rootpass \
-e MYSQL_DATABASE=wordpress \
-e MYSQL_USER=wpuser \
-e MYSQL_PASSWORD=wppass \
mysql:8.0
```

 -d - запустить в фоне
--name wp_db - имя контейнера
--network wp_net - подключить к пользовательской сети
-v /wp/db_data:/var/lib/mysql - bind mount: каталог хоста, каталог в контейнере
-e MYSQL_ROOT_PASSWORD=rootpass - пароль MySQL
-e MYSQL_DATABASE=wordpress - имя базы.
-e MYSQL_USER=wpuser - имя пользователя БД для WordPress.
-e MYSQL_PASSWORD=wppass - пароль пользователя.
mysql:8.0 - образ с конкретным тегом

```bash
docker run -d --name wp_web \
--network wp_net \
-p 8080:80 \
-v /wp/wp_data:/var/www/html/wp-content \
-e WORDPRESS_DB_HOST=wp_db \
-e WORDPRESS_DB_NAME=wordpress \
-e WORDPRESS_DB_USER=wpuser \
-e WORDPRESS_DB_PASSWORD=wppass \
wordpress:6.8-php8.3-apache
```
-d - в фоне.
--name wp_web - имя контейнера.
--network wp_net - та же сеть, что у БД
-p 8080:80 - публикация порта: порт хоста (8080), порт контейнера (80, Apache).
-v /wp/wp_data:/var/www/html/wp-content - bind mount контента WordPress
-e WORDPRESS_DB_HOST=wp_db - адрес БД
-e WORDPRESS_DB_NAME=wordpress - имя БД
-e WORDPRESS_DB_USER=wpuser - пользователь
-e WORDPRESS_DB_PASSWORD=wppass - пароль
wordpress:6.8-php8.3-apache - образ с конкретным тегом


### БЛОК Б
```bash
total 16
drwxr-xr-x 8      999 root     4096 Dec 16 18:02 db_data
-rw------- 1 root     root       94 Dec 16 18:01 db.env
drwxr-xr-x 6 www-data www-data 4096 Jul 15  2025 wp_data
-rw------- 1 root     root      106 Dec 16 17:58 wp.env
```
```bash
docker run -d --name wp_db \
--network wp_net \
-v /wp/db_data:/var/lib/mysql \
--env-file /wp/db.env \
--memory=512m --cpus=0.5 \
mysql:8.0
```

```bash
docker run -d --name wp_web \
--network wp_net \
-p 8080:80 \
-v /wp/wp_data:/var/www/html/wp-content \
--env-file /wp/wp.env \
--memory=512m --cpus=0.5 \
wordpress:6.8-php8.3-apache
```
--env-file /wp/wp.env - переменные из файла
--memory=512m --cpus=0.5 -  лимиты ресурсов
wordpress:6.8-php8.3-apache - образ

```bash
CONTAINER ID   IMAGE                         COMMAND                  CREATED          STATUS          PORTS                                     NAMES
865b85badeb6   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   23 minutes ago   Up 23 minutes   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
1b10611c6e5a   mysql:8.0                     "docker-entrypoint.s…"   23 minutes ago   Up 23 minutes   3306/tcp, 33060/tcp                       wp_db
```
## Часть 6. Раздел «Docker» в скрипте инвентаризации
[script_passport_v5.sh](scripts/script_passport_v5.sh)


# Вопросы и задания
1. **Чем контейнер отличается от виртуальной машины? Какие механизмы ядра Linux обеспечивают изоляцию контейнера?**

    Контейнер использует ядро хоста, поэтому запускается за секунды и весит мало. Виртуальная машина содержит собственное ядро. Изоляция через namespaces (ограничивают видимость процессов, сети, точек монтирования), cgroups (режут потребление CPU и RAM) и OverlayFS (слоистая файловая система).

2. **Чем образ отличается от контейнера? Что происходит с данными в контейнере при его удалении? Почему nano не появился в исходном образе ubuntu, когда вы установили его в контейнере?**

    Образ - это шаблон, а контейнер - это запущенный экземпляр образа, у которого есть изменяемый слой сверху. При удалении контейнера этот верхний слой и все несохранённые в тома данные стираются. nano не появился в образе ubuntu, потому что мы ставили его внутри работающего контейнера (в его изменяемый слой), а сам исходный образ на диске остался нетронутым.

3. **Что делает docker commit и что показывает docker diff? Какой слой контейнера попадает в новый образ, а что в образ не попадает?**

    docker commit делает снимок изменяемого слоя контейнера и превращает его в новый слой образа. docker diff показывает, какие файлы добавились, изменились или удалились по сравнению с исходным образом. В новый образ попадает только содержимое изменяемого слоя контейнера. volumes и bind mounts в образ не попадают.

4. **Чем образ, созданный через commit, хуже образа из Dockerfile? Назовите не менее трёх причин и скажите, в каких случаях commit всё же уместен.**

    сборку нельзя повторить или проверить в Git, образ раздувается мусором (кэш пакетов, история bash), туда могут случайно попасть секреты или пароли. commit уместен только для быстрой отладки или экспериментов.

5. **Был ли контейнер MySQL доступен из внешней сети? Почему?**

    Нет. Мы не указывали флаг -p (публикацию порта). Без публикации портов контейнер доступен только внутри пользовательской сети Docker.

6. **Почему сайт после пересоздания контейнеров в Блоке Б остался доступным и с теми же данными?**

    Потому что данные базы и файлы сайта мы хранили не внутри контейнера, а в примонтированных каталогах хоста. При удалении контейнеров эти внешние папки на хосте не стираются.

7. **Как в Docker автоматически запускать контейнеры при старте системы без docker-compose?**

    При создании или запуске контейнера добавить --restart unless-stopped (или always).

8. **Как поставить конкретную версию образа и почему тег latest нежелателен в учебных и производственных конфигурациях?**

    Указывать тег через двоеточие, например, mysql:8.0. Тег latest нежелателен, потому что при обновлении он подхватит новую версию и наш код может сломаться. 

9. **Как в Linux посмотреть строку запуска процесса (команду и её ключи), в том числе процесса контейнера?**

    ps aux или ps -ef и найти нужный процесс по имени. В /proc/<PID>/cmdline` хранится точная строка запуска процесса.

10. **В чём преимущество передачи параметров через файл (--env-file) по сравнению с ключами -e в командной строке?**

    Безопасность. Если писать пароли через -e, они сохранятся в истории команд. В файле --env-file пароли скрыты, и файлу можно дать права доступа.

11. **Чем опасна команда docker rm -f $(docker ps -aq)? Зачем в однострочнике нужен запрос подтверждения и что происходит с данными в bind mount после такой очистки?**

    Она сносит вообще все контейнеры на машине, принудительно обрывая их работу. Запрос подтверждения нужен, чтобы случайно не запустить это не на той машине. Данные в bind mount остаются на хосте, но сам контейнер придётся создавать заново.

12. **Как ваш скрипт определяет, что Docker установлен и работает? Что покажет скрипт, если служба остановлена?**

    Через command -v docker, статус службы через systemctl is-active docker. Если служба остановлена, выведет сообщение «Docker установлен, служба не запущена», пропустит остальные пункты раздела Docker и продолжит работу.