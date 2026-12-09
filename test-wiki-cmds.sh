#!/usr/bin/env bash
# test-wiki-cmds.sh -- 在 podman fedora:45 容器里实跑 Wiki 的 bash 命令块
#
# 用法（在 Wiki 仓库根目录跑）：
#   bash test-wiki-cmds.sh            测 git 改过的文件
#   bash test-wiki-cmds.sh 文件...     测给定的文件
#
# 做法：抽出目标文件里的 ```bash 块，按文件顺序在一个容器里依次跑，
# 逐块报 PASS / FAIL / SKIP。bash -n 只能查语法，这里是真跑一遍：
# 包名对不对、sed 改完源能不能用、文件操作行不行，都能验出来。
#
# 容器用独立的 podman 存储目录，不碰主机 ~/.local/share/containers/storage
# （那是 Kinoite 留下的坏库，db.sql 里还记着 /var/home 的老路径）。
#
# 容器里做的两处测试适配（只在容器里，不改 Wiki 原文）：
#   - 去掉行首的 sudo（容器里已经是 root）
#   - dnf install/swap/upgrade/group install 后面补 -y（容器里没人按 y）
#   - 先建一套中文 Home 目录当夹具（mv 那节的前置条件）
#
# SKIP 的块（测不了，按原文保留，用户说这类他都实测过）：
#   - 占位符：软件包路径、代理地址、<...>、your username、改成需要的名字
#   - 交互编辑器：vim / vi / nano（容器里没法交互改文件）
#   - 主机专属：grub2-mkconfig、dracut、plymouth、timedatectl、systemctl、
#     hostnamectl、localectl、setfont、greetd、/etc/default/grub、/boot/grub2
#   - flatpak：容器里没装、也不适合装，留真机测
#   - 纯文字块：写在 ```bash 里但其实是清单/说明的
set -u
cd "$(dirname "$0")"

IMAGE="docker.io/library/fedora:45"
PODMAN_ROOT="$HOME/.local/share/containers/wiki-test"
PODMAN_RUNROOT="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/containers/wiki-test"
PODMAN=(podman --root "$PODMAN_ROOT" --runroot "$PODMAN_RUNROOT")

say()  { printf '%s\n' "$*"; }

# ---------- 目标文件 ----------
TARGETS=()
for a in "$@"; do TARGETS+=("$a"); done
if [ "${#TARGETS[@]}" -eq 0 ]; then
    mapfile -d '' -t _t1 < <(git diff --name-only -z HEAD)
    mapfile -d '' -t _t2 < <(git ls-files --others --exclude-standard -z)
    TARGETS=()
    for f in "${_t1[@]}" "${_t2[@]}"; do
        case "$f" in *.md) TARGETS+=("$f") ;; esac
    done
    mapfile -t TARGETS < <(printf '%s\n' "${TARGETS[@]}" | sort -u)
fi
if [ "${#TARGETS[@]}" -eq 0 ]; then
    say "没有改动的 .md 文件，传文件名再测。"
    exit 0
fi

# ---------- 镜像 ----------
if ! "${PODMAN[@]}" image exists "$IMAGE" >/dev/null 2>&1; then
    say "拉镜像 $IMAGE ..."
    "${PODMAN[@]}" pull "$IMAGE" || { say "FAIL: 镜像拉不下来"; exit 1; }
fi

# ---------- 抽块 + 分类（python） ----------
PYEXTRACT=$(cat <<'PY'
import re, sys
KNOWN = set("""cd mv cp sudo dnf rpm echo export mkdir rm ln cat chmod tee grep sed awk
fc-cache xdg-user-dirs-update flatpak systemctl timedatectl localectl hostnamectl
vim vi nano git curl wget tar find ls pwd touch source bash python3 usermod
plymouth-set-default-theme dracut grub2-mkconfig setfont snapper btrfs gsettings
kwriteconfig6 qdbus6 journalctl reboot poweroff shutdown mount umount swapon mkswap
dd sync sleep killall pkill pgrep ps top htop btop ncdu du df free uname whoami id
hostname date clear man su runuser env printenv which type command test if then else
elif fi for while do done case esac function return exit trap wait jobs bg fg disown
history alias unalias shopt set unset readonly local declare typeset let expr printf
read getopts shift eval exec time coproc select until true false xargs sort uniq head
tail wc cut tr diff patch sha256sum md5sum gpg openssl ssh scp rsync mount lsblk blkid
fdisk parted mkfs ostree rpm-ostree bootc loginctl busctl gdbus nmcli ip ss netstat
ping dig nslookup host aria2c yt-dlp ffmpeg mpv vlc zsh fish tmux screen
podman docker dnf5 microdnf yum apt apt-get apk pacman yay paru zypper emerge
brew choco winget snap nix-env guix home-manager""".split())
PLACEHOLDER = re.compile(r"软件包路径|代理地址|your username|改成需要的名字|<[^>\n]{1,60}>")
INTERACTIVE = re.compile(r"^\s*(sudo\s+)?(vim?|nvim|nano|emacs)\b", re.M)
HOSTONLY = re.compile(r"grub2?-mkconfig|\bdracut\b|plymouth|timedatectl|\bsystemctl\b|hostnamectl|localectl|\bsetfont\b|greetd|/etc/default/grub|/boot/grub2|\breboot\b|\bshutdown\b|\bmodprobe\b")
FLATPAK = re.compile(r"\bflatpak\b")
PROSE = re.compile(r"^([A-Za-z][A-Za-z0-9_.\-]*)\s+[\u4e00-\u9fff]", re.M)

def classify(block):
    if not block.strip():
        return "SKIP", "空块"
    if PLACEHOLDER.search(block):
        return "SKIP", "含占位符"
    for m in PROSE.finditer(block):
        if m.group(1) not in KNOWN:
            return "SKIP", "纯文字块"
    if INTERACTIVE.search(block):
        return "SKIP", "交互编辑器"
    if HOSTONLY.search(block):
        return "SKIP", "主机专属命令"
    if FLATPAK.search(block):
        return "SKIP", "flatpak 留真机测"
    return "RUN", ""

def transform(block):
    block = re.sub(r"^(\s*)sudo\s+", r"\1", block, flags=re.M)
    block = re.sub(r"\bdnf\s+(group\s+install|install|swap|upgrade|remove)\b(?!\s+-y)",
                   r"dnf \1 -y", block)
    return block

mdfile, outfile = sys.argv[1], sys.argv[2]
text = open(mdfile).read()
blocks = []
lines = text.split("\n")
i = 0
while i < len(lines):
    if re.match(r"^\s*```[Bb]ash\s*$", lines[i]):
        j = i + 1
        buf = []
        while j < len(lines) and not re.match(r"^\s*```\s*$", lines[j]):
            buf.append(lines[j])
            j += 1
        blocks.append("\n".join(buf))
        i = j + 1
    else:
        i += 1
runs = []
for idx, b in enumerate(blocks):
    st, why = classify(b)
    if st == "RUN":
        runs.append((idx, transform(b)))
    else:
        print(f"SKIP {idx} {why}")
print(f"RUN {len(runs)}")
with open(outfile, "w") as f:
    f.write("#!/bin/bash\nset +e\ncd ~\n")
    f.write("mkdir -p ~/公共 ~/文档 ~/模板 ~/音乐 ~/图片 ~/视频 ~/下载 ~/桌面\n")
    for idx, b in runs:
        f.write(f'echo "===BLOCK {idx} START==="\n')
        f.write(b + "\n")
        f.write(f'rc=$?\necho "===BLOCK {idx} EXIT:$rc==="\n')
    f.write("true\n")
PY
)

PYPARSE=$(cat <<'PY'
import re, sys
log = open(sys.argv[1]).read()
cur, buf, res = None, [], {}
for line in log.split("\n"):
    m = re.match(r"===BLOCK (\d+) START===", line)
    if m:
        cur, buf = int(m.group(1)), []
        continue
    m = re.match(r"===BLOCK (\d+) EXIT:(\d+)===", line)
    if m and cur is not None:
        res[cur] = (int(m.group(2)), buf)
        cur = None
        continue
    if cur is not None:
        buf.append(line)
fails = 0
for idx in sorted(res):
    rc, out = res[idx]
    if rc == 0:
        print(f"  块 {idx} PASS")
    else:
        fails += 1
        print(f"  块 {idx} FAIL（退出码 {rc}）")
        tail = [l for l in out if l.strip()][-12:]
        for l in tail:
            print(f"      {l}")
print(f"FAIL {fails}")
PY
)

TOTAL_FAIL=0
for f in "${TARGETS[@]}"; do
    case "$f" in Home.md|README.md|_Sidebar.md) continue ;; esac
    [ -f "$f" ] || continue
    say "=== $f ==="
    WORK=$(mktemp -d)
    SCRIPT="$WORK/test.sh"
    EXTRACT_OUT=$(python3 - "$f" "$SCRIPT" <<<"$PYEXTRACT")
    RUN_N=$(printf '%s\n' "$EXTRACT_OUT" | sed -n 's/^RUN //p')
    printf '%s\n' "$EXTRACT_OUT" | grep '^SKIP' | sed 's/^/  /'
    if [ "${RUN_N:-0}" = "0" ]; then
        say "  无可跑的块"
        rm -rf "$WORK"
        continue
    fi
    say "  跑 $RUN_N 个块（容器 $IMAGE）..."
    LOG="$WORK/out.log"
    if ! "${PODMAN[@]}" run --rm -v "$SCRIPT:/tmp/wiki-test.sh:ro,z" "$IMAGE" \
            bash /tmp/wiki-test.sh >"$LOG" 2>&1; then
        say "  FAIL: 容器没跑起来，看 $LOG"
        TOTAL_FAIL=1
        rm -rf "$WORK"
        continue
    fi
    PARSE_OUT=$(python3 - "$LOG" <<<"$PYPARSE")
    printf '%s\n' "$PARSE_OUT"
    F=$(printf '%s\n' "$PARSE_OUT" | sed -n 's/^FAIL //p')
    [ "${F:-0}" != "0" ] && TOTAL_FAIL=1
    rm -rf "$WORK"
done

if [ "$TOTAL_FAIL" -ne 0 ]; then
    say "结果：有 FAIL，上面是清单。"
    exit 1
else
    say "结果：跑过的块都通过了（SKIP 的按原文保留）。"
    exit 0
fi
