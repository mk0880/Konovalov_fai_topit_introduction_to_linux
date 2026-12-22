<center>

# **Министерство науки и высшего образования Российской Федерации**

# ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ

# **НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО**

# ITMO University


## ФАКУЛЬТЕТ ПРИКЛАДНОЙ ИНФОРМАТИКИ

&nbsp;

&nbsp;

### Отчет по лабораторной работе №5
### по дисциплине "Основы ОС Linux"
### Тема: Основы контейнеризации в Linux: Docker

&nbsp;

&nbsp;

</center>

<div style="text-align: right;">

**Выполнил:**<br>
Коновалов Матвей Александрович<br>
Top IT PRO 1.2

&nbsp;

**Проверил:**

</div>

&nbsp;

&nbsp;

<center>

Санкт-Петербург<br>
2026 г.

</center>

## Artifacts
### Часть 1. Установка и проверка Docker

#### docker run hello-world

    Unable to find image 'hello-world:latest' locally
    latest: Pulling from library/hello-world
    4f55086f7dd0: Pull complete
    d5e71e642bf5: Download complete
    Digest: sha256:8c1bdbe92e92a6c632bd8ece95b3547a40c7607df1e44fd91f649a030a4abdd1
    Status: Downloaded newer image for hello-world:latest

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

#### docker version

    Client: Docker Engine - Community
    Version:           29.10.2
    API version:       1.57
    Go version:        go1.27.5
    Git commit:        57d3ebd
    Built:             Thu Dec 10 20:26:19 2026
    OS/Arch:           linux/amd64
    Context:           default
    permission denied while trying to connect to the docker API at unix:///var/run/docker.sock


#### docker system info

    Client: Docker Engine - Community
    Version:    29.10.2
    Context:    default
    Debug Mode: false
    Plugins:
    buildx: Docker Buildx (Docker Inc.)
        Version:  v0.39.1
        Path:     /usr/libexec/docker/cli-plugins/docker-buildx
    compose: Docker Compose (Docker Inc.)
        Version:  v5.8.1
        Path:     /usr/libexec/docker/cli-plugins/docker-compose

    Server:
    permission denied while trying to connect to the docker API at unix:///var/run/docker.sock

### Часть 2. Первые контейнеры

#### docker ps -a (контейнер created)

    CONTAINER ID   IMAGE         COMMAND                  CREATED        STATUS                    PORTS     NAMES
    c8624338f159   nginx         "/docker-entrypoint.…"   16 hours ago   Created                             web1
    ebf7840d552d   hello-world   "/hello"                 17 hours ago   Exited (0) 17 hours ago             magical_rubin

#### docker ps (контейнер running)

    CONTAINER ID   IMAGE     COMMAND                  CREATED        STATUS         PORTS     NAMES
    c8624338f159   nginx     "/docker-entrypoint.…"   16 hours ago   Up 6 seconds   80/tcp    web1


#### docker ps -a (контейнер exited)

    CONTAINER ID   IMAGE         COMMAND                  CREATED        STATUS                              PORTS     NAMES
    c8624338f159   nginx         "/docker-entrypoint.…"   16 hours ago   Exited (0) Less than a second ago             web1
    ebf7840d552d   hello-world   "/hello"                 17 hours ago   Exited (0) 17 hours ago                       magical_rubin

#### Разные способы запуска контейнеров

    sudo docker run -d(in background) --name web2 ngnix

    sudo docker run -it(i-keep stdin open, t-allocate tty) --name u1 ubuntu bash

    sudo docker run --rm(remove on exit) ubuntu echo "Hello, Docker!"

    sudo docker run -d --name web3 --memory=256m --cpus=0.5 nginx

#### docker top web2

    /docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
    /docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
    /docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
    10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
    10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
    /docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
    /docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
    /docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
    /docker-entrypoint.sh: Configuration complete; ready for start up
    2026/12/22 08:47:48 [notice] 1#1: using the "epoll" event method
    2026/12/22 08:47:48 [notice] 1#1: nginx/1.31.11
    2026/12/22 08:47:48 [notice] 1#1: built by gcc 14.2.0 (Debian 14.2.0-19)
    2026/12/22 08:47:48 [notice] 1#1: OS: Linux 6.12.113+deb13-amd64
    2026/12/22 08:47:48 [notice] 1#1: getrlimit(RLIMIT_NOFILE): 1024:524288
    2026/12/22 08:47:48 [notice] 1#1: start worker processes
    2026/12/22 08:47:48 [notice] 1#1: start worker process 29


#### ps -ef | grep '[n]ginx'

    root        2421    2399  0 11:47 ?        00:00:00 nginx: master process nginx -g daemon off;
    tss         2466    2421  0 11:47 ?        00:00:00 nginx: worker process


#### docker stats --no-stream

    CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT    MEM %     NET I/O         BLOCK I/O        PIDS
    7aa49fd6319d   web2      0.00%     4.25MiB / 1.928GiB   0.22%     3.54kB / 126B   1.7MB / 16.4kB   2

#### Однострочник для безопасного удаления контейнеров

```bash
read -rp "Type NO to delete: " answer; if [ "$answer" = "NO" ]; then sudo docker ps -aq | xargs -r sudo docker rm -f; else echo "...yes?"; fi
```

#### Проверка однострочника

**Неверный ввод:**

    ...yes?

**Верный ввод:**

    4b509aacfc11
    8de32b2b6d64
    7d47a3e1e658

### Часть 3. Образ и контейнер: commit и Dockerfile

#### docker diff - lists files created in container

    C /etc
    A /etc/nanorc
    C /etc/alternatives
    A /etc/alternatives/pico
    A /etc/alternatives/editor
    C /root
    A /root/.bash_history
    C /var
    C /var/log
    C /var/log/dpkg.log
    C /var/log/alternatives.log
    C /var/log/apt
    C /var/log/apt/eipp.log.xz
    C /var/log/apt/history.log
    A /var/log/apt/term.log
    C /var/lib
    C /var/lib/dpkg
    C /var/lib/dpkg/info
    A /var/lib/dpkg/info/nano.postinst
    A /var/lib/dpkg/info/nano.prerm



#### Проверка nano в исходном образе ubuntu - no nano

    

#### Проверка nano в образе my_ubuntu_nano(sudo docker commit base my_ubuntu_nano)

    /usr/bin/nano

#### Dockerfile

    FROM ubuntu:24.04

    RUN apt-get update && \
        apt-get install -y nano iputils-ping && \
        rm -rf /var/lib/apt/lists/*

    CMD ["/bin/bash"]

#### Сравнение образов

    IMAGE                   ID             DISK USAGE   CONTENT SIZE   EXTRA
    hello-world:latest      8c1bdbe92e92       25.9kB         9.49kB
    my-ubuntu:1.0           410d37f7cb72        121MB         30.4MB
    my_ubuntu_nano:latest   b5b6492e2428        242MB         76.4MB
    nginx:latest            d7651a0bea49        244MB         66.9MB
    ubuntu:latest           a8417def3fc3        163MB         45.9MB



**История слоёв my_ubuntu_nano:**

    IMAGE          CREATED          CREATED BY                                      SIZE      COMMENT
    b5b6492e2428   50 seconds ago   /bin/bash                                       48.9MB
    a8417def3fc3   4 weeks ago      umoci raw add-layer --image /home/buildd/roc…   12.3kB    Add rock control metadata
    <missing>      4 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set annotations
    <missing>      4 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set labels
    <missing>      4 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set default PATH for bare-based rock
    <missing>      4 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set default commands
    <missing>      4 weeks ago      umoci config --image /home/buildd/rockcraft-…   0B        Set entrypoint
    <missing>      4 weeks ago      umoci raw add-layer --image /home/buildd/roc…   117MB


**История слоёв my-ubuntu:1.0:**

    IMAGE          CREATED       CREATED BY                                      SIZE      COMMENT
    410d37f7cb72   4 hours ago   CMD ["/bin/bash"]                               0B        buildkit.dockerfile.v0
    <missing>      4 hours ago   RUN /bin/sh -c apt-get update &&     apt-get…   2.45MB    buildkit.dockerfile.v0
    <missing>      7 days ago    /bin/sh -c #(nop)  CMD ["/bin/bash"]            0B
    <missing>      7 days ago    /bin/sh -c #(nop) ADD file:386e8095830c34a79…   87.7MB
    <missing>      7 days ago    /bin/sh -c #(nop)  LABEL org.opencontainers.…   0B
    <missing>      7 days ago    /bin/sh -c #(nop)  ARG LAUNCHPAD_BUILD_ARCH     0B
    <missing>      7 days ago    /bin/sh -c #(nop)  ARG RELEASE                  0B

### Часть 4. Данные и сеть

#### Bind mount

    sudo docker run -d --name d1 -v /tmp/realdir:/app ubuntu sleep infinity
    sudo docker exec d1 ls /app
    sudo docker exec d1 cat /app/host.txt

    664ea9bca575ef444cf7995ad96fba415df449eb21fe2416932449ad812a57f2
    host.txt
    File from host


#### Именованный том

    sudo docker volume create my_data
    sudo docker run -d --name d2 -v my_data:/data ubuntu sleep infinity
    sudo docker exec d2 sh -c 'echo "Persistent data" > /data/test.txt'
    sudo docker exec d2 cat /data/test.txt

    my_data
    3a1364ec0294c8a26958a649105ea5cae1029fbdac80788c4afafea1371223c6
    Persistent data

#### Копирование файлов
sudo docker cp /tmp/host_file.txt d1:/app/host_file.txt
sudo docker exec d1 cat /app/host_file.txt
sudo docker exec d1 sh -c 'echo "Copied from container" > /app/container_file.txt'
sudo docker cp d1:/app/container_file.txt /tmp/container_file.txt
cat /tmp/container_file.txt

Successfully copied 17B (transferred 2.05kB) to d1:/app/host_file.txt
Copied from host
Copied from container

#### Публикация порта

    sudo docker run -d --name web -p 8080:80 nginx
    curl http://localhost:8080
    sudo ss -ltnp

    <!DOCTYPE html>
    <html>
    <head>
    <title>Welcome to nginx!</title>
    <style>
    html { color-scheme: light dark; }
    body { width: 35em; margin: 0 auto;
    font-family: Tahoma, Verdana, Arial, sans-serif; }
    </style>
    </head>
    <body>
    <h1>Welcome to nginx!</h1>
    <p>If you see this page, nginx is successfully installed and working.
    Further configuration is required for the web server, reverse proxy,
    API gateway, load balancer, content cache, or other features.</p>

    <p>For online documentation and support please refer to
    <a href="https://nginx.org/">nginx.org</a>.<br/>
    To engage with the community please visit
    <a href="https://community.nginx.org/">community.nginx.org</a>.<br/>
    For enterprise grade support, professional services, additional
    security features and capabilities please refer to
    <a href="https://f5.com/nginx">f5.com/nginx</a>.</p>

    <p><em>Thank you for using nginx.</em></p>
    </body>
    </html>

    State    Recv-Q   Send-Q     Local Address:Port       Peer Address:Port   Process
    LISTEN   0        128              0.0.0.0:22              0.0.0.0:*       users:(("sshd",pid=1067,fd=6))
    LISTEN   0        4096           127.0.0.1:631             0.0.0.0:*       users:(("cupsd",pid=2975,fd=7))
    LISTEN   0        4096             0.0.0.0:8080            0.0.0.0:*       users:(("docker-proxy",pid=5749,fd=8))
    LISTEN   0        128                 [::]:22                 [::]:*       users:(("sshd",pid=1067,fd=7))
    LISTEN   0        4096               [::1]:631                [::]:*       users:(("cupsd",pid=2975,fd=6))
    LISTEN   0        4096                [::]:8080               [::]:*       users:(("docker-proxy",pid=5754,fd=8))



#### Сеть

    sudo docker network create my_network
    sudo docker run -dit --name u1 --network my_network my-ubuntu:1.0
    sudo docker run -dit --name u2 --network my_network my-ubuntu:1.0
    sudo docker exec u1 ping -c 2 u2

    PING u2 (172.18.0.3) 56(84) bytes of data.
    64 bytes from u2.my_network (172.18.0.3): icmp_seq=1 ttl=64 time=0.132 ms
    64 bytes from u2.my_network (172.18.0.3): icmp_seq=2 ttl=64 time=0.047 ms

    --- u2 ping statistics ---
    2 packets transmitted, 2 received, 0% packet loss, time 1003ms
    rtt min/avg/max/mdev = 0.047/0.089/0.132/0.042 ms
    NETWORK ID     NAME         DRIVER    SCOPE
    bea1bc9a99f1   bridge       bridge    local
    2764b1db0848   host         host      local
    ae042bddaa84   my_network   bridge    local
    0164a0a7b2d9   none         null      local
    [
        {
            "Name": "my_network",
            "Id": "ae042bddaa8409d21e4b31ed9ae43d04705586c35c01d6fbe76b2c19fef3fbef",
            "Created": "2026-12-22T22:02:24.766141568+03:00",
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
                "5f02c16854ee09c352232f212c2d4c76f6897d1a5bb2a0630ac2f0ea311b64bf": {
                    "Name": "u1",
                    "EndpointID": "5d9f81adb3fac6abbc5b3a6d0a03e401cf640393ef513b195ce35e754a1fe8e4",
                    "MacAddress": "9a:41:11:a9:ea:71",
                    "IPv4Address": "172.18.0.2/16",
                    "IPv6Address": ""
                },
                "63cf720a33210fddf4c00a5168208b1780beab94942c92178ee79de7e3f5efaf": {
                    "Name": "u2",
                    "EndpointID": "9a2096d68870ed5cb5baa6b4d33e839f45a06278dc81a98e5d4a9779dfd2295a",
                    "MacAddress": "86:0d:c1:1c:1c:df",
                    "IPv4Address": "172.18.0.3/16",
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

### Часть 5. Практика: WordPress и MySQL

    sudo docker network create wp_net
    sudo mkdir -p /wp/db_data /wp/wp_data

#### Блок А. Запуск с параметрами в командной строке

    sudo docker run -d \
    --name wp_db \
    --network wp_net \
    -v /wp/db_data:/var/lib/mysql \
    -e MYSQL_ROOT_PASSWORD=RootPass123 \
    -e MYSQL_DATABASE=wordpress \
    -e MYSQL_USER=wpuser \
    -e MYSQL_PASSWORD=WpPass123 \
    mysql:8.0

    sudo docker run -d \
    --name wp_web \
    --network wp_net \
    -p 8080:80 \
    -v /wp/wp_data:/var/www/html/wp-content \
    -e WORDPRESS_DB_HOST=wp_db:3306 \
    -e WORDPRESS_DB_NAME=wordpress \
    -e WORDPRESS_DB_USER=wpuser \
    -e WORDPRESS_DB_PASSWORD=WpPass123 \
    wordpress:6.8-php8.3-apache


#### Блок Б. Пересоздание с ограничениями и файлами конфигурации

    sudo nano /wp/db.env
    MYSQL_ROOT_PASSWORD=RootPass123
    MYSQL_DATABASE=wordpress
    MYSQL_USER=wpuser
    MYSQL_PASSWORD=WpPass123

    sudo nano /wp/wp.env
    WORDPRESS_DB_HOST=wp_db:3306
    WORDPRESS_DB_NAME=wordpress
    WORDPRESS_DB_USER=wpuser
    WORDPRESS_DB_PASSWORD=WpPass123

    sudo docker run -d \
    --name wp_db \
    --network wp_net \
    -v /wp/db_data:/var/lib/mysql \
    --env-file /wp/db.env \
    --memory=512m \
    --cpus=0.5 \
    mysql:8.0

    sudo docker run -d \
    --name wp_web \
    --network wp_net \
    -p 8080:80 \
    -v /wp/wp_data:/var/www/html/wp-content \
    --env-file /wp/wp.env \
    --memory=512m \
    --cpus=0.5 \
    wordpress:6.8-php8.3-apache

    CONTAINER ID   IMAGE                         COMMAND                  CREATED         STATUS         PORTS                                     NAMES
    18467db0c5da   wordpress:6.8-php8.3-apache   "docker-entrypoint.s…"   6 minutes ago   Up 6 minutes   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   wp_web
    c4c9d2f03b86   mysql:8.0                     "docker-entrypoint.s…"   6 minutes ago   Up 6 minutes   3306/tcp, 33060/tcp                       wp_db

    HTTP/1.1 200 OK
    Date: Tue, 22 Dec 2026 20:13:19 GMT
    Server: Apache/2.4.65 (Debian)
    X-Powered-By: PHP/8.3.28
    Link: <http://127.0.0.1:8080/index.php?rest_route=/>; rel="https://api.w.org/"
    Content-Type: text/html; charset=UTF-8

### Часть 6. Раздел «Docker» в скрипте инвентаризации

На основе `script_passport_v4.sh` создан `script_passport_v5.sh`.

**Внесённые изменения:**

1. Изменена версия формата отчёта в функции `log_run` с `v4` на `v5`.
2. Добавлен сбор информации о Docker в отдельный временный файл `PASSPORT/tmp/docker.tmp`.
3. Добавлена проверка наличия команды `docker` с помощью `command -v`.
4. Если Docker не установлен, в отчёт записывается сообщение `Docker не установлен`. Скрипт продолжает работу.
5. Добавлена проверка состояния службы Docker с помощью `systemctl is-active docker`. Если служба не запущена, записывается сообщение `Docker установлен, служба не запущена`.
6. Если Docker работает, в отчёт добавляются:
   - версия клиента Docker;
   - версия сервера Docker;
   - список образов: репозиторий, тег, ID и размер;
   - список запущенных контейнеров: ID, имя, образ, статус и порты.
7. Если запущенных контейнеров нет, выводится сообщение `Запущенных контейнеров нет`.
8. Новый раздел добавлен в формирование отчёта с помощью существующей функции `write_section`.
9. Существующие функции, архитектура сбора данных и механизм очистки временных файлов сохранены.

### Ответы на вопросы

**1. Чем контейнер отличается от виртуальной машины? Какие механизмы ядра Linux обеспечивают изоляцию контейнера?**

Виртуальная машина имеет собственную ОС и ядро, а контейнер использует ядро хостовой системы. Изоляцию обеспечивают namespaces (изолируют процессы, сеть и файловую систему) и cgroups (ограничивают ресурсы).

**2. Чем образ отличается от контейнера? Что происходит с данными при удалении контейнера? Почему nano не появился в исходном образе ubuntu?**

Образ — неизменяемый шаблон, контейнер — его запущенный или остановленный экземпляр с дополнительным изменяемым слоем. При удалении контейнера этот слой удаляется. Nano был установлен только в слое контейнера, поэтому исходный образ не изменился.

**3. Что делает docker commit и что показывает docker diff? Какой слой попадает в новый образ?**

`docker commit` создаёт новый образ из изменений контейнера. `docker diff` показывает изменения файловой системы: A — добавление, C — изменение, D — удаление. В новый образ попадают изменения файловой системы контейнера, но не содержимое подключённых томов.

**4. Чем образ из commit хуже образа из Dockerfile? Когда commit уместен?**

Недостатки commit:
- Сложно повторить сборку.
- Не видно точных команд создания образа.
- Можно случайно сохранить временные файлы и секреты.
- Сложнее поддерживать и версионировать.

`commit` полезен для быстрого сохранения состояния контейнера или экспериментов.

**5. Был ли контейнер MySQL доступен из внешней сети? Почему?**

Нет. Для MySQL не публиковался порт через `-p`. Он был доступен WordPress внутри Docker-сети `wp_net`, но не напрямую извне.

**6. Почему сайт после пересоздания контейнеров в Блоке Б остался доступным и с теми же данными?**

Потому что данные MySQL и WordPress хранились на хосте в bind mount (`/wp/db_data` и `/wp/wp_data`). Удаление контейнеров не удалило эти каталоги.

**7. Как автоматически запускать контейнеры при старте системы без docker-compose?**

Использовать параметр `--restart`, например `--restart unless-stopped`. Docker будет автоматически запускать контейнер после перезагрузки системы.

**8. Как поставить конкретную версию образа и почему тег latest нежелателен?**

Указать тег версии после двоеточия, например `docker pull mysql:8.0`. Тег `latest` может указывать на разные версии со временем, поэтому сборка становится менее предсказуемой.

**9. Как в Linux посмотреть строку запуска процесса, в том числе процесса контейнера?**

Использовать `ps -ef` или `ps aux`. Для конкретного процесса можно посмотреть `/proc/PID/cmdline`. Процессы контейнеров также видны на хосте.

**10. В чём преимущество --env-file по сравнению с -e?**

`--env-file` позволяет хранить переменные в отдельном файле и не перечислять их в длинной команде. Это удобнее для настройки и повторного запуска контейнеров.

**11. Чем опасна команда docker rm -f $(docker ps -aq)? Зачем подтверждение и что происходит с данными bind mount?**

Команда принудительно удаляет все контейнеры, включая нужные. Подтверждение защищает от случайного удаления. Данные в bind mount остаются на хосте, потому что хранятся вне контейнера.

**12. Как скрипт определяет, что Docker установлен и работает? Что покажет скрипт при остановленной службе?**

Скрипт проверяет наличие команды через `command -v docker`, затем проверяет службу через `systemctl is-active docker`. Если служба остановлена, выводит `Docker установлен, служба не запущена`.