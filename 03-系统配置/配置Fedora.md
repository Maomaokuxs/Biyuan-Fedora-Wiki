# 配置Fedora

> 适用：Fedora 45（KDE） · 最后整理：2026-12-08 · 状态：整理中
>
> 这是一篇系统配置板块的整合文档，只提供部分内容，详细步骤在各链接篇里。我使用的是 KDE 桌面环境，美化通常没有。

## 配置时间

设置时区为上海，双系统时间问题见相关篇。

- 更多说明可以看：

  - [设置时区](设置时区.md)
  - [解决与Windows系统共存的问题](../06-一些问题/解决与Windows系统共存的问题.md)

## 配置分辨率、刷新率和界面缩放匹配合适的屏幕显示

![](../images/fedora/Fedora-configs/kde-config-3.png)

---

## 配置 konsole

1. 调整文字大小及字体

    ```text
    右键 -> 新建配置方案 -> 外观 -> 选择 -> 大小 -> 确定 -> 确定 
    ```

2. 将自定义方案设置为默认

    ```text
    右上角三条横杠 -> 设置 -> 配置konsole -> 配置方案 -> 设为默认 ->  确定
    ```

---

## 配置字体

字体安装与更换详见独立篇。

- [配置字体](配置字体.md)

## 配置终端代理

> 待更新：旧的 `.bashrc` 写 `http_proxy` 做法已不再适用，正在按 TUN 直连重写，写好前不要照旧做法配。

## (可选) 将默认 Home 为中文文件夹修改为英文

解决在终端中输入中文路径的痛点，做法是重命名中文目录，再用 `xdg-user-dirs-update` 更新配置。

- 更多说明可以看：

  - [将Home目录中的默认中文文件夹改为英文](将Home目录中的默认中文文件夹改为英文.md)

## 配置软件源并更新软件包

先换源、启用 RPM Fusion、更新系统，Flatpak 等其他来源见相关篇，命令速查见 Dnf 篇。

- 更多说明建议看：

  - [使用其他包管理器](使用其他包管理器.md)
  - [Dnf-常用命令](../04-常用命令/Dnf-常用命令.md)
  - [更新软件包和系统](更新软件包和系统.md)

## 配置主机名

```bash
sudo hostnamectl set-hostname fedora
# fedora 改成需要的名字
```

---

## (可选) 配置系统级快照

[Snapper-实现快照功能](../05-软件配置/Snapper-实现快照功能.md)

注：在自由的系统中，需要自己确定每次执行的命令是什么功能，如果不确定使用系统快照是明智的选择。

---

## 安装显卡驱动

1. NVIDIA显卡驱动

    [安装Nvidia显卡驱动并开启硬件编解码](安装Nvidia显卡驱动并开启硬件编解码.md)

2. AMD 和 Intel 显卡驱动

    [安装AMD和Intel显卡驱动](安装AMD和Intel显卡驱动.md)

- 参考文档：

  - [Fedora-Noble-Setup](https://github.com/wz790/Fedora-Noble-Setup?tab=readme-ov-file#first-things)

---

## 添加更多的音频相关组件

[音频相关组件](音频相关组件.md)

---

## 文本编辑器 Vim 和 Git

1. 安装 Vim 和 Git

    ```bash
    sudo dnf install vim git 
    ```

2. 基本配置 Git

    ```bash
    # 1.设置用户名和邮箱（提交代码时会用到）
    git config --global user.name "名字"
    git config --global user.email "邮箱@example.com"

    ```

3. (可选) 安装 vscodium 或 vscode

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

## 安装输入法

安装 Fcitx5 及中文附加包，在 KDE 设置里启用 Fcitx5，详见输入法篇。

- 更多说明建议看：

  - [Fcitx5-输入法配置](../05-软件配置/Fcitx5-输入法配置.md)

## 配置GRUB

改 `/etc/default/grub` 后用 `grub2-mkconfig` 重新生成配置，详见 GRUB 篇。

- [Grub-配置grub](../05-软件配置/Grub-配置grub.md)

## 配置 Firefox 浏览器

```text
右上角三条横线 -> 设置 -> 主页
```

1. (可选) 移除 Fedora 官方创建的标签页

    ![](../images/fedora/Fedora-configs/firefox-config-1.png)

2. 更改搜索引擎为 Bing

    ![](../images/fedora/Fedora-configs/firefox-config-2.png)

---

## 配置 KDE

```text
设置 -> 显示器和监视器
```

1. 修改显示和监视器设置

    ![](../images/fedora/Fedora-configs/kde-config-2.png)

2. 关闭将鼠标移动至左上角屏幕边缘开启窗口平铺展示

    ![](../images/fedora/Fedora-configs/kde-config-1.png)

---

## 推荐软件

日常：btop ncdu yt-dlp aria2 mpv bluedevil

中文输入：fcitx5-autostart wqy-microhei-fonts

截图：flameshot grim slurp

虚拟化： qemu libvirt virt-manager virt-viewer — sudo dnf group install --with-optional virtualization 一键装

游戏：steam lutris wine winetricks dosbox-staging gamescope gamemode gpu-screen-recorder

---

