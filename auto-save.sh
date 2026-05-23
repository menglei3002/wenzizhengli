#!/bin/bash
# 全局自动存档脚本 —— 扫描所有 git 仓库，有改动就 commit

# 扫描的根目录（按需修改）
SCAN_DIRS=(
    "D:/AI"
)

commit_repo() {
    local repo="$1"
    cd "$repo" || return
    # 跳过没有 .git 的目录
    [ -d ".git" ] || return
    # 有改动才提交
    if ! git diff --quiet 2>/dev/null || ! git diff --cached --quiet 2>/dev/null || [ -n "$(git ls-files --others --exclude-standard)" ]; then
        git add -A
        git commit -m "自动存档 $(date '+%Y-%m-%d %H:%M')" --allow-empty-message 2>/dev/null
    fi
}

# 扫描指定目录下的所有 git 仓库（深度 4 层）
for dir in "${SCAN_DIRS[@]}"; do
    [ -d "$dir" ] || continue
    while IFS= read -r -d '' repo; do
        [[ "$repo" == *"/.git" ]] && commit_repo "$(dirname "$repo")"
    done < <(find "$dir" -maxdepth 4 -name ".git" -type d -print0 2>/dev/null)
done
