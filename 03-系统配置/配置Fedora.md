# 配置Fedora

> 适用：[Fedora](../02-基础知识/术语表.md#发行版与版本) 45（KDE） · 最后整理：2026-12-09 · 状态：整理中
>
> 这是一篇系统配置板块的整合文档，只提供部分内容，详细步骤在各链接篇里。我使用的是 KDE 桌面环境。

## 设置时区与系统时间

1. 设置时区为上海

    ```bash
    sudo timedatectl set-timezone Asia/Shanghai
    ```

2. (可选) 将 RTC 改为 UTC 模式

    ```bash
    sudo timedatectl set-local-rtc 0 --adjust-system-clock
    # Fedora 默认用本地时间，与 Windows 一致，双系统不建议修改。
    ```

- 更多说明可以看：

  - [设置时区](设置时区.md)
  - [解决与Windows系统共存的问题](../06-一些问题/解决与Windows系统共存的问题.md)

---

## 配置软件源并更新软件包

1. 备份官方软件源

    ```bash
    sudo cp /etc/yum.repos.d/fedora.repo /etc/yum.repos.d/fedora.repo.bak
    sudo cp /etc/yum.repos.d/fedora-updates.repo /etc/yum.repos.d/fedora-updates.repo.bak
    ```

2. 更新本地缓存

    ```bash
    sudo dnf makecache
    ```

3. 替换软件源

    ```bash
    MIR=http://mirrors.tuna.tsinghua.edu.cn/fedora  # 清华镜像源
    sudo sed -e 's|^metalink=|#metalink=|g' \
    -e "s|^#baseurl=http://download.example/pub/fedora/linux|baseurl=$MIR|g" \
        -i.bak \
        /etc/yum.repos.d/fedora.repo \
        /etc/yum.repos.d/fedora-updates.repo
    ```

4. 启用自由和非自由 [RPM](../02-基础知识/术语表.md#软件包与仓库) 软件仓库

    ```bash
    FEDORA_VERSION=$(rpm -E %fedora)
    sudo dnf install \
        https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_VERSION}.noarch.rpm\
        https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_VERSION}.noarch.rpm
    ```

5. 替换掉 Fedora 自带的 [Flatpak](../02-基础知识/术语表.md#软件包与仓库) 仓库

    可以解决 Kde 桌面环境带的图形化软件商店的使用。

    - 添加 [Flathub](../02-基础知识/术语表.md#软件包与仓库) 完整仓库

    ```bash
    sudo flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
    ```

    - 将 Fedora Flatpak 包替换为 Flathub 上的等效包

    ```bash
    flatpak install --reinstall flathub $(
        flatpak list --app-runtime=org.fedoraproject.Platform \
            --columns=application | tail -n +1
    )
    ```

    - 移除受限的 Fedora 仓库

    ```bash
    sudo flatpak remote-delete fedora
    ```

6. (可选) Appimage 包格式支持

    - 安装 Fuse

    ```bash
    sudo dnf install -y fuse fuse-libs
    ```

    - 安装管理工具

    ```bash
    sudo flatpak install -y flathub it.mijorus.gearlever
    ```

7. 更新软件包

    ```bash
    sudo dnf upgrade
    # 更新完成后重启系统
    ```

- 更多说明建议看：

  - [使用其他包管理器](使用其他包管理器.md)
  - [Dnf-常用命令](../04-常用命令/Dnf-常用命令.md)
  - [更新软件包和系统](更新软件包和系统.md)

- 参考文档：

  - [Fedora-Noble-Setup](https://github.com/wz790/Fedora-Noble-Setup?tab=readme-ov-file#first-things)
  - [Reddit Fedora Wiki Flatpak](https://www.reddit.com/r/Fedora/wiki/index/flatpak/?screen_view_count=5)

---

## 安装多媒体解码器

Fedora 默认不带私有解码器，不装解码器，浏览器里的视频放不了。
上面开了 [RPM Fusion](../02-基础知识/术语表.md#发行版与版本) 之后做两步：

1. 把系统自带的精简版 ffmpeg 换成完整版

    ```bash
    sudo dnf swap ffmpeg-free ffmpeg --allowerasing
    ```

2. 装 GStreamer 解码插件，给用 GStreamer 的播放器用

    ```bash
    sudo dnf install gstreamer1-plugins-bad-freeworld \
        gstreamer1-plugins-ugly gstreamer1-plugin-libav
    ```

硬件加速按显卡走，装[驱动](../02-基础知识/术语表.md#系统与服务)那节里有。

- 更多说明可以看：

  - [安装Nvidia显卡驱动并开启硬件编解码](安装Nvidia显卡驱动并开启硬件编解码.md)
  - [安装AMD和Intel显卡驱动](安装AMD和Intel显卡驱动.md)

---

## 安装显卡驱动

1. [NVIDIA](../02-基础知识/术语表.md#显卡与音频)显卡驱动

    [安装Nvidia显卡驱动并开启硬件编解码](安装Nvidia显卡驱动并开启硬件编解码.md)

2. [AMD](../02-基础知识/术语表.md#显卡与音频) 和 [Intel](../02-基础知识/术语表.md#显卡与音频) 显卡驱动

    [安装AMD和Intel显卡驱动](安装AMD和Intel显卡驱动.md)

- 开了安全启动，装完驱动按这篇把 akmods 密钥导入 MOK，否则驱动加载不了：

  - [实现安全启动](实现安全启动.md)

- 参考文档：

  - [Fedora-Noble-Setup](https://github.com/wz790/Fedora-Noble-Setup?tab=readme-ov-file#first-things)

---

## 系统快照（可选）

[Snapper-实现快照功能](../05-软件配置/Snapper-实现快照功能.md)

注：在自由的系统中，要自己确定每条命令是干什么的，不确定就先拍[快照](../02-基础知识/术语表.md#文件系统与存储)。

---

## 设置分辨率、刷新率和缩放

![KDE 显示设置，分辨率、刷新率和缩放](../images/fedora/Fedora-configs/kde-config-3.png)

---

## KDE 显示与屏幕热区

```text
设置 -> 显示和监视器
```

1. 修改显示和监视器设置

    ![KDE 设置，显示和监视器](../images/fedora/Fedora-configs/kde-config-2.png)

2. 关闭将鼠标移动至左上角屏幕边缘开启窗口平铺展示

    ![KDE 设置，关闭屏幕边缘热区平铺](../images/fedora/Fedora-configs/kde-config-1.png)

---

## 更改系统语言

装的是英文系统，先把系统语言换成简体中文，重新登录生效：

```bash
sudo localectl set-locale LANG=zh_CN.UTF-8
```

- 更多说明可以看：

  - [更改系统语言](更改系统语言.md)

---

## 配置字体

1. 启用第三方仓库

    ```bash
    sudo dnf install --nogpgcheck \
        --repofrompath \
        'terra,https://repos.fyralabs.com/terra$releasever' \
        terra-release
    ```

2. 安装常用字体包

    ```bash
    sudo dnf install \
        jetbrains-mono-fonts-all.noarch \
        google-noto-emoji-fonts.noarch \
        google-noto-sans-cjk-fonts.noarch \
        jetbrainsmono-nerd-fonts \
        fontawesome-fonts-all \
        sarasa-gothic-fonts
    ```

- 参考文档：

  - [terra](https://terrapkg.com/)

---

- 更多说明可以看：

  - [配置字体](配置字体.md)

---

## 安装输入法

1. 安装 Fcitx5 软件包及工具

    ```bash
    sudo dnf install fcitx5 fcitx5-chinese-addons fcitx5-configtool kcm-fcitx5
    ```

    - `fcitx5`：Fcitx5 输入法主程序；
    - `fcitx5-chinese-addons`：Fcitx5 额外中文包，提供拼音五笔等输入；
    - `fcitx5-configtool`：Fcitx5 输入法配置工具；
    - `kcm-fcitx5` : 将 Fcitx5 输入法配置集成到 KDE 桌面环境中的设置中。

2. 在 KDE 设置中启用 Fcitx5 输入法

    ```text
    设置 -> 键盘 -> 虚拟键盘 -> Fcitx 5 Wayland 启动器
    ```

- 更多说明建议看：

  - [Fcitx5-输入法配置](../05-软件配置/Fcitx5-输入法配置.md)

---

## 设置终端 Konsole

1. 调整文字大小及字体

    ```text
    右键 -> 新建配置方案 -> 外观 -> 选择 -> 大小 -> 确定 -> 确定 
    ```

2. 将自定义方案设置为默认

    ```text
    右上角三条横杠 -> 设置 -> 配置konsole -> 配置方案 -> 设为默认 ->  确定
    ```

---

## 配置终端代理

终端默认不走系统代理，两种方式二选一：系统代理只对认环境变量的程序生效，[TUN](../02-基础知识/术语表.md#网络与代理) 模式全部流量都走。

### 方式一：系统代理

1. 在 [FlClash](../02-基础知识/术语表.md#网络与代理) 里打开系统代理。

2. 编辑 `.bashrc`，加上代理变量（7897 是这台机器的端口，FlClash 默认是 7890）：

    ```bash
    # proxy
    export http_proxy=http://127.0.0.1:7897
    export https_proxy=http://127.0.0.1:7897
    export all_proxy=socks5://127.0.0.1:7897
    export no_proxy=localhost,127.0.0.1,::1
    ```

    改完重开一个终端生效。

3. 让 `sudo` 也能读到代理：

    - 只用一次：`sudo -E 命令`
    - 永久生效：

    ```bash
    echo 'Defaults env_keep += "http_proxy https_proxy all_proxy no_proxy"' \
        | sudo tee /etc/sudoers.d/proxy
    ```

4. [dnf](../02-基础知识/术语表.md#软件包与仓库) 不读环境变量，用 `sudo` 打开 `/etc/dnf/dnf.conf`，加上一行：

    ```ini
    proxy=http://127.0.0.1:7897
    ```

### 方式二：TUN 模式

1. 装 COPR 的 flclash 0.9.5-2 及以上，TUN 需要的 SELinux 策略和 udev 规则都在包里。

2. 在 FlClash 设置里打开 TUN 模式。

3. 关掉系统代理，`.bashrc` 里的代理变量注释掉，`/etc/dnf/dnf.conf` 里的 `proxy=` 那行删掉。

TUN 模式下终端不用配任何东西，ping、dnf 这些也都走代理。

### 两种方式切换对照

| | 系统代理 | TUN 模式 |
| --- | --- | --- |
| FlClash 系统代理 | 开 | 关 |
| FlClash TUN | 关 | 开 |
| `.bashrc` 代理变量 | 写上 | 注释掉 |
| `/etc/dnf/dnf.conf` 的 `proxy=` | 留着 | 删掉 |

---

## Home 文件夹改英文名（可选）

解决在终端中输入中文路径的痛点。

1. 重命名

    将中文目录重命名和启动的文件移动至新文件夹

    ```bash
    cd
    mv 公共 Public
    mv 文档 Documents
    mv 模板 Templates
    mv 音乐 Music
    mv 图片 Pictures
    mv 视频 Videos
    mv 下载 Downloads
    mv 桌面 Desktop
    ```

2. 自动修改

    ```bash
    # 1.安装软件包
    sudo dnf install xdg-user-dirs-gtk

    # 2.临时将语言设置为英文
    export LC_ALL=en_US.UTF-8
    # 在重启或者注销后失效

    # 3.更新目录配置
    xdg-user-dirs-update --force 

    # 4.如果使用的是 KDE 桌面环境需要在文件管理器中重新配置标签页对应的路径
    ```

- 更多说明可以看：

  - [将Home目录中的默认中文文件夹改为英文](将Home目录中的默认中文文件夹改为英文.md)

---

## 配置 Firefox 浏览器

```text
右上角三条横线 -> 设置 -> 主页
```

1. (可选) 移除 Fedora 官方创建的标签页

    ![Firefox 设置，移除 Fedora 官方标签页](../images/fedora/Fedora-configs/firefox-config-1.png)

2. 更改搜索引擎为 Bing

    ![Firefox 设置，更改搜索引擎为 Bing](../images/fedora/Fedora-configs/firefox-config-2.png)

---

## 安装 Vim 和 Git

1. 安装 [Vim](../02-基础知识/术语表.md#终端与编辑器) 和 [Git](../02-基础知识/术语表.md#工具与服务)

    ```bash
    sudo dnf install vim git 
    ```

2. 基本配置 Git

    ```bash
    # 1.设置用户名和邮箱（提交代码时会用到）
    git config --global user.name "名字"
    git config --global user.email "邮箱@example.com"

    ```

3. (可选) 安装 [vscodium](../02-基础知识/术语表.md#终端与编辑器) 或 vscode

    ```bash
    # 1.1 添加 包含 vscodium 的软件仓库
    sudo tee -a /etc/yum.repos.d/vscodium.repo << 'EOF'
    [gitlab.com_paulcarroty_vscodium_repo]
    name=gitlab.com_paulcarroty_vscodium_repo
    baseurl=https://paulcarroty.gitlab.io/vscodium-deb-rpm-repo/rpms/
    enabled=1
    gpgcheck=1
    repo_gpgcheck=1
    gpgkey=https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg
    metadata_expire=1h
    EOF

    # 1.2 安装 vscodium
    sudo dnf install codium

    # 2.1 下载 vscode 软件包
    https://code.visualstudio.com/
    # 进入官网下载 .rpm 后缀软件包

    # 2.2 安装 vscode 
    sudo dnf install 软件包路径
    ```

---

## 安装音频组件

[音频相关组件](音频相关组件.md)

---

## 配置启动菜单 GRUB

1. 编辑 [GRUB](../02-基础知识/术语表.md#启动与安全) 配置

    ```bash
    sudo vim /etc/default/grub
    ```

2. 按需改这几项：

    - `video=1920x1080@60`：加到 `GRUB_CMDLINE_LINUX` 引号末尾。
      改的是开机后控制台的分辨率，不是 GRUB 菜单本身的分辨率，
      菜单分辨率用 `GRUB_GFXMODE`。这项可不加。
    - `GRUB_SAVEDEFAULT="true"`：记忆上一次所选启动项。
    - `GRUB_DISABLE_OS_PROBER=false`：配合扫描其他操作系统。

3. 更新 GRUB

    ```bash
    sudo grub2-mkconfig -o /boot/grub2/grub.cfg
    ```

---

- 更多说明可以看：

  - [Grub-配置grub](../05-软件配置/Grub-配置grub.md)

---

## 配置主机名

```bash
sudo hostnamectl set-hostname fedora
# fedora 改成需要的名字
```

---
