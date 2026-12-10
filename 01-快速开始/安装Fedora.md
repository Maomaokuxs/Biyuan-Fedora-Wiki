# 安装 Fedora

> 适用：[Fedora](../02-基础知识/术语表.md#发行版与版本) 45（KDE） · 最后验证：2026-12-09 · 状态：待验证
>
> 说明：这篇讲怎么用 U 盘装 Fedora 45 KDE 版，跟着走就行，装完接着看配置Fedora。

## 前置条件

- 一个 8G 以上的 U 盘，制作启动盘会格式化，先把里面的东西备份好
- Fedora 45 KDE 的镜像，从[官网](https://fedoraproject.org/zh-Hans/kde/)下载，
  点 Fedora [KDE Plasma](../02-基础知识/术语表.md#桌面与显示) Desktop 那个
- 一台能进 BIOS 的电脑

## 步骤

### 1. 制作启动 U 盘

我建议用 [Ventoy](https://www.ventoy.net/cn/)。
如果是在 Windows 上用，去官网下载 .exe 后缀的文件安装。
装好把 U 盘插上，打开图形界面，用默认配置选上你的 U 盘。
注意这会格式化 U 盘，先把里面的重要数据备份好。
然后把下载好的 Fedora 镜像直接复制进 U 盘。
重启电脑，进 BIOS 把首个启动项设为 U 盘。
建议在 Windows 里关掉快速启动，管理员 PowerShell 里跑 `powercfg /h off` 就行。
用 Ventoy 的话还要在 BIOS 里关掉[安全启动](../02-基础知识/术语表.md#启动与安全)。
用 Media Writer 的话安全启动不用关，Fedora 的启动文件是签过名的。
进图形界面后选 Fedora 镜像文件就能引导启动了。

官方也提供镜像烧录工具，用法看官方文档：

[Fedora Media Writer][fmw]

### 2. 进入安装器

通常桌面上只有一个安装器图标，双击启动。

### 3. 欢迎

选择简体中文，键盘选择英语（美国）。

### 4. 日期和时间

默认即可，一般用时间服务器自动设置日期与时间。
要关注的是时区，安装时选择 Asia/Shanghai。
上面时间和日期不对也没关系，装好系统后会自动同步。

### 5. 安装方案

目标位置选择需要用到的磁盘，不需要用的不要勾选。
如果要 Windows 和 Linux 双系统，我建议一块磁盘装一个系统。
当然 ntfs 格式的分区 Linux 也可以挂载，可读也可写，
但不建议在当前系统上管理对方的分区，免得惹麻烦。

双系统装在同一块盘上，先在 Windows 里做三件事：

- 备份 BitLocker 恢复密钥：新笔记本的 Windows 11 默认就开了设备加密。
  管理员 PowerShell 里跑 `manage-bde -status C:` 看 C 盘是不是加密的，
  是的话再跑 `manage-bde -protectors -get C: -Type RecoveryPassword`，
  把打出来的 48 位密钥存到这台机器以外（密码管理器、纸、微软账号都行），
  别只留在要解锁的这块盘上。
- 关快速启动（第 1 步已写）。
- 在磁盘管理（diskmgmt.msc）里右键 C 盘选压缩卷，
  空出未分配空间给 Fedora，至少 40G，Windows 那边也要留够更新的空间。
  压缩不用先停 BitLocker。

安装方式按情况选：

- 与其他操作系统共享磁盘：装到空出来的未分配空间里，
  原有分区一个不动。安装器检测到 Windows 会默认选这项，
  双系统就选这个。
- 使用整个磁盘，除非整块磁盘都是空的，
  或者整块磁盘上的文件都不再需要了，否则我强烈不建议用这种方式。
- 挂载点配置，是最灵活的方案，和右上角菜单里的存储编辑器搭配最好。
  前提是知道 Linux 需要哪些分区，再者一定要分清哪些是需要的分区。
  在存储编辑器上任何操作都是立刻进行的，没有反悔的余地。
  建议略读一下[Linux的文件系统](../02-基础知识/Linux的文件系统.md)，
  在这一节中我推荐了两种分区方案。

双系统可以在这一步勾上“加密我的数据”，给 Fedora 也设个密码，
Windows 是加密的，旁边这份也别裸着。
如果安装器提示 /boot/efi 小于 500 MiB，点下一步继续就行，
Fedora 复用 Windows 的 EFI 分区，只占 20M 左右。

### 6. 存储配置

如果第 5 步选的是挂载点配置，在这里按建好的分区挂载。
选整个磁盘的话安装器自动分，不用管这一步。

### 7. 创建账户

全名和用户名默认设置一致，有需求自行更改，密码自行设置。
下面启动 root 账户建议开启，随后设置密码。

### 8. 检查并安装

一定要仔细检查，数据无价。
如果有误，回到那个步骤改完再重新核对。
随后勾选并点击应用挂载点分配并安装即可。

## 验证

装完重启，进到 KDE 桌面就算装好了。
双系统的话重启后 [GRUB](../02-基础知识/术语表.md#启动与安全) 菜单里应该能看到 Windows Boot Manager。
接着看[配置Fedora](../03-系统配置/配置Fedora.md)继续配。

## 排查

 1. **现象**：制作启动盘会格式化 U 盘，里面的东西全没了。  
    **原因**：做启动盘是把镜像写进整个 U 盘，不是拷个文件进去。  
    **解决**：先备份 U 盘里的重要数据。

 2. **现象**：存储编辑器里改了分区，立刻就生效了，没法反悔。  
    **原因**：存储编辑器上的操作都是立刻进行的。  
    **解决**：动手前想清楚，分区方案先定好。

 3. **现象**：双系统下想在当前系统里管理对方的分区。  
    **原因**：对方的分区归对方系统管，跨系统改容易惹麻烦。  
    **解决**：一块磁盘装一个系统，别在当前系统里动对方的分区。

 4. **现象**：双系统从 GRUB 里进 Windows，让输 48 位 BitLocker 恢复密钥。  
    **原因**：TPM 按启动链放密钥，走 GRUB 进 Windows 时启动链变了，TPM 不放密钥。  
    **解决**：输第 5 步里备份好的密钥就行，东西没坏。想以后都不用输，看相关文章里那篇双系统文章的两种办法。

## 相关链接

- [配置Fedora](../03-系统配置/配置Fedora.md)
- [Linux的文件系统](../02-基础知识/Linux的文件系统.md)
- [Ventoy 官网](https://www.ventoy.net/cn/)
- [Fedora Media Writer 官方文档][fmw-docs]

## 相关文章

- [Fedora 45 最新安装攻略][bilibili]：我录的装机视频，跟着做就行。
- [双系统安装（ComputingForGeeks）][dualboot]：同一块盘装双系统，BitLocker 密钥、快速启动、压缩卷都讲到了。

[fmw]: https://docs.fedoraproject.org/en-US/fedora/latest/preparing-boot-media/#fedora_media_writer
[fmw-docs]: https://docs.fedoraproject.org/en-US/fedora/latest/preparing-boot-media/
[dualboot]: https://computingforgeeks.com/dual-boot-fedora-windows-11/
[bilibili]: https://www.bilibili.com/video/BV14hyHzqEbT/
