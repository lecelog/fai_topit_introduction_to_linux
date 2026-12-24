# ЧАСТЬ 1
## пункт 3
lsblk -d -o NAME,SIZE /dev/sdb
NAME SIZE
sdb    2G

логический размер сектора
sudo blockdev --getss /dev/sdb
512

количество секторов
sudo blockdev --getsz /dev/sdb
4194304


sudo blkid /dev/sdb1
/dev/sdb1: UUID="aaef6038-31b1-41d4-b69e-48c2d14cfd34" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="883f2024-ecc2-4482-a5a9-1970c5786f2d"

```df -h```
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

# ЧАСТЬ 2
sudo tune2fs -l /dev/sda1
tune2fs 1.47.2 (1-Jan-2025)
Filesystem volume name:   <none>
Last mounted on:          /
Filesystem UUID:          f1bbdc09-a991-46fa-ad3a-09926cbcf565
# Filesystem magic number:  0xEF53
Filesystem revision #:    1 (dynamic)
Filesystem features:      has_journal ext_attr resize_inode dir_index orphan_file filetype needs_recovery extent 64bit flex_bg metadata_csum_seed sparse_super large_file huge_file dir_nlink extra_isize metadata_csum orphan_present
Filesystem flags:         signed_directory_hash 
Default mount options:    user_xattr acl
# Filesystem state:         clean
Errors behavior:          Continue
Filesystem OS type:       Linux
# Inode count:              618944
# Block count:              2471424
# Reserved block count:     123571
Overhead clusters:        64463
# Free blocks:              2025726
# Free inodes:              575284
First block:              0
Block size:               4096
Fragment size:            4096
Group descriptor size:    64
Reserved GDT blocks:      1024
Blocks per group:         32768
Fragments per group:      32768
Inodes per group:         8144
Inode blocks per group:   509
Flex block group size:    16
Filesystem created:       Fri Sep 11 22:57:21 2026
Last mount time:          Tue Dec 15 22:21:43 2026
# Last write time:          Tue Dec 15 22:21:40 2026
# Mount count:              38
Maximum mount count:      -1
Last checked:             Fri Sep 11 22:57:21 2026
Check interval:           0 (<none>)
Lifetime writes:          4671 MB
Reserved blocks uid:      0 (user root)
Reserved blocks gid:      0 (group root)
First inode:              11
Inode size:               256
Required extra isize:     32
Desired extra isize:      32
Journal inode:            8
Default directory hash:   half_md4
Directory Hash Seed:      a806c069-762f-4d9c-902f-76c3c1d23480
Journal backup:           inode blocks
Checksum type:            crc32c
Checksum:                 0x0e212286
Checksum seed:            0x221297e4
Orphan file inode:        12

df -h /
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       9.2G  1.5G  7.3G  17% /

def -i /
Filesystem     Inodes IUsed  IFree IUse% Mounted on
/dev/sda1      618944 43687 575257    8% /

# до:
Block count:              262144
Reserved block count:     13107
# после:
Block count:              262144
Reserved block count:     2621

# ЧАСТЬ 3
# до
```sudo fdisk -l /dev/sdb```
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: AA4C6ACB-0DEC-45E7-B7B2-01CC8E50B78F

Device     Start     End Sectors Size Type
/dev/sdb1   2048 2099199 2097152   1G Linux filesystem

```df -hT /mnt/disk1```
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  974M  284K  947M   1% /mnt/disk1

# после
```sudo fdisk -l /dev/sdb```
Disk /dev/sdb: 2 GiB, 2147483648 bytes, 4194304 sectors
Disk model: VBOX HARDDISK   
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: AA4C6ACB-0DEC-45E7-B7B2-01CC8E50B78F

Device     Start     End Sectors Size Type
/dev/sdb1   2048 4192255 4190208   2G Linux filesystem

```df -hT /mnt/disk1```
Filesystem     Type  Size  Used Avail Use% Mounted on
/dev/sdb1      ext4  974M  284K  947M   1% /mnt/disk1

```sudo resize2fs /dev/sdb1```

# ЧАСТЬ 5
/dev/gr01/lv_linear: UUID="11fd6b47-72b9-4467-bca2-00c0882ce263" BLOCK_SIZE="4096" TYPE="ext4"
/dev/gr02/lv_stripe: UUID="f7f0ee6b-48c0-448a-a8b3-dfdf4b189216" BLOCK_SIZE="4096" TYPE="ext4"
/dev/gr03/lv_mirror: UUID="c3a7a8af-bcc5-40de-b37e-ae998b6174c2" BLOCK_SIZE="4096" TYPE="ext4"
