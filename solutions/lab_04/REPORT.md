# ПРАКТИЧЕСКАЯ РАБОТА №4

**Дисциплина:** «Введение в OC Linux»
**Тема:** Подсистема хранения Linux: диски, файловые системы, LVM

**Выполнила:** Гейко Валерия Игоревна
**Проверил:** Береснев Артем Дмитриевич

**Дата**: 16.12.2026
**Санкт-Петербург 2026**

---
# Артефакты

## Часть 1

Вывод `lsblk -d -o NAME,SIZE /dev/sdb`:
```bash
NAME SIZE
sdb    2G
```
Логический размер сектора (`sudo blockdev --getss /dev/sdb`)
```bash
512
```

Количество секторов (`sudo blockdev --getsz /dev/sdb`)
```bash
4194304
```

Вывод `df -h`:
```bash
Filesystem      Size  Used Avail Use% Mounted on
udev            960M     0  960M   0% /dev
tmpfs           198M  568K  197M   1% /run
/dev/sda1       9.2G  1.5G  7.3G  17% /
tmpfs           987M     0  987M   0% /dev/shm
tmpfs           5.0M     0  5.0M   0% /run/lock
tmpfs           1.0M     0  1.0M   0% /run/credentials/systemd-journald.service
tmpfs           987M     0  987M   0% /tmp
tmpfs           1.0M     0  1.0M   0% /run/credentials/getty@tty1.service
tmpfs           198M  8.0K  198M   1% /run/user/1000
/dev/sdb1       974M  284K  906M   1% /mnt/disk1
```

## Часть 2

Вывод `sudo tune2fs -l /dev/sda1`
```bash
Filesystem magic number:  0xEF53
Filesystem state:         clean
Inode count:              618944
Block count:              2471424
Reserved block count:     123571
Free blocks:              2025726
Free inodes:              575284
Last write time:          Tue Dec 15 22:21:40 2026
Mount count:              38
```

Вывод `df -h /`:
```bash
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       9.2G  1.5G  7.3G  17% /
```

Вывод `def -i /`:
```bash
Filesystem     Inodes IUsed  IFree IUse% Mounted on
/dev/sda1      618944 43687 575257    8% /
```

## ЧАСТЬ 3

### До:
`sudo fdisk -l /dev/sdb`
```bash
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: AA4C6ACB-0DEC-45E7-B7B2-01CC8E50B78F

Device     Start     End Sectors Size Type
/dev/sdb1   2048 2099199 2097152   1G Linux filesystem
```

`df -hT /mnt/disk1`
```bash
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  974M  284K  947M   1% /mnt/disk1
```

### После:
`sudo fdisk -l /dev/sdb`
```bash
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: AA4C6ACB-0DEC-45E7-B7B2-01CC8E50B78F

Device     Start     End Sectors Size Type
/dev/sdb1   2048 4192255 4190208   2G Linux filesystem
```

`df -hT /mnt/disk1`
```bash
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  974M  284K  947M   1% /mnt/disk1
```

Команда: `sudo resize2fs /dev/sdb1`

## ЧАСТЬ 4
`lsblk`
```bash
NAME                         SIZE TYPE FSTYPE      MOUNTPOINT
sda                           10G disk             
├─sda1                       9.4G part ext4        /
├─sda2                         1K part             
└─sda5                       583M part swap        [SWAP]
sdb                            2G disk             
└─sdb1                         2G part LVM2_member 
  └─gr01-lv_linear             3G lvm  ext4        /mnt/vol1
sdc                            2G disk             
└─sdc1                         2G part LVM2_member 
  └─gr01-lv_linear             3G lvm  ext4        /mnt/vol1
sdd                            2G disk             
└─sdd1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sde                            2G disk             
└─sde1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sdf                            2G disk             
└─sdf1                         2G part ext4        
sdg                            2G disk             
└─sdg1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_0     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_0    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdh                            2G disk             
└─sdh1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_1     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_1    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdi                            2G disk             
└─sdi1                         2G part LVM2_member 
sr0                         1024M rom       
```       
### gr01 / lv_linear
```bash
  VG   #PV #LV #SN Attr   VSize VFree   
  gr01   2   1   0 wz--n- 3.99g 1016.00m
  gr02   2   1   0 wz--n- 3.99g       0 
  gr03   2   1   0 wz--n- 3.99g    1.98g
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
  VG UUID               OJcf9n-LkIr-4C8R-TrWu-KGaE-uO37-KzWQ5a
   
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3.00g                                                    
  lv_stripe gr02 -wi-ao---- 3.99g                                                    
  lv_mirror gr03 rwi-aor--- 1.00g                                    100.00          
  --- Logical volume ---
  LV Path                /dev/gr01/lv_linear
  LV Name                lv_linear
  VG Name                gr01
  LV UUID                3NNNc9-CUtz-rWfz-m9rq-jn4G-38C3-lh4ZDQ
  LV Write Access        read/write
  LV Creation host, time deb, 2026-12-16 00:46:58 +0300
  LV Status              available
  # open                 1
  LV Size                3.00 GiB
  Current LE             768
  Segments               2
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     256
  Block device           254:0
   
Filesystem                 Type  Size  Used Avail Use% Mounted on
/dev/mapper/gr01-lv_linear ext4  2.9G  792K  2.8G   1% /mnt/vol1
```
### gr02 / lv_stripe
```bash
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
  VG UUID               hVsN2I-N76l-afIJ-VQGt-nkZR-bGQ3-nY2Fl5
   
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3.00g                                                    
  lv_stripe gr02 -wi-ao---- 3.99g                                                    
  lv_mirror gr03 rwi-aor--- 1.00g                                    100.00          
  --- Logical volume ---
  LV Path                /dev/gr02/lv_stripe
  LV Name                lv_stripe
  VG Name                gr02
  LV UUID                L71Qc8-QZKq-8Z0R-r3of-OXy9-8mNv-WBQf4O
  LV Write Access        read/write
  LV Creation host, time deb, 2026-12-16 00:56:20 +0300
  LV Status              available
  # open                 1
  LV Size                3.99 GiB
  Current LE             1022
  Segments               1
  Allocation             inherit
  Read ahead sectors     auto
  - currently set to     512
  Block device           254:1
   
Filesystem                 Type  Size  Used Avail Use% Mounted on
/dev/mapper/gr02-lv_stripe ext4  3.9G  1.1M  3.7G   1% /mnt/vol2
```
### gr03 / lv_mirror
```bash
  VG   #PV #LV #SN Attr   VSize VFree   
  gr01   2   1   0 wz--n- 3.99g 1016.00m
  gr02   2   1   0 wz--n- 3.99g       0 
  gr03   2   1   0 wz--n- 3.99g    1.98g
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
  VG UUID               0c2z42-4Nbd-50hM-DtN6-QBZq-UfmA-mS0LbJ
   
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3.00g                                                    
  lv_stripe gr02 -wi-ao---- 3.99g                                                    
  lv_mirror gr03 rwi-aor--- 1.00g                                    100.00          
  --- Logical volume ---
  LV Path                /dev/gr03/lv_mirror
  LV Name                lv_mirror
  VG Name                gr03
  LV UUID                Ndi7hJ-3xhN-rjHU-tfRk-VQLY-BmDF-ZIVTJG
  LV Write Access        read/write
  LV Creation host, time deb, 2026-12-16 01:01:09 +0300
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
   
Filesystem                 Type  Size  Used Avail Use% Mounted on
/dev/mapper/gr03-lv_mirror ext4  974M  280K  906M   1% /mnt/vol3
```



### ДО
`lsblk`
```bash
NAME                         SIZE TYPE FSTYPE      MOUNTPOINT
sda                           10G disk             
├─sda1                       9.4G part ext4        /
├─sda2                         1K part             
└─sda5                       583M part swap        [SWAP]
sdb                            2G disk             
└─sdb1                         2G part LVM2_member 
  └─gr01-lv_linear             3G lvm  ext4        /mnt/vol1
sdc                            2G disk             
└─sdc1                         2G part LVM2_member 
  └─gr01-lv_linear             3G lvm  ext4        /mnt/vol1
sdd                            2G disk             
└─sdd1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sde                            2G disk             
└─sde1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sdf                            2G disk             
└─sdf1                         2G part ext4        
sdg                            2G disk             
└─sdg1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_0     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_0    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdh                            2G disk             
└─sdh1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_1     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_1    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdi                            2G disk             
└─sdi1                         2G part LVM2_member 
sr0                         1024M rom  
```            
`lvs`
```bash
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 3.00g                                                    
  lv_stripe gr02 -wi-ao---- 3.99g                                                    
  lv_mirror gr03 rwi-aor--- 1.00g                                    100.00          
```
`df -h`
```bash
Filesystem                  Size  Used Avail Use% Mounted on
/dev/mapper/gr01-lv_linear  2.9G  792K  2.8G   1% /mnt/vol1
```

### ПОСЛЕ
`lsblk`
```bash
NAME                         SIZE TYPE FSTYPE      MOUNTPOINT
sda                           10G disk             
├─sda1                       9.4G part ext4        /
├─sda2                         1K part             
└─sda5                       583M part swap        [SWAP]
sdb                            2G disk             
└─sdb1                         2G part LVM2_member 
  └─gr01-lv_linear             4G lvm  ext4        /mnt/vol1
sdc                            2G disk             
└─sdc1                         2G part LVM2_member 
  └─gr01-lv_linear             4G lvm  ext4        /mnt/vol1
sdd                            2G disk             
└─sdd1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sde                            2G disk             
└─sde1                         2G part LVM2_member 
  └─gr02-lv_stripe             4G lvm  ext4        /mnt/vol2
sdf                            2G disk             
└─sdf1                         2G part ext4        
sdg                            2G disk             
└─sdg1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_0     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_0    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdh                            2G disk             
└─sdh1                         2G part LVM2_member 
  ├─gr03-lv_mirror_rmeta_1     4M lvm              
  │ └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
  └─gr03-lv_mirror_rimage_1    1G lvm              
    └─gr03-lv_mirror           1G lvm  ext4        /mnt/vol3
sdi                            2G disk             
└─sdi1                         2G part LVM2_member 
  └─gr01-lv_linear             4G lvm  ext4        /mnt/vol1
sr0                         1024M rom              
```
`lvs`
```bash
  LV        VG   Attr       LSize Pool Origin Data%  Meta%  Move Log Cpy%Sync Convert
  lv_linear gr01 -wi-ao---- 4.00g                                                    
  lv_stripe gr02 -wi-ao---- 3.99g                                                    
  lv_mirror gr03 rwi-aor--- 1.00g                                    100.00          
```
`df -h`
```bash
Filesystem                  Size  Used Avail Use% Mounted on
/dev/mapper/gr01-lv_linear  3.9G  792K  3.7G   1% /mnt/vol1
```

## ЧАСТЬ 5

Текст `/etc/fstab`:

```bash
# <file system> <mount point>   <type>  <options>       <dump>  <pass>
UUID=f1bbdc09-a991-46fa-ad3a-09926cbcf565 /               ext4    errors=remount-ro 0       1
# swap was on /dev/sda5 during installation

UUID=d6cd930b-6abd-44fe-8371-c97553ce09cc none            swap    sw              0       0
/dev/sr0        /media/cdrom0   udf,iso9660 user,noauto     0       0
UUID=11fd6b47-72b9-4467-bca2-00c0882ce263 /mnt/vol1 ext4 defaults,nofail 0 2
UUID=f7f0ee6b-48c0-448a-a8b3-dfdf4b189216 /mnt/vol2 ext4 defaults,nofail 0 2
UUID=c3a7a8af-bcc5-40de-b37e-ae998b6174c2 /mnt/vol3 ext4 defaults,nofail 0 2
```
Вывод `findmnt`:
```bash
TARGET    SOURCE                     FSTYPE OPTIONS
/mnt/vol1 /dev/mapper/gr01-lv_linear ext4   rw,relatime
/mnt/vol2 /dev/mapper/gr02-lv_stripe ext4   rw,relatime,stripe=32
/mnt/vol3 /dev/mapper/gr03-lv_mirror ext4   rw,relatime
```


## ЧАСТЬ 6
Последовательность команд сценария A:
```bash
sudo touch /mnt/vol3/test.txt
sudo nano /mnt/vol3/test.txt
sudo lvs -a -o name,devices,copy_percent
sudo pvs
sudo vgs
sudo lvs -a -o+devices
sudo journalctl -b | grep gr03
sudo dmesg | grep -iE 'lvm|gr03|raid|dm-|sdh|sdg|error|fail'
sudo vgchange -ay --activationmode degraded gr03
sudo mount /dev/gr03/lv_mirror /mnt/vol3
cat /mnt/vol3/test.txt
sudo fdisk /dev/sdh
sudo pvcreate /dev/sdh1
sudo vgextend gr03 /dev/sdh1
sudo lvconvert --repair gr03/lv_mirror
sudo vgreduce --removemissing gr03
sudo vgs
sudo lvs -a -o name,copy_percent,devices
```
Последовательность команд сценария B:
```bash
while true; do date >> /mnt/vol1/live.txt; sleep 3; done
tail -n 5 /mnt/vol1/live.txt
sudo vgs gr01
sudo lvcreate -s -n snap1 -L 1G /dev/gr01/lv_linear
sudo mkdir -p /mnt/snap
sudo mount -o ro /dev/gr01/snap1 /mnt/snap
mount | grep snap
wc -l /mnt/snap/live.txt /mnt/vol1/live.txt
diff /mnt/snap/live.txt /mnt/vol1/live.txt | head -20
sudo umount /mnt/snap
sudo lvremove /dev/gr01/snap1
```
Сравнение файлов:
```bash
  18 /mnt/snap/live.txt
  64 /mnt/vol1/live.txt
  64 total
```

## ЧАСТЬ 7
[script_passport_v4.sh](scripts/script_passport_v4.sh)

inventory.txt:
```bash
======================================
Kernel
======================================
  name: Linux
  release: 6.12.107+deb13-amd64
  architecture: x86_64
======================================
OS
======================================
  name: Debian GNU/Linux
  version: 13 (trixie)
======================================
Procesor
======================================
  name: Intel(R) Core(TM) i7-8565U CPU @ 1.80GHz
  mhz: 1991.997
  cores: 2
  L1d cache:                               64 KiB (2 instances)
  L1i cache:                               64 KiB (2 instances)
  L2 cache:                                512 KiB (2 instances)
  L3 cache:                                16 MiB (2 instances)
======================================
Memory
======================================
  total size: 2021016 kB
======================================
Motherboard
======================================
  motherboard: VirtualBox
  BIOS version: VirtualBox
  BIOS release date: 12/01/2006
======================================
PCI Devices
======================================
  00:00.0 Host bridge: Intel Corporation 440FX - 82441FX PMC [Natoma] (rev 02)
  00:01.0 ISA bridge: Intel Corporation 82371SB PIIX3 ISA [Natoma/Triton II]
  00:01.1 IDE interface: Intel Corporation 82371AB/EB/MB PIIX4 IDE (rev 01)
  00:02.0 VGA compatible controller: VMware SVGA II Adapter
  00:03.0 Ethernet controller: Intel Corporation 82540EM Gigabit Ethernet Controller (rev 02)
  00:04.0 System peripheral: InnoTek Systemberatung GmbH VirtualBox Guest Service
  00:05.0 Multimedia audio controller: Intel Corporation 82801AA AC'97 Audio Controller (rev 01)
  00:06.0 USB controller: Apple Inc. KeyLargo/Intrepid USB
  00:07.0 Bridge: Intel Corporation 82371AB/EB/MB PIIX4 ACPI (rev 08)
  00:0b.0 USB controller: Intel Corporation 82801FB/FBM/FR/FW/FRW (ICH6 Family) USB2 EHCI Controller
  00:0d.0 SATA controller: Intel Corporation 82801HM/HEM (ICH8M/ICH8M-E) SATA Controller [AHCI mode] (rev 02)
======================================
Users
======================================
  Name: root
  UID: 0
  Groups: root
  Last login: pts/1 Wed Nov 18 12:40:02 +0300 2026
  Password changed: Nov 25, 2026
  
  Name: nobody
  UID: 65534
  Groups: nogroup
  Last login: **Never logged in**
  Password changed: Sep 11, 2026
  
  Name: lecel
  UID: 1000
  Groups: lecel cdrom floppy sudo audio dip video plugdev users netdev bluetooth
  Last login: ssh Wed Dec 16 03:32:12 +0300 2026
  Password changed: Sep 11, 2026
  
  Name: gvi-1
  UID: 1001
  Groups: gvi-1 sudo users
  Last login: pts/0 Wed Nov 18 12:37:53 +0300 2026
  Password changed: Nov 11, 2026
  
  Name: u1
  UID: 1002
  Groups: u1 project task3-3_admin
  Last login: **Never logged in**
  Password changed: Nov 11, 2026
  
  Name: u2
  UID: 1003
  Groups: u2 project
  Last login: **Never logged in**
  Password changed: Nov 25, 2026
  
  Name: u3
  UID: 1004
  Groups: u3 project
  Last login: **Never logged in**
  Password changed: Nov 11, 2026
  
  Name: u4
  UID: 1005
  Groups: u4 task3-3_group
  Last login: **Never logged in**
  Password changed: Nov 11, 2026
  
  Name: u5
  UID: 1006
  Groups: u5 task3-3_group
  Last login: **Never logged in**
  Password changed: Nov 11, 2026
  
======================================
SSHD parameters
======================================
  permitrootlogin: no (default)
  port: 2079 (custom)
  logingracetime: 30 (default)
  maxauthtries: 2 (default)
  passwordauthentication: no (default)
  pubkeyauthentication: yes (default)
======================================
Top 5 processes by memory
======================================
      PID    PPID USER     %MEM COMMAND
     1803    1735 lecel     7.2 node
     1735    1731 lecel     4.8 node
     1767    1735 lecel     3.6 node
     1830    1735 lecel     3.0 node
     1822    1803 lecel     2.8 node
======================================
Suspicious accounts
======================================
  None
======================================
SUID files
======================================
  /usr/bin/chfn
  /usr/bin/sudo
  /usr/bin/newgrp
  /usr/bin/umount
  /usr/bin/mount
  /usr/bin/gpasswd
  /usr/bin/su
  /usr/bin/chsh
  /usr/bin/passwd
======================================
Disks
======================================
  NAME | SIZE | SECTOR_SIZE | SECTOR_COUNT | MODEL
  sda        | 10G        | 512         | 20971520     | VBOX HARDDISK
  sdb        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdc        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdd        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sde        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdf        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdg        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdh        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sdi        | 2G         | 512         | 4194304      | VBOX HARDDISK
  sr0        | 1024M      | —         | —          | VBOX CD-ROM
======================================
Partitions
======================================
  NAME | PARENT_DISK | SIZE | PART_TYPE | PARTUUID
  sda        | 10G         | dos        | —       | —
  sdb        | 2G          | gpt        | —       | —
  sdc        | 2G          | gpt        | —       | —
  sdd        | 2G          | gpt        | —       | —
  sde        | 2G          | gpt        | —       | —
  sdf        | 2G          | gpt        | —       | —
  sdg        | 2G          | gpt        | —       | —
  sdh        | 2G          | gpt        | —       | —
  sdi        | 2G          | gpt        | —       | —
  sr0        | 1024M       |            | —       | —
======================================
File Systems
======================================
  DEVICE | FSTYPE | UUID | LABEL | SIZE | USED | USE%
  /dev/sda     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdb     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdc     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdd     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sde     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdf     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdg     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdh     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sdi     | —      | —                                  | —        | 958M   | 0      | 958M
  /dev/sr0     | —      | —                                  | —        | 958M   | 0      | 958M
======================================
Mount Points
======================================
  SOURCE | MOUNT_POINT | TYPE | OPTIONS | STATUS
  /dev/sda1                 | /                         | ext4       | rw,relatime,errors=remount-ro | not in fstab
  /dev/mapper/gr02-lv_stripe | /mnt/vol2                 | ext4       | rw,relatime,stripe=32     | not in fstab
  /dev/mapper/gr01-lv_linear | /mnt/vol1                 | ext4       | rw,relatime               | not in fstab
  /dev/mapper/gr03-lv_mirror | /mnt/vol3                 | ext4       | rw,relatime               | not in fstab
  UUID=f1bbdc09-a991-46fa-ad3a-09926cbcf565 | /                         | ext4       | errors=remount-ro         | NOT MOUNTED
  UUID=d6cd930b-6abd-44fe-8371-c97553ce09cc | none                      | swap       | sw                        | NOT MOUNTED
  /dev/sr0                  | /media/cdrom0             | udf,iso9660 | user,noauto               | NOT MOUNTED
  UUID=11fd6b47-72b9-4467-bca2-00c0882ce263 | /mnt/vol1                 | ext4       | defaults,nofail           | NOT MOUNTED
  UUID=f7f0ee6b-48c0-448a-a8b3-dfdf4b189216 | /mnt/vol2                 | ext4       | defaults,nofail           | NOT MOUNTED
  UUID=c3a7a8af-bcc5-40de-b37e-ae998b6174c2 | /mnt/vol3                 | ext4       | defaults,nofail           | NOT MOUNTED
======================================
LVM
======================================
  --- Physical Volumes (PV) ---
    PV | VG | PSize | PFree
    /dev/sdc1 | gr01 | <2.00g | 0 
    /dev/sdd1 | gr01 | <2.00g | 0 
    /dev/sde1 | gr02 | <2.00g | 0 
    /dev/sdf1 | gr02 | <2.00g | 0 
    /dev/sdg1 | gr03 | <2.00g | 1016.00m
    /dev/sdh1 | gr03 | <2.00g | 1016.00m
    /dev/sdi1 | gr01 | <2.00g | <1.99g
  --- Volume Groups (VG) ---
    VG | #PV | #LV | VSize | VFree
    gr01 | 3 | 1 | <5.99g | <1.99g
    gr02 | 2 | 1 | 3.99g | 0 
    gr03 | 2 | 1 | 3.99g | 1.98g
  --- Logical Volumes (LV) ---
    LV | VG | LSize | Attr
    lv_linear | gr01 | 4.00g | -wi-ao----
    lv_stripe | gr02 | 3.99g | -wi-ao----
    lv_mirror | gr03 | 1.00g | rwi-aor---
  --- Logical Volumes with Devices ---
    LV | VG | Attr | Devices
    lv_linear | gr01 | -wi-ao---- | /dev/sdc1(0)
    lv_linear | gr01 | -wi-ao---- | /dev/sdd1(0)
    lv_linear | gr01 | -wi-ao---- | /dev/sdi1(0)
    lv_stripe | gr02 | -wi-ao---- | /dev/sde1(0),/dev/sdf1(0)
    lv_mirror | gr03 | rwi-aor--- | lv_mirror_rimage_0(0),lv_mirror_rimage_1(0)
    [lv_mirror_rimage_0] | gr03 | iwi-aor--- | /dev/sdg1(1)
    [lv_mirror_rimage_1] | gr03 | iwi-aor--- | /dev/sdh1(1)
    [lv_mirror_rmeta_0] | gr03 | ewi-aor--- | /dev/sdg1(0)
    [lv_mirror_rmeta_1] | gr03 | ewi-aor--- | /dev/sdh1(0)

```
Содержимое лога:
```bash
25.11.2026 23:45:28 (МСК) | v3
16.12.2026 03:32:30 (МСК) | v4
```

##  Вопросы и задания


**1. Что такое inode? Какие поля он содержит в ext4?**

  inode - индексный дескриптор, который хранит метаданные о файле. В ext4 он содержит размер файла, права доступа, UID и GID, временные метки, ссылки на блоки данных.

**2. В Части 2 вы определили число блоков. Что такое блок в этом случае и чем он отличается от сектора диска?**

  Сектор - устройство, минимальная адресуемая единица устройства, а блок - абстракция ФС, состоящая из нескольких секторов.

**3. Как вы увеличили раздел в Части 3? Какие команды использовали? В чём состояла суть выполненных действий и почему порядок действий важен?**

  Через fdisk. Удалила раздел (d), создала заново (n), записала (w). Затем расширила ФС (resize2fs). Порядок важен: сначала увеличивается раздел, затем ядро перечитывает таблицу, и только потом ФС. Иначе resize2fs не увидит нового размера раздела.

**4. Почему лучше указывать в fstab UUID или имя LVM-тома, а не /dev/sdX? Для чего нужна опция nofail?**

  Имя /dev/sdX может измениться при перезагрузке или добавлении нового диска. UUID и имена LVM-томов уникальны и постоянны. nofail нужен, чтобы система продолжила загрузку, даже если этот диск отключён или повреждён.
  
**5. Чем различаются линейный, чередующийся и зеркальный тома? Для каждого укажите, что произойдёт при отказе одного диска.**
  - линейный - экстенты подряд. Сначала первый диск, затем второй. При отказе любого диска часть данных (или том) становится недоступна.

  - чередующийся - данные чередуются на нескольких дисках. При отказе любого диска разрушается весь том.

  - зеркальный - каждый блок на двух дисках. При отказе одного диска том остаётся доступен в degraded-режиме, данные читаются.

**6. Предположим, вы хотите расширить том lv_stripe из Части 4 ещё одним диском с единственным разделом. Получится ли это? Почему нет и что для этого нужно?**

  Нет. Для striped-тома число PV должно быть кратно числу полос (-i). Если полос 2, нужно добавить два PV

**7. Почему при расширении тома в Части 4 не потребовалось размонтировать ФС, а при изменении раздела в Части 3 потребовалось (для безопасной работы)?**

  Увеличивать том LVM и ФС можно на лету, т.к. мы просто добавляем новые блоки в конец, не трогая существующую структуру. А изменение таблицы разделов требует размонтирования, чтобы ядро и файловая система не пытались обратиться к диску в момент изменения его границ, иначе это приведёт к повреждению данных.

**8. Вы создали снапшот в 1 ГБ для тома большего объёма, и его хватило. Почему? Что произойдёт, если снапшот заполнится?**

  Снапшот LVM хранит только блоки, изменённые после его создания, а не полную копию. Если область изменений заполнится, снапшот станет непригодным и данные в нем будут утеряны.

**9. Отличались ли файлы в снапшоте и в оригинале в Части 6? Почему?**

  Да, отличались. Файл в снапшоте остался в том состоянии, в котором он был в момент создания снимка. А файл в оригинальном томе продолжил изменяться и дополняться новыми строками, т.к. скрипт продолжал работать.

**10. Почему зеркало (raid1) не заменяет резервное копирование?**

  Зеркало защищает только от отказа диска. Удаление файла, вирус или некорректное изменение отражаются на обеих копиях.

**11. Как ваш скрипт определяет, что в системе нет LVM? Как он поведёт себя без прав root?**

  Скрипт проверяет наличие утилит pvs, vgs, lvs через command -v. Если утилиты есть, он считает количество физических томов (pvs --noheadings | wc -l). Если их 0, он также выводит "LVM не используется". Без прав root скрипт завершается мгновенно в самом начале функцией check_privileges с ошибкой "Access denied".

**12. Для желающих: чем LVM отличается от программного RAID mdadm? В каких случаях вы выберете каждый из них?**

  LVM позволяет изменять размер на лету, снапшоты, тонкие тома, пулы. RAID-возможности есть, но ограничены. mdadm - программный RAID (0/1/5/6/10) с акцентом на избыточность и производительность. LVM выбирают для гибкости и снапшотов, mdadm - для классического RAID и загрузочных массивов. Их часто комбинируют