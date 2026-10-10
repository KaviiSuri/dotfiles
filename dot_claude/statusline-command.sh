#!/usr/bin/env bash
# Claude Code status line — mirrors robbyrussell oh-my-zsh theme

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
dir=$(basename "$cwd")
model=$(echo "$input" | jq -r '.model.display_name // ""')

# Git branch
branch=$(GIT_DIR="$cwd/.git" git --git-dir="$cwd/.git" --work-tree="$cwd" symbolic-ref --short HEAD 2>/dev/null \
  || GIT_DIR="$cwd/.git" git --git-dir="$cwd/.git" --work-tree="$cwd" rev-parse --short HEAD 2>/dev/null)

# Context remaining
remaining=$(echo "$input" | jq -r '.context_window.remaining_percentage // empty')

# Build output with ANSI colors (dimmed-friendly)
# ➜ dir  git:(branch)  model  ctx
printf "\033[1;32m➜\033[0m "
printf "\033[0;36m%s\033[0m" "$dir"

if [ -n "$branch" ]; then
  printf " \033[1;34mgit:(\033[0;31m%s\033[1;34m)\033[0m" "$branch"
fi

if [ -n "$model" ]; then
  printf "  \033[0;35m%s\033[0m" "$model"
fi

if [ -n "$remaining" ]; then
  printf "  \033[0;33mctx: %s%%\033[0m" "$(printf '%.0f' "$remaining")"
fi

printf "\n"
