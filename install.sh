#!/usr/bin/env bash
# ai-agent-skills を各エージェントに配線する(冪等・非破壊)。
# 使い方: clone した場所で ./install.sh を実行するだけ。clone 先はどこでもよい。
#   - Claude Code: ~/.claude/skills/<skill> → skills/<skill> のシンボリックリンク
#   - 共通ルール:  ~/.claude/CLAUDE.md / ~/.codex/AGENTS.md / ~/.config/opencode/AGENTS.md
#                  → global/AGENTS.md (該当エージェントが存在し、ファイル未作成の場合のみ)
# 既存の「実体ファイル/ディレクトリ」は決して上書きしない(skipして報告)。
# リンク切れシンボリックリンク(旧 claude-skills 時代の残骸など)は掃除する。
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo "ai-agent-skills: $REPO_DIR"

# ---- 1. Claude Code: ユーザーレベルスキル ----
CLAUDE_SKILLS="$HOME/.claude/skills"
mkdir -p "$CLAUDE_SKILLS"

# リンク切れの掃除
for link in "$CLAUDE_SKILLS"/*; do
  [ -L "$link" ] && [ ! -e "$link" ] && { echo "  掃除(リンク切れ): $link"; rm "$link"; }
done

for skill_dir in "$REPO_DIR"/skills/*/; do
  skill_dir="${skill_dir%/}"
  name="$(basename "$skill_dir")"
  target="$CLAUDE_SKILLS/$name"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "  skip(実体あり): $target"
  else
    ln -sfn "$skill_dir" "$target"
    echo "  link: ~/.claude/skills/$name"
  fi
done

# ---- 2. 共通ルール(global/AGENTS.md)を各エージェントへ ----
link_global() {
  local target="$1"
  local src="$REPO_DIR/global/AGENTS.md"
  if [ -L "$target" ] && [ ! -e "$target" ]; then
    rm "$target"  # リンク切れは掃除して張り直す
  fi
  if [ -e "$target" ]; then
    if [ "$(readlink "$target" 2>/dev/null || true)" = "$src" ]; then
      echo "  ok(既に配線済み): $target"
    else
      echo "  skip(実体あり): $target ← 統合するなら手動で"
    fi
  else
    mkdir -p "$(dirname "$target")"
    ln -s "$src" "$target"
    echo "  link: $target"
  fi
}

link_global "$HOME/.claude/CLAUDE.md"                      # Claude Code (全プロジェクト共通メモリ)
[ -d "$HOME/.codex" ] && link_global "$HOME/.codex/AGENTS.md"              # Codex CLI
[ -d "$HOME/.config/opencode" ] && link_global "$HOME/.config/opencode/AGENTS.md"  # opencode

echo "完了。更新の取り込みは: git -C $REPO_DIR pull && $REPO_DIR/install.sh"
