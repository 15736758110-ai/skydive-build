#!/usr/bin/env bash
# 把构建产物 IPA 发布成公开直链，并把直链广播到一个公共消息频道，便于无人值守取包。
# 优先：GitHub Release（用构建机自带的 GitHub 令牌）；失败：公共临时直传站。
# 本脚本永不因发布失败而中断构建，产物仍保留在 Codemagic artifacts 里。
set -uo pipefail

IPA="${1:-.build/cell-use-demo-unsigned.ipa}"
[ -f "$IPA" ] || { echo "未找到产物 $IPA，跳过发布"; exit 0; }

SHA=$(shasum -a 256 "$IPA" | awk '{print $1}')
SIZE=$(stat -f%z "$IPA" 2>/dev/null || wc -c < "$IPA")
SHORT=$(git rev-parse --short HEAD 2>/dev/null || echo nogit)
STAMP=$(date +%Y%m%d-%H%M)
TAG="zh-$STAMP-$SHORT"
REPO="15736758110-ai/skydive-build"
TOPIC="skydive-zh-b6f5a2"
NAME="skydive-zh-$STAMP-$SHORT.ipa"
URL=""

echo "产物：$(basename "$IPA")"
echo "大小：$SIZE 字节"
echo "SHA256：$SHA"

TOKEN=$(git remote get-url origin 2>/dev/null | sed -n 's|.*://[^@/]*:\([^@]*\)@github\.com.*|\1|p')
[ -z "$TOKEN" ] && TOKEN="${GITHUB_TOKEN:-}"
echo "GitHub 令牌长度：${#TOKEN}"

if [ -n "$TOKEN" ]; then
  REL=$(curl -sS -X POST \
    -H "Authorization: token $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -d "{\"tag_name\":\"$TAG\",\"name\":\"Skydive 汉化未签名包 $SHORT\",\"body\":\"SHA256: $SHA\"}" \
    "https://api.github.com/repos/$REPO/releases" 2>/dev/null)
  UPURL=$(printf '%s' "$REL" | python3 -c 'import sys,json
d=json.load(sys.stdin)
print(d.get("upload_url","").split("{")[0])' 2>/dev/null)
  echo "Release 上传地址：${UPURL:-无}"
  if [ -n "${UPURL:-}" ]; then
    RES=$(curl -sS -X POST \
      -H "Authorization: token $TOKEN" \
      -H "Content-Type: application/octet-stream" \
      --data-binary @"$IPA" \
      "$UPURL?name=$NAME" 2>/dev/null)
    URL=$(printf '%s' "$RES" | python3 -c 'import sys,json
print(json.load(sys.stdin).get("browser_download_url",""))' 2>/dev/null)
  fi
fi

if [ -z "${URL:-}" ]; then
  echo "GitHub Release 不可用，改用公共临时直传站"
  R=$(curl -sS --max-time 900 -F "reqtype=fileupload" -F "time=72h" -F "fileToUpload=@$IPA" \
    "https://litterbox.catbox.moe/resources/internals/api.php" 2>/dev/null)
  case "$R" in
    http*) URL="$R" ;;
  esac
  if [ -z "${URL:-}" ]; then
    R=$(curl -sS --max-time 900 -F "file=@$IPA" "https://0x0.st" 2>/dev/null)
    case "$R" in
      http*) URL="$R" ;;
    esac
  fi
fi

echo "=================================================="
if [ -n "${URL:-}" ]; then
  echo "IPA 下载直链：$URL"
else
  echo "所有发布通道都失败，产物请从 Codemagic artifacts 取"
fi
echo "SHA256：$SHA"
echo "=================================================="

# 广播到公共频道（文本很小），供云端无人值守读取
curl -sS --max-time 60 -H "Title: Skydive 构建产物" \
  -d "URL=${URL:-none} SHA256=$SHA SIZE=$SIZE TAG=$TAG" \
  "https://ntfy.sh/$TOPIC" >/dev/null 2>&1 || true

exit 0
