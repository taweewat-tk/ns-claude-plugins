# ts-quality-hooks

Hooks สองตัวสำหรับ TypeScript/Node project ที่ใช้ npm

| Hook | Trigger | ทำอะไร |
|---|---|---|
| `guard-commit.sh` | `PreToolUse` matcher `Bash` | ถ้าคำสั่งมี `git commit` จะรัน `npm run typecheck` ก่อน — ถ้าแดง บล็อก commit (`exit 2`) |
| `format.sh` | `PostToolUse` matcher `Edit\|Write` | รัน `prettier --write` บนไฟล์ `.ts`/`.js`/`.json` ที่เพิ่งถูกแก้ |

## Degrade อย่างปลอดภัย

ทั้งสอง hook เช็คก่อนทำงานเสมอ ว่า repo ปลายทางมี `jq`, มี `package.json`, และมี
npm script `typecheck` (สำหรับ `guard-commit.sh`) หรือมี prettier ติดตั้งอยู่แล้ว
(สำหรับ `format.sh`, ใช้ `npx --no-install` กันไม่ให้ดาวน์โหลด prettier มาใช้ทุกครั้งที่
แก้ไฟล์) — ถ้าเงื่อนไขไม่ครบ hook จะผ่านเงียบ ๆ (`exit 0`) ไม่บล็อกอะไรทั้งสิ้น

## หมายเหตุ

`defaultEnabled: false` — เพราะ hook เป็น side effect ที่รันทุกครั้งที่มีการเรียก
`Bash`/`Edit`/`Write` ผู้ใช้ต้องเปิดเองด้วย `/plugin enable ts-quality-hooks`
