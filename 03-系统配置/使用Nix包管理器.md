# 使用Nix包管理器

> 适用：Fedora 45（KDE） · 最后验证：2026-12-10 · 状态：待验证
>
> 说明：这篇讲怎么在 Fedora 上用 Nix 包管理器。

可以在 [fedora](../02-基础知识/术语表.md#发行版与版本) 上使用 nix 包管理器来安装更多的软件供使用。

## 前置条件

装 Nix、改用户组要管理员权限，命令前面加 sudo；加进 nixbld 组后可能要重新登录才生效。

## 命令速查

| 功能 | 命令 | 备注 |
| --- | --- | --- |
| 搜索软件 | nix search nixpkgs <关键词> | 在本地索引中查找包名 |
| 安装软件 | nix profile add nixpkgs#<包名> | 类似于 dnf install |
| 查看已安装 | nix profile list | 列出所有通过 profile 安装的包 |
| 卸载软件 | nix profile remove <包名或索引> | 索引号可以通过 list 查看 |
| 升级所有包 | nix profile upgrade '.*' | 升级 profile 中的所有软件包 |

## 步骤

### 1. 配置环境

```bash
# 安装 Fedora 仓库中的 Nix 及其守护进程
sudo dnf install nix nix-daemon

# 启动并设置开机自启
sudo systemctl enable --now nix-daemon

# 将自己加入 nixbld 组（可能需要重新登录生效）
sudo usermod -aG nixbld $USER
```

### 2. 添加执行路径

```bash
echo 'export PATH="$HOME/.nix-profile/bin:$PATH"' >> ~/.bashrc  # zsh 则改 ~/.zshrc
source ~/.bashrc
```

## 验证

```bash
nix shell nixpkgs#hello -c hello
```

## 相关链接

- [Changes/Nix package tool](https://fedoraproject.org/wiki/Changes/Nix_package_tool)

## 配置位置与生效方式

- Nix 的执行路径：`~/.bashrc`（zsh 改 `~/.zshrc`）里加了 `~/.nix-profile/bin`，改完 source
  一下就生效。
