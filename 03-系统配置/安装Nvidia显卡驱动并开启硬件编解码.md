# 安装Nvidia显卡驱动并开启硬件编解码

> 适用：Fedora 45（KDE） · 最后验证：2026-12-10 · 状态：待验证
>
> 说明：这篇讲装 Nvidia 显卡驱动并开启硬件编解码。

## 前置条件

- 注意当前作者设备环境

  - Fedora版本：Fedora Linux 44 (KDE Plasma Desktop Edition) x86_64

  - GPU: [NVIDIA](../02-基础知识/术语表.md#显卡与音频) GeForce RTX 4060

  - WM: [KWin](../02-基础知识/术语表.md#桌面与显示) ([Wayland](../02-基础知识/术语表.md#桌面与显示))

- 建议关闭[安全启动](../02-基础知识/术语表.md#启动与安全)安装，如果需要启用务必看`检测安全启动并安装密钥`这一节的内容。

## 命令速查

| 命令 | 作用 |
| --- | --- |
| `sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda` | 安装驱动主程序 |
| `modinfo -F version nvidia` | 检测内核模块是否安装 |
| `sudo akmods --rebuild --force` | 强制重建内核模块 |
| `mokutil --sb-state` | 检测是否开启安全启动 |
| `sudo dnf swap ffmpeg-free ffmpeg --allowerasing` | 换成完整编解码器的 FFmpeg |
| `nvidia-smi` | 查看显卡驱动状况 |

## 步骤

### 1. 启用自由和非自由软件仓库

```bash
sudo dnf install https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-$(rpm -E %fedora).noarch.rpm https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-$(rpm -E %fedora).noarch.rpm
```

- 在 [Fedora](../02-基础知识/术语表.md#发行版与版本) 41 及更高版本上：*

```bash
sudo dnf config-manager setopt fedora-cisco-openh264.enabled=1
```

- 在 Fedora 40 及更早版本上，命令如下：*

```bash
sudo dnf config-manager --enable fedora-cisco-openh264
```

### 2. 检查 GPU 型号

```bash
/sbin/lspci | grep -e VGA
```

可以看到输出的 NVIDIA 显卡信息；

如果设备包含核显则会显示核显的信息；

如果NVIDIA GPU 没有用作显示输出，比如笔记本或者使用核显输出独显计算的情况，运行这个命令

```bash
/sbin/lspci | grep -e 3D
```

根据 GPU 型号查询可用驱动的最新版本号，
需要查看驱动版本支持的显卡可以查看
[Unix Driver Archive](https://www.nvidia.com/en-us/drivers/unix/#)。

1. GeForce/Quadro/Tesla系列

    支持当前稳定版 Wayland 和 Xorg 发行版，此驱动程序适用于 2017 年及之后发布的任何 GPU。

    ```bash
    sudo dnf update -y # 如果您未使用最新内核，请重启
    sudo dnf install akmod-nvidia # rhel/centos 用户可使用 kmod-nvidia 代替
    sudo dnf install xorg-x11-drv-nvidia-cuda # 可选，用于支持 CUDA/NVDEC/NVENC
    ```

2. 旧版 GTX 800/900/10

    支持当前稳定版 Xorg 服务器发行版，此驱动程序适用于 2014 年至 2017 年间发布的任何 NVIDIA Maxwell 和 Pascal
GPU。

    ```bash
    sudo dnf update -y
    sudo dnf install xorg-x11-drv-nvidia-580xx akmod-nvidia-580xx
    sudo dnf install xorg-x11-drv-nvidia-580xx-cuda # 可选，用于支持 CUDA 12.x 及更早版本
    ```

3. 旧版 GeForce 600/700

    支持当前稳定版 Xorg服务器发行版，此驱动程序适用于 2012 年至 2014 年间发布的任何 NVIDIA Kepler GPU。

    ```bash
    sudo dnf update -y
    sudo dnf install xorg-x11-drv-nvidia-470xx akmod-nvidia-470xx
    sudo dnf install xorg-x11-drv-nvidia-470xx-cuda # 可选，用于支持 CUDA 11.4 及更早版本
    ```

4. 旧版 GeForce 400/500

    支持当前稳定版 Xorg 服务器发行版。NVIDIA 已于 2022 年底停止维护（EOL）。仍以“尽力而为”的方式提供（较新内核可能导致无法使用，
如无积极维护将随时停止支持）。

    ```bash
    sudo dnf update -y
    sudo dnf install xorg-x11-drv-nvidia-390xx akmod-nvidia-390xx
    sudo dnf install xorg-x11-drv-nvidia-390xx-cuda # 可选，用于支持 CUDA 9.2 及更早版本
    ```

5. 旧版 GeForce 8/9/200/300

    支持当前稳定版 Xorg 服务器发行版。NVIDIA 已于 2019 年底停止维护（EOL）。仍以“尽力而为”的方式提供（较新内核可能导致无法使用，
如无积极维护将随时停止支持）。

    ```bash
    sudo dnf update -y
    sudo dnf install xorg-x11-drv-nvidia-340xx akmod-nvidia-340xx
    sudo dnf install xorg-x11-drv-nvidia-340xx-cuda # 可选，用于支持 CUDA 6.5 及更早版本
    ```

6. 已停止维护显卡[驱动](../02-基础知识/术语表.md#系统与服务)

| 显卡系列 | 支持至版本 |
| --- | --- |
| 旧版 GeForce 6/7 | Fedora 27 |
| 旧版 GeForce 5（FX 系列） | Fedora 20 |
| 旧版 GeForce 2 至 GeForce 4 | Fedora 14 |

### 3. 安装驱动

⚠️注意：这一节是对 GeForce/Quadro/Tesla系列 的安装详细说明，对于其他系列只需要在上一节中找到对应的包替换命令即可。

Fedora 的 RPM Fusion 仓库提供 akmod-nvidia 驱动，akmod 指的是 Automatic Kernel Module，基于
DKMS (Dynamic Kernal Module Support) ，能在系统内核升级时自动触发 Nvidia 内核模块重新编译，自动保证驱动与内核兼容，
免去每次更新内核都要手动编译Nvidia内核模块的麻烦。另外 akmod-nvidia 自动处理相关依赖，不会与系统配置冲突，
使用官方脚本安装需要提前手动安装依赖 gcc 、kernel-devel 等，因此 Fedora 推荐使用 RPM Fusion 的驱动。

- 安装前更新系统

```bash
sudo dnf update -y 
```

- 如果[内核](../02-基础知识/术语表.md#系统与服务)更新还需要重启系统应用内核更新

```bash
sudo systemctl reboot
```

- 安装相关软件包

```bash
# 驱动主程序
sudo dnf install akmod-nvidia xorg-x11-drv-nvidia-cuda

# 把驱动标记为用户安装，避免 dnf autoremove 意外删除驱动
sudo dnf mark user akmod-nvidia
```

⚠️ 注意：这里安装时需要根据显卡型号选择正确的驱动版本号（一般来说十年内的卡都能用最新驱动），上面的命令安装的是最新驱动，如果需要安装旧版驱动，
请搜索对应的包名 比如 xorg-x11-drv-nvidia-470xx akmod-nvidia-470xx
xorg-x11-drv-nvidia-470xx-cuda ，请注意旧版需要安装的是三个包。搜索命令可用例如 dnf search akmod-nvidia。

- 完成后运行命令检测内核模块是否安装

```bash
modinfo -F version nvidia
# 输出版本号，比如 
# 570.144
```

- 如果输出错误信息或者没有输出，请等待模块编译完成再尝试，（官方文档的描述是最长5分钟）。

- 可以使用这个命令查看是否编译完成 `systemctl list-jobs` ，如果有akmod.service说明还在编译中，等待任务结束驱动才可用，
  如果不确定是否编译完成直接执行下面的命令重新编译。

```bash
sudo akmods --rebuild --force
sudo dracut --force 
```

- 没有启用安全启动这里就可以直接重启，如果开启了或者不确定需要看下一节的内容生成并导入密钥

⚠️ 注意：开启了安全启动并且没有核显直接重启会导致显示异常。

```bash
sudo systemctl reboot
```

### 4. 检测安全启动并安装密钥

⚠️ 注意：如果不使用安全启动这一部分不用看，即使不开启安全启动可以使用驱动，要关闭需要进入 bios 设置。

1. 检测安全启动（Secure Boot）并安装密钥

    ```bash
    # 检查是否使用 UEFI 启动，如果输出为 UEFI mode 才有可能启用安全启动
    [ -d /sys/firmware/efi ] && echo "UEFI mode" || echo "Legacy BIOS mode"

    # 安装依赖
    sudo dnf install mokutil

    # 检测是否开启安全启动
    mokutil --sb-state
    # 如果显示 `SecureBoot enabled` 则说明系统当前启用了安全启动
    ```

2. 导入密钥

    - 安装以下工具：

    ```bash
    sudo dnf install kmodtool akmods mokutil openssl
    # 默认已经安装
    ```

    - 使用默认值生成密钥：

    ```bash
    sudo kmodgenca -a
    ```

    - 现在需要在 [MOK](../02-基础知识/术语表.md#启动与安全) 中注册公钥，使用以下命令注册带有证书的新密钥对：

    ```bash
    sudo mokutil --import /etc/pki/akmods/certs/public_key.der
    ```

    Mokutil 会要求生成一个密码来注册公钥，需要重启系统以便 MOK 注册新的公钥。

    - 重建内核模块以防备安全启动拒绝加载驱动

    ```bash

    # 强制重建 NVIDIA 内核模块
    sudo akmods --rebuild --force
    sudo dracut --force

    # 重新启动电脑
    systemctl reboot
    ```

    - 在下一次启动时，系统会启动 MOK 管理程序，您需要选择“Enroll MOK”。
    选择“Continue”以注册密钥，或选择“View key 0”查看已注册的密钥。

    选择“Yes”确认注册。

    - 系统会提示您输入之前生成的密码。

    警告：此时键盘布局被映射为 QWERTY！

    - 新密钥注册成功后，系统会提示您重启。

    - 更新 BIOS/EFI

    - 当更新 BIOS / EFI 时，请注意您可能需要重新导入安全启动密钥。您可以使用导入命令来完成：

    ```bash
    sudo mokutil --import /etc/pki/akmods/certs/public_key.der
    ```

### 5. 安装其他依赖

- **NVENC / NVDEC**

`ffmpeg` 硬件加速解编码会用到

```bash
sudo dnf install xorg-x11-drv-nvidia-cuda-libs
```

- **VDPAU / VAAPI**

视频播放器的硬件解码会用到

```bash
sudo dnf install libva-nvidia-driver libva-utils libva-nvidia-driver
```

- 处理不能正确安装`libva-nvidia-driver`问题看最后一节的帮助内容。

- (可选) **ffmpeg**

如果解码 H.264 还是卡顿，那么需要执行以下命令将 fedora 官方仓库提供的只包含自由/开源编解码器的 FFmpeg 更改为 RPM Fusion
仓库中包含完整[编解码器](../02-基础知识/术语表.md#系统与服务)（包括非自由如 H.264）的 FFmpeg

在执行之前确保开启了 [RPM Fusion](../02-基础知识/术语表.md#发行版与版本) 仓库的软件源

```bash
sudo dnf swap ffmpeg-free ffmpeg --allowerasing
```

### 6. 卸载驱动

⚠️注意：如果需要使用英伟达显卡驱动不要执行本节命令。

```bash
sudo dnf remove xorg-x11-drv-nvidia\*
```

## 排查

 1. **现象**：安装 `libva-nvidia-driver` 失败，
    提示 `No match for argument: libva-nvidia-driver`，找不到这个软件包。  
    **原因**：RPM Fusion 仓库没有启用，或者仓库里确实没有这个软件包。  
    **解决**：先重新执行步骤 1 启用仓库的命令，再更新缓存后重装；如果还是报错，用搜索命令验证，确认没有后再手动编译安装（完整过程见下面）。

    注意一点，在官方仓库中打包的github项目`vidia-vaapi-driver`被称为`libva-nvidia-driver`，
    所以这一部分通常不用看。

    ```bash
    # 0.错误示例
    sudo dnf install libva-nvidia-driver
    仓库更新和加载中:
    仓库加载完成。
    Failed to resolve the transaction:
    No match for argument: libva-nvidia-driver
    # 也就是说不能找到相关软件包

    # 1. 重新执行第一节启用自由和非自由软件仓库中的命令

    # 2. 更新缓存
    sudo dnf makecache

    # 3. 再次安装
    sudo dnf install libva-nvidia-driver
    # 如果再次出现上面的错误那就说明仓库中并不包含相关软件包
    # 使用下面命令验证
    sudo dnf search libva-nvidia-driver
    # 由此，可以自己先手动编译，等 RPM Fusion 适配打包后再删除自己手动编译的驱动，安装统一打包维护的 nvidia-vaapi-driver 驱动。

    # 4.手动编译安装
    # 项目仓库地址：[github.com/elFarto/nvidia-vaapi-driver](https://github.com/elFarto/nvidia-vaapi-driver)

    # 4.1 首先安装编译依赖：
    sudo dnf install git gcc make cmake pkg-config libva-devel vulkan-devel

    # 4.2 拉取 nvidia-vaapi-driver 源码并进入对应目录：
    git clone https://github.com/elFarto/nvidia-vaapi-driver.git
    cd nvidia-vaapi-driver

    # 4.3 安装编译所需依赖：
    sudo dnf install meson libva-devel gstreamer1-plugins-bad-freeworld nv-codec-headers libdrm-devel gstreamer1-plugins-bad-free-devel

    # 4.4 使用 Meson 初始化构建环境：
    meson setup build
    # Meson 自动检测到所有依赖（包括 ffnvcodec, libva, libdrm 等）。
    # 示例输出信息：

    Run-time dependency ffnvcodec found: YES 13.0.19.0
    Run-time dependency libva found: YES 1.22.0
    ...
    Build targets in project: 1
    # 主要看每一行后面是否有yes,如果不明白问 AI 少了什么依赖。

    # 错误示例
    $ meson setup build

    Directory already configured. Just run your build command (e.g. ninja) and Meson will regenerate as necessary.
    Run "meson setup --reconfigure" to force Meson to regenerate. 
    If build failures persist, run "meson setup --wipe" to rebuild from scratch using the same options as passed 
    when configuring the build.

    # 如果配置已存在但缺少依赖需要重新构建目录
    meson setup build --reconfigure

    # 4.5 进行编译安装驱动：
    sudo meson install -C build

    # 5.验证是否安装成功
    # 5.1 使用ls命令
    ls -a /usr/lib64/dri | grep "nvidia_drv_video.so"
    # 得到输出为：vidia_drv_video.so 说明驱动成功安装。

    # 5.2 使用vainfo命令
    # 需要安装 libva-utils 软件包
    vainfo
    # 输出示例：
    Trying display: wayland  
    libva info: VA-API version 1.22.0  
    libva info: Trying to open /usr/lib64/dri-nonfree/nvidia_drv_video.so  
    libva info: Trying to open /usr/lib64/dri-freeworld/nvidia_drv_video.so  
    libva info: Trying to open /usr/lib64/dri/nvidia_drv_video.so  
    libva info: Found init function __vaDriverInit_1_0  
    libva info: va_openDriver() returns 0  
    vainfo: VA-API version: 1.22 (libva 2.22.0)  
    vainfo: Driver version: VA-API NVDEC driver [direct backend]  
    vainfo: Supported profile and entrypoints

    出现错误 vaInitialize failed with error code -1 (unknown libva error) 并且 VA-API 尝试加载多个路径下的 nvidia_drv_video.so 都失败了，说明 nvidia-vaapi-driver 仍然无法安装。
    ```

 2. **现象**：重启进入桌面直接黑屏了（CPU 带核显的话还是能进桌面，但会出现模块未加载的提示）。  
    **原因**：驱动模块没有加载。  
    **解决**：切换到 tty，按下面顺序操作。

    ```bash
    # 1. 验证驱动是否安装成功，有输出版本号即成功，报错即失败，失败则进行下面操作
    nvidia-smi

    # 2. 更新软件包
    sudo dnf upgrade -y

    # 3. 重装相关软件包
    sudo dnf reinstall akmod-nvidia

    # 4.检查内核模块是否加载
    lsmod | grep nvidia

    # 5.检查驱动安装情况
    rpm -qa | grep nvidia
    sudo dnf list installed | grep nvidia

    # 6. (可选) 停止的显示管理器
    #gnome 桌面环境
    sudo systemctl stop gdm

    # kde桌面环境(未来可能会更换)
    sudo systemctl stop sddm

    # 7.强制重建 NVIDIA 内核模块
    sudo akmods --rebuild --force
    sudo dracut --force 

    # 8.检查 Secure Boot 状态
    mokutil --sb-state

    # 9.如果启用了 Secure Boot
    sudo kmodgenca -a --force
    sudo mokutil --import /etc/pki/akmods/certs/public_key.der
    # 在 /usr/share/doc/akmods/README.secureboot 文件中有英文说明。

    # 10.重启
    sudo reboot

    # 11.重新查看显卡驱动状况
    nvidia-smi
    ```

    如果输出正常，能看到驱动和显卡信息则说明安装完成。

## 相关链接

- [Configuration - RPM Fusion](https://rpmfusion.org/Configuration#Installing_Free_and_Nonfree_Repositories)
- [NVIDIA](https://rpmfusion.org/Howto/NVIDIA#About_this_Howto)
- [Secure Boot](https://rpmfusion.org/Howto/Secure%20Boot)

## 相关文章

- [Fedora 安装 NVIDIA 驱动的方法 （Fedora 42、43）](https://zhuanlan.zhihu.com/p/1904281445544989652)
- [fedora43 安装 nvidia 驱动以及开启视频编解码硬件加速 - 张火火isgudi - 博客园](https://www.cnblogs.com/zbyisgudi/p/19418112)
