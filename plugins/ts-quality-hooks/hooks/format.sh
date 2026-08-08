#!/usr/bin/env bash
# PostToolUse: format ไฟล์ที่เพิ่งถูกแก้ (รับ JSON ทาง stdin)
# ถ้า repo ปลายทางไม่มี jq หรือไม่มี prettier ติดตั้งอยู่แล้ว ให้ผ่านเงียบ ๆ
# (--no-install กัน npx ไปดาวน์โหลด prettier มาใช้ทุกครั้งที่แก้ไฟล์)
command -v jq >/dev/null 2>&1 || exit 0
file=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -z "$file" ] && exit 0
case "$file" in
  *.ts|*.js|*.json) npx --no-install prettier --write "$file" >/dev/null 2>&1 ;;
esac
exit 0
