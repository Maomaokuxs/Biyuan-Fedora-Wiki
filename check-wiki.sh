#!/usr/bin/env bash
# check-wiki.sh -- Fedora Wiki 快速检查
#
# 用法（在仓库根目录跑）：
#   bash check-wiki.sh            只查改过的文件（git 改动 + 未跟踪的 .md）
#   bash check-wiki.sh 文件...    只查给定的文件
#   bash check-wiki.sh --all      全库查 markdownlint（现有 200 多处旧违规会报出来）
#
# 查五样，FAIL 任一项不为 0 就退出 1：
#   1. markdownlint 默认规则（DavidAnson 0.63.1 对应的规则，行宽 80）
#   2. 全库内链 0 断链（按相对路径归一化）
#   3. 导航一致：Home.md / README.md / _Sidebar.md 列的正文页一致
#   4. 模板头：正文页首行是 # 标题，前 10 行里有 适用 / 最后验证 / 状态
#   5. bash 语法：目标文件里的 ```bash 块过 bash -n（维护规矩 2026-12-09：
#      每次维护后扫一遍改过的命令，语法先过 bash -n，语义再人工对照实测核对，
#      别像 2026-12-09 那次把 sed 匹配改成 .* 吃掉路径后缀）
# WARN 不影响退出码：导航里没有的孤儿页、全库旧违规数。
set -u
cd "$(dirname "$0")"

FAIL=0
WARN=0
say()  { printf '%s\n' "$*"; }
fail() { say "FAIL: $*"; FAIL=1; }
warn() { say "WARN: $*"; WARN=1; }

# ---------- 目标文件 ----------
ALL=0
TARGETS=()
for a in "$@"; do
    case "$a" in
        --all) ALL=1 ;;
        *) TARGETS+=("$a") ;;
    esac
done
if [ "$ALL" -eq 1 ]; then
    mapfile -t TARGETS < <(git ls-files '*.md' | grep -v '^Home\.md$' | grep -v '^README\.md$' | grep -v '^_Sidebar\.md$'; true)
elif [ "${#TARGETS[@]}" -eq 0 ]; then
    # git -z 输出按 NUL 分隔，文件名带中文、空格也不会被拆错
    mapfile -d '' -t _t1 < <(git diff --name-only -z HEAD)
    mapfile -d '' -t _t2 < <(git ls-files --others --exclude-standard -z)
    TARGETS=()
    for f in "${_t1[@]}" "${_t2[@]}"; do
        case "$f" in *.md) TARGETS+=("$f") ;; esac
    done
    mapfile -t TARGETS < <(printf '%s\n' "${TARGETS[@]}" | sort -u)
fi
if [ "${#TARGETS[@]}" -eq 0 ]; then
    say "没有改动的 .md 文件，传文件名或加 --all 再查。"
    exit 0
fi
say "查 ${#TARGETS[@]} 个文件：${TARGETS[*]}"

# ---------- 1. markdownlint ----------
if command -v npx >/dev/null 2>&1; then
    LINT_OUT=$(npx -y markdownlint-cli@0.44.0 "${TARGETS[@]}" 2>&1)
    LINT_RC=$?
    if [ "$LINT_RC" -ne 0 ]; then
        say "$LINT_OUT"
        fail "markdownlint 有违规，上面是清单（长命令用 \\ 续行、长链接单独成行、图片加 alt）"
    else
        say "OK: markdownlint 0 违规"
    fi
else
    warn "没找到 npx，跳过 markdownlint"
fi

# ---------- 2. 全库内链 ----------
LINK_OUT=$(python3 - <<'PY'
import os, pathlib, re
bad, total = [], 0
for p in sorted(pathlib.Path(".").rglob("*.md")):
    for m in re.finditer(r"\[[^\]]*\]\(([^)]+)\)", p.read_text(errors="ignore")):
        u = m.group(1).split("#")[0]
        if u.startswith("http") or not u.endswith(".md"):
            continue
        total += 1
        if not pathlib.Path(os.path.normpath(str(p.parent / u))).exists():
            bad.append(f"{p} -> {u}")
print(f"links={total} broken={len(bad)}")
for b in bad:
    print("BROKEN " + b)
PY
)
say "$LINK_OUT"
echo "$LINK_OUT" | grep -q '^links=.* broken=0$' || fail "内链有断链，上面是清单"

# ---------- 3. 导航一致 + 孤儿页 ----------
NAV_OUT=$(python3 - <<'PY'
import pathlib, re
def pages(f):
    s = set()
    for m in re.finditer(r"\[[^\]]*\]\(([^)]+\.md)\)", pathlib.Path(f).read_text(errors="ignore")):
        u = m.group(1).split("#")[0]
        if u.startswith("http") or u in ("README.md", "Home.md"):
            continue
        s.add(u)
    return s
home, readme, side = pages("Home.md"), pages("README.md"), pages("_Sidebar.md")
for name, a, b in (("Home vs README", home, readme),
                   ("Home vs _Sidebar", home, side)):
    if a != b:
        print(f"NAV-DIFF {name} only-first={sorted(a-b)} only-second={sorted(b-a)}")
content = {str(p) for p in pathlib.Path(".").rglob("*.md")
           if p.name not in ("Home.md", "README.md", "_Sidebar.md")}
orphans = sorted(content - home)
print(f"nav={len(home)} content={len(content)} orphans={len(orphans)}")
for o in orphans:
    print("ORPHAN " + o)
PY
)
say "$NAV_OUT"
echo "$NAV_OUT" | grep -q '^NAV-DIFF' && fail "Home / README / _Sidebar 列的页面不一致，上面是差异"
if echo "$NAV_OUT" | grep -q '^ORPHAN'; then
    warn "有孤儿页（正文存在但导航没列），上面是清单"
fi

# ---------- 4. 模板头 ----------
for f in "${TARGETS[@]}"; do
    case "$f" in Home.md|README.md|_Sidebar.md) continue ;; esac
    [ -f "$f" ] || continue
    first=$(head -n 1 "$f")
    case "$first" in
        "# "*) ;;
        *) fail "$f 首行不是 # 标题：$first" ;;
    esac
    head -n 10 "$f" | grep -q '适用：'   || fail "$f 缺少 适用："
    head -n 10 "$f" | grep -qE '最后(验证|整理)：' || fail "$f 缺少 最后验证："
    head -n 10 "$f" | grep -q '状态：'   || fail "$f 缺少 状态："
done
say "OK: 模板头已查"

# ---------- 5. bash 语法 ----------
say "--- bash 语法 ---"
BASH_FAIL=0
for f in "${TARGETS[@]}"; do
    case "$f" in Home.md|README.md|_Sidebar.md) continue ;; esac
    [ -f "$f" ] || continue
    BASH_OUT=$(python3 - "$f" <<'PY'
import os, re, subprocess, sys, tempfile
txt = open(sys.argv[1]).read()
bad = 0
for i, b in enumerate(re.findall(r"```[Bb]ash\n(.*?)```", txt, re.S)):
    with tempfile.NamedTemporaryFile("w", suffix=".sh", delete=False) as fh:
        fh.write(b)
        fn = fh.name
    r = subprocess.run(["bash", "-n", fn], capture_output=True, text=True)
    os.unlink(fn)
    if r.returncode:
        print(f"  {sys.argv[1]} bash 块 {i}: {r.stderr.strip()}")
        bad += 1
print(bad)
PY
)
    N=$(printf '%s\n' "$BASH_OUT" | tail -n 1)
    if [ "$N" != "0" ]; then
        printf '%s\n' "$BASH_OUT" | head -n -1
        BASH_FAIL=1
    fi
done
if [ "$BASH_FAIL" -eq 0 ]; then
    say "OK: bash 语法已查"
else
    fail "bash 语法有问题，上面是清单"
fi

# ---------- 汇总 ----------
if [ "$FAIL" -ne 0 ]; then
    say "结果：有 FAIL，修完再提交。"
    exit 1
elif [ "$WARN" -ne 0 ]; then
    say "结果：通过，有 WARN（孤儿页 / 跳过的检查），不影响提交。"
    exit 0
else
    say "结果：全部通过。"
    exit 0
fi
