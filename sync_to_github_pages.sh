#!/usr/bin/env bash
# hub/ 변경분(새 상품 items.json · 썸네일 · index.html)을 GitHub Pages 공개 저장소
# kjamie941-creator/anything-picks 로 미러링한다.
# 사용: bash hub/sync_to_github_pages.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
REMOTE="${HUB_PAGES_REMOTE:-https://github.com/kjamie941-creator/anything-picks.git}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

git clone --depth 1 -q "$REMOTE" "$TMP/repo"
# 저장소 루트 = hub/ 내용 (README.md 제외 전부 복사, .git 유지)
find "$TMP/repo" -mindepth 1 -maxdepth 1 ! -name .git -exec rm -rf {} +
cp -a "$HERE/." "$TMP/repo/"

cd "$TMP/repo"
if [ -z "$(git status --porcelain)" ]; then
  echo "[sync] 변경 없음 — GitHub Pages 최신 상태"
  exit 0
fi
git add -A
git -c user.name="kjamie941-creator" -c user.email="kjamie941@gmail.com" \
    commit -q -m "hub 갱신 $(date +%F)"
git push -q origin HEAD:main
echo "[sync] GitHub Pages 반영 완료: https://kjamie941-creator.github.io/anything-picks/"
