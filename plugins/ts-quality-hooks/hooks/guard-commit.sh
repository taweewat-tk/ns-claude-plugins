#!/usr/bin/env bash
# PreToolUse (matcher: Bash): ถ้าเป็นคำสั่ง git commit ให้เช็ค typecheck ก่อน
# ถ้า repo ปลายทางไม่มี jq / package.json / npm script "typecheck" ให้ผ่านเงียบ ๆ (ไม่บล็อก)
command -v jq >/dev/null 2>&1 || exit 0
cmd=$(jq -r '.tool_input.command // empty' 2>/dev/null)
echo "$cmd" | grep -q "git commit" || exit 0

[ -f package.json ] || exit 0
command -v npm >/dev/null 2>&1 || exit 0
jq -e '.scripts.typecheck' package.json >/dev/null 2>&1 || exit 0

if ! npm run typecheck >/dev/null 2>&1; then
  echo "typecheck ไม่ผ่าน — แก้ให้เขียวก่อนค่อย commit" >&2
  exit 2   # exit 2 = บล็อก + ส่งเหตุผลให้ Claude อ่าน
fi
exit 0
