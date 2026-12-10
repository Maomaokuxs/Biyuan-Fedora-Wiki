# Btrfs文件系统之间交换子卷

> 适用：[Fedora](../02-基础知识/术语表.md#发行版与版本) 45（KDE） · 最后验证：2026-12-10 · 状态：待验证
>
> 说明：在 tty 下用 root 账户备份与交换 Btrfs 子卷的方法；替换根分区有风险，坏了建议用 snapper 回滚或重装。

## 0.登录 root 账户

```bash
# 1.开机后，不要登陆普通用户进入tty
ctrl + alt + F2 ～ F6
# 如果不计划替换 home 目录可以直接登陆图形化界面使用普通用户

# 2.输入用户名root和密码登录root账户
```

## 1.创建挂载点

```bash
mkdir /mnt/old
mkdir /mnt/new
```

## 2.卸载 home

```bash
umount /home
```

## 3.挂载分区

```bash
mount /dev/nvme0n1p3 /mnt/old/
mount /dev/nvme0n1p4 /mnt/new/
```

## 4.创建只读子卷

```bash
sudo btrfs subvolume snapshot -r /mnt/old/snapper_rw /mnt/old/snapper
```

## 5.发送与接收子卷

```bash
# 1.本地发送
sudo btrfs send /mnt/old/snapper/ | sudo btrfs receive /mnt/new/

# 2.局域网发送

# 2.1 临时启用 SSH 服务
sudo systemctl start sshd

# 2.2 确定接收端的局域网 IP
ip a 

# 例如：
inet 192.168.5.7/24 brd 192.168.5.255 scope global noprefixroute eno1
IP 就是 192.168.5.7

# 2.4 测试连接
# 在发送端测试
ssh biyuan@192.168.5.7

# 2.5 在接收端解决权限问题
  # 方式一：更改文件夹权限
sudo chown biyuan:biyuan /mnt/new

  # 方式二：临时配置 sudoers
  # 编辑配置文件（修改前建议备份）
visudo

  # 取消下面一行的注释
  %wheel ALL=(ALL)       NOPASSWD: ALL
  # 保存并退出
  # 发送完成后可以重新加上注释

# 3. 通过 SSH 管道发送
sudo btrfs send /mnt/old/snapper | ssh biyuan@192.168.5.7 "sudo btrfs receive /mnt/new/"
# 发送完成后输出：BTRFS_IOC_SEND returned 0
```

## 6.替换 /home 下的子卷

```bash
# 1.备份当前的 home 子卷
mv /mnt/new/@home/ /mnt/new/@home_backup

# 2. 基于旧子卷创建一个可读写的子卷
btrfs subvolume snapshot /mnt/new/snapper/ /mnt/new/@home
```

## 7.尝试挂载并检查当前的挂载情况

```bash
# 1.尝试挂载
sudo systemctl daemon-reload
mount -a

# 2.检查挂载情况
df -h
```

## 8.登出 root 账户，登录普通账户

```bash
# 1.卸载分区
umount -R /mnt

# 2.登出 root 账户 
exit

# 3.输入用户名和密码登录普通账户
```

## 9.重启

```bash
reboot
```
