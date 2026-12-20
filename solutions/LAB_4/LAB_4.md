<center>

# **Министерство науки и высшего образования Российской Федерации**

# ФЕДЕРАЛЬНОЕ ГОСУДАРСТВЕННОЕ АВТОНОМНОЕ ОБРАЗОВАТЕЛЬНОЕ УЧРЕЖДЕНИЕ ВЫСШЕГО ОБРАЗОВАНИЯ

# **НАЦИОНАЛЬНЫЙ ИССЛЕДОВАТЕЛЬСКИЙ УНИВЕРСИТЕТ ИТМО**

# ITMO University


## ФАКУЛЬТЕТ ПРИКЛАДНОЙ ИНФОРМАТИКИ

&nbsp;

&nbsp;

### Отчет по лабораторной работе №4
### по дисциплине "Основы ОС Linux"
### Тема: Linux: диски, файловые системы, LVM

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
### Часть 1

#### lsblk

    NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
    sda      8:0    0   20G  0 disk
    ├─sda1   8:1    0 18.9G  0 part /
    ├─sda2   8:2    0    1K  0 part
    └─sda5   8:5    0  1.1G  0 part [SWAP]
    sdb      8:16   0    2G  0 disk
    └─sdb1   8:17   0    1G  0 part
    sr0     11:0    1 50.7M  1 rom


#### blockdev

- `blockdev --getss`: 512
- `blockdev --getsz`: 4194304

#### df -h

    Filesystem      Size  Used Avail Use% Mounted on
    udev            958M     0  958M   0% /dev
    tmpfs           198M  1.2M  197M   1% /run
    /dev/sda1        19G  7.2G   11G  41% /
    tmpfs           987M   12K  987M   1% /dev/shm
    tmpfs           5.0M     0  5.0M   0% /run/lock
    tmpfs           1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
    tmpfs           987M   16K  987M   1% /tmp
    vmshare         931G  709G  222G  77% /mnt/share
    vmshare         931G  709G  222G  77% /media/sf_vmshare
    tmpfs           198M  112K  198M   1% /run/user/1001
    /dev/sdb1       974M  284K  906M   1% /mnt/disk1

### Часть 2

#### tune2fs

**Корневая файловая система:**

    tune2fs 1.47.2 (1-Jan-2025)
    Filesystem magic number:  0xEF53
    Filesystem state:         clean
    Inode count:              1240320
    Block count:              4960256
    Reserved block count:     248012
    Free blocks:              3054062
    Free inodes:              1044783
    Last write time:          Sun Dec 20 11:22:28 2026
    Mount count:              19

**Значения до изменения резерва на `/mnt/disk1`:**

    Block count:              262144
    Reserved block count:     13107


**Значения после изменения резерва на `/mnt/disk1`:**

    Block count:              262144
    Reserved block count:     2621


#### df -i

    Filesystem      Inodes  IUsed   IFree IUse% Mounted on
    /dev/sda1      1240320 195622 1044698   16% /

### Часть 3

#### fdisk -l до изменения

    Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
    Disk model: VBOX HARDDISK
    Units: sectors of 1 * 512 = 512 bytes
    Sector size (logical/physical): 512 bytes / 512 bytes
    I/O size (minimum/optimal): 512 bytes / 512 bytes
    Disklabel type: gpt
    Disk identifier: E1063C1D-BD68-4B26-AF57-C0F05A246B94

    Device     Start     End Sectors Size Type
    /dev/sdb1   2048 2099199 2097152   1G Linux filesystem


#### fdisk -l после изменения

    Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
    Disk model: VBOX HARDDISK
    Units: sectors of 1 * 512 = 512 bytes
    Sector size (logical/physical): 512 bytes / 512 bytes
    I/O size (minimum/optimal): 512 bytes / 512 bytes
    Disklabel type: gpt
    Disk identifier: E1063C1D-BD68-4B26-AF57-C0F05A246B94

    Device     Start     End Sectors Size Type
    /dev/sdb1   2048 4192255 4190208   2G Linux filesystem


#### resize2fs

    sudo resize2fs /dev/sdb1
        resize2fs 1.47.2 (1-Jan-2025)
        Resizing the filesystem on /dev/sdb1 to 523776 (4k) blocks.
        The filesystem on /dev/sdb1 is now 523776 (4k) blocks long.

### Часть 4

#### lsblk

    NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
    sda                           8:0    0   20G  0 disk
    ├─sda1                        8:1    0 18.9G  0 part /
    ├─sda2                        8:2    0    1K  0 part
    └─sda5                        8:5    0  1.1G  0 part [SWAP]
    sdb                           8:16   0    2G  0 disk
    └─sdb1                        8:17   0    2G  0 part
    sdc                           8:32   0    2G  0 disk
    └─sdc1                        8:33   0    2G  0 part
    └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
    sdd                           8:48   0    2G  0 disk
    └─sdd1                        8:49   0    2G  0 part
    └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
    sde                           8:64   0    2G  0 disk
    └─sde1                        8:65   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdf                           8:80   0    2G  0 disk
    └─sdf1                        8:81   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdg                           8:96   0    2G  0 disk
    └─sdg1                        8:97   0    2G  0 part
    ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdh                           8:112  0    2G  0 disk
    └─sdh1                        8:113  0    2G  0 part
    ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdi                           8:128  0    2G  0 disk
    └─sdi1                        8:129  0    2G  0 part
    sr0                          11:0    1 50.7M  1 rom


#### vgs / vgdisplay

    VG   #PV #LV #SN Attr   VSize VFree
    gr01   2   1   0 wz--n- 3.99g 1016.00m
    gr02   2   1   0 wz--n- 3.99g       0
    gr03   2   1   0 wz--n- 3.99g    1.98g

    --- Volume group ---
    VG Name               gr02
    System ID
    Format                lvm2
    Metadata Areas        2
    Metadata Sequence No  2
    VG Access             read/write
    VG Status             resizable
    MAX LV                0
    Cur LV                1
    Open LV               1
    Max PV                0
    Cur PV                2
    Act PV                2
    VG Size               3.99 GiB
    PE Size               4.00 MiB
    Total PE              1022
    Alloc PE / Size       1022 / 3.99 GiB
    Free  PE / Size       0 / 0
    VG UUID               caG5pb-y1np-z406-461H-G36E-6REB-AHZsn0

    --- Volume group ---
    VG Name               gr01
    System ID
    Format                lvm2
    Metadata Areas        2
    Metadata Sequence No  2
    VG Access             read/write
    VG Status             resizable
    MAX LV                0
    Cur LV                1
    Open LV               1
    Max PV                0
    Cur PV                2
    Act PV                2
    VG Size               3.99 GiB
    PE Size               4.00 MiB
    Total PE              1022
    Alloc PE / Size       768 / 3.00 GiB
    Free  PE / Size       254 / 1016.00 MiB
    VG UUID               2OfjzW-kVTI-mwle-ekHF-am9N-QQVG-jc8Ttp

    --- Volume group ---
    VG Name               gr03
    System ID
    Format                lvm2
    Metadata Areas        2
    Metadata Sequence No  3
    VG Access             read/write
    VG Status             resizable
    MAX LV                0
    Cur LV                1
    Open LV               1
    Max PV                0
    Cur PV                2
    Act PV                2
    VG Size               3.99 GiB
    PE Size               4.00 MiB
    Total PE              1022
    Alloc PE / Size       514 / <2.01 GiB
    Free  PE / Size       508 / 1.98 GiB
    VG UUID               W8BuOt-xuRk-LANb-hHea-8yjx-4d93-541SO8


#### lvs / lvdisplay

    LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
    lv_linear gr01 -wi-ao---- 3.00g
    lv_stripe gr02 -wi-ao---- 3.99g
    lv_mirror gr03 rwi-aor--- 1.00g                                    100.00

    --- Logical volume ---
    LV Path                /dev/gr02/lv_stripe
    LV Name                lv_stripe
    VG Name                gr02
    LV UUID                nik4k8-MavB-yy5E-nUDU-ZfYe-AC8s-MZL0Kn
    LV Write Access        read/write
    LV Creation host, time Debian, 2026-12-20 12:22:40 +0300
    LV Status              available
    # open                 1
    LV Size                3.99 GiB
    Current LE             1022
    Segments               1
    Allocation             inherit
    Read ahead sectors     auto
    - currently set to     512
    Block device           254:1

    --- Logical volume ---
    LV Path                /dev/gr01/lv_linear
    LV Name                lv_linear
    VG Name                gr01
    LV UUID                RVLUak-RNlg-itIo-3eoI-XjzW-Us2U-D92MCT
    LV Write Access        read/write
    LV Creation host, time Debian, 2026-12-20 12:22:16 +0300
    LV Status              available
    # open                 1
    LV Size                3.00 GiB
    Current LE             768
    Segments               2
    Allocation             inherit
    Read ahead sectors     auto
    - currently set to     256
    Block device           254:0

    --- Logical volume ---
    LV Path                /dev/gr03/lv_mirror
    LV Name                lv_mirror
    VG Name                gr03
    LV UUID                6sxvS1-DJDt-zcdJ-CrFA-dX91-go8y-Ginj2s
    LV Write Access        read/write
    LV Creation host, time Debian, 2026-12-20 12:22:47 +0300
    LV Status              available
    # open                 1
    LV Size                1.00 GiB
    Current LE             256
    Mirrored volumes       2
    Segments               1
    Allocation             inherit
    Read ahead sectors     auto
    - currently set to     256
    Block device           254:6


#### df -hT для каждого тома

    Filesystem                 Type  Size  Used Avail Use% Mounted on
    /dev/mapper/gr01-lv_linear ext4  2.9G  792K  2.8G   1% /mnt/vol1
    /dev/mapper/gr02-lv_stripe ext4  3.9G  1.1M  3.7G   1% /mnt/vol2
    /dev/mapper/gr03-lv_mirror ext4  974M  280K  906M   1% /mnt/vol3


#### Вывод до расширения lv_linear (lsblk, sudo lvs, df -h /mnt/vol1)

    NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
    sda                           8:0    0   20G  0 disk
    ├─sda1                        8:1    0 18.9G  0 part /
    ├─sda2                        8:2    0    1K  0 part
    └─sda5                        8:5    0  1.1G  0 part [SWAP]
    sdb                           8:16   0    2G  0 disk
    └─sdb1                        8:17   0    2G  0 part
    sdc                           8:32   0    2G  0 disk
    └─sdc1                        8:33   0    2G  0 part
    └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
    sdd                           8:48   0    2G  0 disk
    └─sdd1                        8:49   0    2G  0 part
    └─gr01-lv_linear          254:0    0    3G  0 lvm  /mnt/vol1
    sde                           8:64   0    2G  0 disk
    └─sde1                        8:65   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdf                           8:80   0    2G  0 disk
    └─sdf1                        8:81   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdg                           8:96   0    2G  0 disk
    └─sdg1                        8:97   0    2G  0 part
    ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdh                           8:112  0    2G  0 disk
    └─sdh1                        8:113  0    2G  0 part
    ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdi                           8:128  0    2G  0 disk
    └─sdi1                        8:129  0    2G  0 part
    sr0                          11:0    1 50.7M  1 rom

    LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
    lv_linear gr01 -wi-ao---- 3.00g
    lv_stripe gr02 -wi-ao---- 3.99g
    lv_mirror gr03 rwi-aor--- 1.00g                                    100.00

    Filesystem                  Size  Used Avail Use% Mounted on
    /dev/mapper/gr01-lv_linear  2.9G  792K  2.8G   1% /mnt/vol1


#### Вывод после расширения lv_linear (lsblk, sudo lvs, df -h /mnt/vol1, sudo vgs)

    NAME                        MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
    sda                           8:0    0   20G  0 disk
    ├─sda1                        8:1    0 18.9G  0 part /
    ├─sda2                        8:2    0    1K  0 part
    └─sda5                        8:5    0  1.1G  0 part [SWAP]
    sdb                           8:16   0    2G  0 disk
    └─sdb1                        8:17   0    2G  0 part
    sdc                           8:32   0    2G  0 disk
    └─sdc1                        8:33   0    2G  0 part
    └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
    sdd                           8:48   0    2G  0 disk
    └─sdd1                        8:49   0    2G  0 part
    └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
    sde                           8:64   0    2G  0 disk
    └─sde1                        8:65   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdf                           8:80   0    2G  0 disk
    └─sdf1                        8:81   0    2G  0 part
    └─gr02-lv_stripe          254:1    0    4G  0 lvm  /mnt/vol2
    sdg                           8:96   0    2G  0 disk
    └─sdg1                        8:97   0    2G  0 part
    ├─gr03-lv_mirror_rmeta_0  254:2    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_0 254:3    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdh                           8:112  0    2G  0 disk
    └─sdh1                        8:113  0    2G  0 part
    ├─gr03-lv_mirror_rmeta_1  254:4    0    4M  0 lvm
    │ └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    └─gr03-lv_mirror_rimage_1 254:5    0    1G  0 lvm
        └─gr03-lv_mirror        254:6    0    1G  0 lvm  /mnt/vol3
    sdi                           8:128  0    2G  0 disk
    └─sdi1                        8:129  0    2G  0 part
    └─gr01-lv_linear          254:0    0    4G  0 lvm  /mnt/vol1
    sr0                          11:0    1 50.7M  1 rom

    LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
    lv_linear gr01 -wi-ao---- 4.00g
    lv_stripe gr02 -wi-ao---- 3.99g
    lv_mirror gr03 rwi-aor--- 1.00g                                    100.00

    Filesystem                  Size  Used Avail Use% Mounted on
    /dev/mapper/gr01-lv_linear  3.9G  792K  3.7G   1% /mnt/vol1

    VG   #PV #LV #SN Attr   VSize  VFree
    gr01   3   1   0 wz--n- <5.99g <1.99g
    gr02   2   1   0 wz--n-  3.99g     0
    gr03   2   1   0 wz--n-  3.99g  1.98g

### Часть 5

#### Содержимое /etc/fstab

    # / was on /dev/sda1 during installation
    UUID=e66bdbc0-2427-47ea-8358-023facfe7ff6 /               ext4    errors=remount-ro 0       1
    # swap was on /dev/sda5 during installation
    UUID=b7d501cc-d357-4de1-a3d1-f4eaf2ec41bf none            swap    sw              0       0
    /dev/sr0        /media/cdrom0   udf,iso9660 user,noauto     0       0
    vmshare /mnt/share vboxsf rw,uid=1000,auto 0 0

    UUID="7935c3d5-9e3d-496c-81ec-ebc88c905e30"  /mnt/vol1  ext4  defaults,nofail  0  2
    UUID="d0a43ac7-b5fd-4efb-8a91-4a3f576916fc"  /mnt/vol2  ext4  defaults,nofail  0  2
    UUID="e5b72551-c06b-4884-9a8b-10d668818287"  /mnt/vol3  ext4  defaults,nofail  0  2


#### findmnt после перезагрузки

    TARGET                      SOURCE         FSTYPE   OPTIONS
    .
    .
    .
    ├─/mnt/vol3                 /dev/mapper/gr03-lv_mirror
    │                                          ext4     rw,relatime
    ├─/tmp                      tmpfs          tmpfs    rw,nosuid,nodev,nr_inodes=1048576,inode64
    ├─/mnt/vol1                 /dev/mapper/gr01-lv_linear
    │                                          ext4     rw,relatime
    ├─/mnt/vol2                 /dev/mapper/gr02-lv_stripe
    │                                          ext4     rw,relatime,stripe=32
    .
    .
    .

    Filesystem                  Size  Used Avail Use% Mounted on
    .
    .
    .
    /dev/mapper/gr03-lv_mirror  974M  280K  906M   1% /mnt/vol3
    tmpfs                       987M  8.0K  987M   1% /tmp
    /dev/mapper/gr01-lv_linear  3.9G  796K  3.7G   1% /mnt/vol1
    /dev/mapper/gr02-lv_stripe  3.9G  1.1M  3.7G   1% /mnt/vol2
    .
    .
    .

### Часть 6

#### Сценарий А — последовательность команд

    echo "RAID1 test data" | sudo tee /mnt/vol3/raid_test.txt

    findmnt /mnt/vol3
    journalctl -b | grep gr03
    sudo dmesg | tail -n 50
    sudo pvs
    sudo vgs
    sudo lvs -a -o+devices

    sudo vgchange -ay --activationmode degraded gr03
    sudo mkdir -p /mnt/vol3
    sudo mount /dev/gr03/lv_mirror /mnt/vol3

    sudo fdisk /dev/sdh

    sudo pvcreate /dev/sdh1
    sudo vgextend gr03 /dev/sdh1

    sudo lvconvert --repair gr03/lv_mirror
    sudo vgreduce --removemissing gr03

    sudo pvs
    sudo vgs
    sudo lvs -a -o name,copy_percent,devices

#### Сценарий Б — команды

    while true; do date | sudo tee -a /mnt/vol1/live.txt > /dev/null; sleep 3; done
    tail -f /mnt/vol1/live.txt

    sudo lvcreate -s -L 1G -n snap1 /dev/gr01/lv_linear

    wc -l /mnt/snap/live.txt
    wc -l /mnt/vol1/live.txt
    diff -u /mnt/snap/live.txt /mnt/vol1/live.txt

    sudo umount /mnt/snap
    sudo lvremove /dev/gr01/snap1



#### Результат сравнения файлов

    18 /mnt/snap/live.txt

    186 /mnt/vol1/live.txt

    --- /mnt/snap/live.txt  2026-12-20 13:51:19.537064418 +0300
    +++ /mnt/vol1/live.txt  2026-12-20 13:59:46.670512662 +0300
    @@ -16,3 +16,171 @@
    Sun Dec 20 01:51:13 PM MSK 2026
    Sun Dec 20 01:51:16 PM MSK 2026
    Sun Dec 20 01:51:19 PM MSK 2026
    +Sun Dec 20 01:51:22 PM MSK 2026
    +Sun Dec 20 01:51:25 PM MSK 2026
    +Sun Dec 20 01:51:28 PM MSK 2026
    +Sun Dec 20 01:51:31 PM MSK 2026
    +Sun Dec 20 01:51:34 PM MSK 2026
    .
    .
    .

### Часть 7 - см. папку PASSPORT

## Ответы на вопросы и задания

### 1. Что такое inode? Какие поля он содержит в ext4?

**Inode** — структура файловой системы, которая хранит метаданные файла или каталога. У каждого объекта файловой системы есть свой номер inode.

В ext4 inode содержит:
- тип файла и права доступа;
- UID и GID владельца;
- размер файла;
- временные метки создания, изменения и доступа;
- количество жёстких ссылок;
- указатели на блоки с данными файла;
- дополнительные атрибуты и флаги.

Имя файла хранится не в inode, а в записи каталога, которая связывает имя с номером inode.

### 2. В Части 2 вы определили число блоков. Что такое блок в этом случае и чем он отличается от сектора диска?

**Блок файловой системы** — единица, которой ext4 выделяет место для хранения данных и метаданных. Его размер обычно составляет несколько килобайт.

**Сектор диска** — минимальная адресуемая единица физического или логического устройства хранения. Часто его размер составляет 512 или 4096 байт.

Главное отличие: сектор относится к устройству хранения, а блок — к файловой системе. Один блок файловой системы может состоять из нескольких секторов.

### 3. Как вы увеличили раздел в Части 3? Какие команды использовали? В чём состояла суть выполненных действий и почему порядок действий важен?

- sudo umount /mnt/disk1 - демонтируем диск
- sudo fdisk /dev/sdb - делаем новый раздел
- sudo resize2fs /dev/sdX1 - расширяем файловую систему

### 4. Почему лучше указывать в fstab UUID или имя LVM-тома, а не /dev/sdX? Для чего нужна опция nofail?

Имена `/dev/sdX` могут измениться после перезагрузки или подключения новых дисков. Из-за этого система может попытаться смонтировать не то устройство.

UUID и имена LVM-томов позволяют надёжнее идентифицировать нужную файловую систему.

Опция `nofail` позволяет продолжить загрузку системы, даже если соответствующее устройство отсутствует или его не удалось смонтировать.

### 5. Чем различаются линейный, чередующийся и зеркальный тома? Для каждого укажите, что произойдёт при отказе одного диска.

- **Линейный (linear):** данные последовательно размещаются на физических томах. Общий размер складывается из размеров дисков. При отказе диска можно потерять часть данных или весь том, в зависимости от размещения данных.
- **Чередующийся (striped):** данные распределяются полосами между несколькими дисками. Это может повысить скорость, но отказ любого диска приводит к потере доступности всего тома.
- **Зеркальный (RAID1):** одинаковые данные записываются на два диска. При отказе одного диска данные остаются доступны со второго, но избыточность временно теряется.

### 6. Предположим, вы хотите расширить том lv_stripe из Части 4 ещё одним диском с единственным разделом. Получится ли это? Почему нет и что для этого нужно?

Нет, просто добавить один диск к существующему двухполосному striped-томy нельзя.

Надо будет создать новый stripe том с 3 томами и 3 полосами, или изменить количество полос.

### 7. Почему при расширении тома в Части 4 не потребовалось размонтировать ФС, а при изменении раздела в Части 3 потребовалось (для безопасной работы)?

В Части 4 использовалась команда `lvextend -r`, которая увеличивает логический том LVM и файловую систему ext4. Ext4 поддерживает увеличение размера во время работы и остаётся смонтированной.

В Части 3 изменялась таблица разделов, то есть структура диска, на которой расположена файловая система. Чтобы избежать конфликтов между работающей файловой системой и изменениями раздела, её предварительно размонтировали.

### 8. Вы создали снапшот в 1 ГБ для тома большего объёма, и его хватило. Почему? Что произойдёт, если снапшот заполнится?

Снапшот LVM не копирует весь исходный том. Он сохраняет старые версии блоков, которые изменяются в исходном томе после создания снапшота.

Поэтому размер снапшота зависит от объёма изменений, а не от полного размера исходного тома.

Если область снапшота заполнится, он станет недействительным и перестанет обеспечивать доступ к сохранённому состоянию.

### 9. Отличались ли файлы в снапшоте и в оригинале в Части 6? Почему?

Да, снапшот сохраняет состояние тома на момент своего создания. После этого исходный файл продолжал изменяться, поскольку в него записывались новые строки.

### 10. Почему зеркало (raid1) не заменяет резервное копирование?

Зеркало защищает от отказа одного диска, но не защищает от удаления файлов, ошибок пользователя, повреждения данных программами или вредоносного ПО.

Изменения на одном диске автоматически повторяются на другом. Поэтому для защиты данных необходимы отдельные резервные копии.

### 11. Как ваш скрипт определяет, что в системе нет LVM? Как он поведёт себя без прав root?

Скрипт проверяет наличие утилит LVM (`pvs`, `vgs`, `lvs`) и наличие физических, групповых и логических томов. Если LVM не используется, утилиты отсутствуют или данных нет, в отчёте выводится сообщение «LVM не используется».

Перед сбором данных скрипт проверяет права доступа с помощью функции `check_privileges`. Если он запущен от root, проверка проходит сразу. Если пользователь входит в группу `sudo`, скрипт запрашивает подтверждение прав через `sudo -v` и использует `sudo` для привилегированных команд. Если необходимых прав нет, скрипт завершает работу с сообщением об ошибке.

### 12. Для желающих: чем LVM отличается от программного RAID mdadm? В каких случаях вы выберете каждый из них?

**LVM** предназначен для гибкого управления дисковым пространством. Он позволяет объединять физические тома в группы, создавать логические тома, изменять их размер и создавать снапшоты.

**mdadm** предназначен для создания и управления программными RAID-массивами. Он обеспечивает отказоустойчивость или повышение производительности за счёт объединения нескольких дисков. (striped/mirror)

Можно использовать mdadm для создания зеркала, а потом LVM для управления им.