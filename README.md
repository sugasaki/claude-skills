# AI Agent Skills

PC 間で共有する AI エージェント用の共通設定リポジトリ。Claude Code を中心に、`AGENTS.md` 規約に対応した各種 AI エージェント（Codex / opencode など）で再利用する。

- `skills/` — スキル集（SKILL.md 形式のオープン規格。主に Claude Code が読む）
- `global/AGENTS.md` — 全プロジェクト・全エージェント共通の最小ルール（レビュー署名・PR運用など）
- `install.sh` — 上記を各エージェントに配線するスクリプト（冪等・非破壊）

## 含まれるスキル

| スキル名 | 説明 |
|---|---|
| `maintainable-project-guide` | 長期的な保守性を最優先にしたプロジェクトのための `CLAUDE.md` / `AGENTS.md` 生成ガイド |
| `gh-review-signature` | GitHub PR review / comment 投稿時のレビュアー署名ルール |
| `frontend-design` | 意図的なデザインパス用のガイド（opt-in。通常の画面実装では発火しない） |

## セットアップ（各 PC で 2 コマンド）

```bash
git clone https://github.com/sugasaki/ai-agent-skills.git ~/Github/ai-agent-skills
~/Github/ai-agent-skills/install.sh
```

clone 先はどこでもよい（`install.sh` は自分の場所を基準に配線する）。実行内容:

- `~/.claude/skills/<スキル>` → `skills/<スキル>` のシンボリックリンク（Claude Code 全プロジェクトで有効）
- `~/.claude/CLAUDE.md` / `~/.codex/AGENTS.md` / `~/.config/opencode/AGENTS.md` → `global/AGENTS.md`
  （該当エージェントがインストール済みで、ファイル未作成の場合のみ。**既存の実体ファイルは上書きしない**）

## 更新の反映

スキル本文の変更はシンボリックリンク経由で自動反映される。各 PC でやることは pull だけ:

```bash
git -C ~/Github/ai-agent-skills pull && ~/Github/ai-agent-skills/install.sh
```

（`install.sh` の再実行は新しいスキルが増えたときのリンク張りのため。冪等なので毎回実行してよい）

## 使い方

Claude Code 上でスキル名で呼び出す（例）:

```
/maintainable-project-guide
```

または、新規プロジェクトで「このプロジェクトの CLAUDE.md と AGENTS.md を生成して」と依頼する。

## スキルを追加するには

1. `skills/<新スキル名>/SKILL.md` を作成（frontmatter に `name` / `description`）
2. commit → push
3. 各 PC で上記「更新の反映」を実行

## 関連

- 新規プロジェクトの雛形: [claude-code-project-template](https://github.com/sugasaki/claude-code-project-template)
- プロジェクト固有のスキルは各リポジトリの `.claude/skills/` にコミットする（このリポジトリには汎用のものだけ置く）
