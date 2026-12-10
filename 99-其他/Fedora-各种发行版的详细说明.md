# Fedora 各种发行版的详细说明

> 适用：Fedora 45（KDE） · 最后验证：2026-12-10 · 状态：待验证
>
> 说明：这篇按官方文档介绍 Fedora 各发行版的分类与下载地址。

下面所有内容取自官方文档，只是在基础上进行了排版。

## 1\. Editions

该类别包含各种不同服务场景的版本，为个人电脑提供的 Fedora 工作站版本，使用 gnome 为桌面环境，其定制版是使用 kde 为桌面环境的 Fedora
KDE Plasma 桌面；适用于服务器的 Fedora 服务器版；用于“物联网”服务器的 Fedora IOT 版；适用于容器化的Fedora CoreOS
版，专注于云网络上的 Fedora Cloud版。

- **[Fedora](../02-基础知识/术语表.md#发行版与版本) 工作站**
  
  - 下载地址：
    [https://fedoraproject.org/workstation/download/](https://fedoraproject.org/workstation/download/)

- **Fedora [KDE Plasma](../02-基础知识/术语表.md#桌面与显示) 桌面**
  
  - 该版本（使用 KDE Plasma 作为桌面环境）也可以通过使用 Live USB、CD 或 DVD 进行安装。
  - 下载地址：
    [https://fedoraproject.org/kde/download/](https://fedoraproject.org/kde/download/)

- **Fedora 服务器版**
  
  - 该版本提供了一个灵活且高度适应性的服务器，适合提供各种服务。
  - 该项目提供专门的[安装指南](https://docs.fedoraproject.org/en-US/fedora-server/)以及使用和管理方面
    的文档。
  - 下载地址：
    [https://fedoraproject.org/server/download/](https://fedoraproject.org/server/download/)

- **Fedora IoT 版**
  
  - 该版本实现了一个用于"物联网"或"边缘计算"的服务器。
  - 该项目提供专门的[安装指南](https://docs.fedoraproject.org/en-US/iot/)以及使用和管理方面的文档。
  - 下载地址：
    [https://fedoraproject.org/iot/download/](https://fedoraproject.org/iot/download/)

- **Fedora CoreOS 版**
  
  - 这是一个极简的、以容器为中心的操作系统，专为集群设计，但也支持独立运行。
    该项目提供了一份
    [入门](https://docs.fedoraproject.org/en-US/fedora-coreos/getting-started/)指南。
  - 下载地址：
    [https://fedoraproject.org/coreos/download/?stream=stable](https://fedoraproject.org/coreos/download/?stream=stable)

- **Fedora Cloud**
  
  - 顾名思义，它专注于云网络上的 Fedora 系统。安装和使用方法遵循相应的云系统规范。
  - 更多信息请访问 [https://fedoraproject.org/cloud/](https://fedoraproject.org/cloud/)

## 2\. Spins

该类别提供多种除了 [gnome](../02-基础知识/术语表.md#桌面与显示) 和 ked 除外的其他桌面环境，通常适用于个人电脑。

- **Fedora Spins**
  
  - 提供更多的桌面环境。
  - 大多数衍生版本使用 Live CD、DVD 或 USB 进行安装。
  - 下载地址：[https://fedoraproject.org/spins/](https://fedoraproject.org/spins/)

## 3\. Atomic Desktops

该类别的特点是整个系统一次性更新，如果出现任何问题，更新都不会生效，可以回滚到之前的版本，图形应用程序通过 Flatpak 安装，实现容器化，
并且提供多种桌面环境。

- Fedora [Silverblue](../02-基础知识/术语表.md#发行版与版本)
- Fedora 的一个原子桌面版本，采用 GNOME 桌面，是面向[容器](../02-基础知识/术语表.md#工具与服务)化工作流程的优秀平台。
- 更多信息请访问
  [https://fedoraproject.org/atomic-desktops/silverblue/](https://fedoraproject.org/atomic-desktops/silverblue/)

- **Fedora [Kinoite](../02-基础知识/术语表.md#发行版与版本)**
  
  - Fedora 的一个原子桌面版本，采用 KDE Plasma 桌面。
  - 更多信息请访问
    [https://fedoraproject.org/atomic-desktops/kinoite/](https://fedoraproject.org/atomic-desktops/kinoite/)

- **Fedora Sway [Atomic](../02-基础知识/术语表.md#发行版与版本)**
  
  - Fedora 的一个原子桌面版本，采用 Sway 平铺式窗口管理器。
  - 更多信息请访问
    [https://fedoraproject.org/atomic-desktops/sway/](https://fedoraproject.org/atomic-desktops/sway/)

- **Fedora Budgie Atomic**
  
  - Fedora 的一个原子桌面版本，采用 Budgie 桌面环境。
  - 更多信息请访问
    [https://fedoraproject.org/atomic-desktops/budgie/](https://fedoraproject.org/atomic-desktops/budgie/)

- **Fedora COSMIC Atomic**
  
  - Fedora 的一个原子桌面变体，采用 COSMIC 桌面（目前为 alpha 版本）。
  - 更多信息请访问
    [https://fedoraproject.org/atomic-desktops/cosmic/](https://fedoraproject.org/atomic-desktops/cosmic/)

## 4\. Labs

- 该类别为不同用户需求提供的发行版，例如游戏，天文学，科学等。

- **Fedora Labs**
  
  - 按使用场景分类
  - 由社区成员维护的精选专用软件包。这些软件包既可以作为独立的完整 Fedora 版本安装，也可以作为现有 Fedora 系统的补充。
  - 更多信息请访问 [https://fedoraproject.org/labs](https://fedoraproject.org/labs)

参考文档：

- [Fedora 用户文档](https://docs.fedoraproject.org/en-US/fedora/latest/)
