# ns-claude-plugins

Claude Code plugin marketplace ของทีม Neversitup — ดึงมาจาก skill/agent/hook ที่ใช้จริง
ใน [`01-ns-lab-checkout-service-solution`](https://github.com/Neversitup-Software/01-ns-lab-checkout-service-solution)
(Bootcamp Lab B) แล้วตัด coupling กับ repo นั้นออก ใช้ได้กับ TypeScript/Node project ทั่วไป

## ติดตั้ง

```
/plugin marketplace add taweewat-tk/ns-claude-plugins
/plugin install pr-workflow@ns-claude-plugins
/plugin install review-agents@ns-claude-plugins
/plugin install ts-quality-hooks@ns-claude-plugins
```

หรือทดสอบจาก local path ก่อน push:

```
/plugin marketplace add /path/to/ns-claude-plugins
```

## Plugins

| Plugin | มีอะไรบ้าง | เรียกใช้ |
|---|---|---|
| [`pr-workflow`](plugins/pr-workflow) | skills `ship`, `review-pr`, `ship-and-review` | `/pr-workflow:ship`, `/pr-workflow:review-pr`, `/pr-workflow:ship-and-review` |
| [`review-agents`](plugins/review-agents) | agents `code-reviewer`, `refactor-worker` | `@review-agents:code-reviewer`, `@review-agents:refactor-worker` |
| [`ts-quality-hooks`](plugins/ts-quality-hooks) | hooks: typecheck guard ก่อน commit, prettier หลังแก้ไฟล์ | เปิดใช้งานอัตโนมัติหลัง `/plugin install` (ต้อง `/plugin enable ts-quality-hooks` เพราะ default ปิดไว้) |

รายละเอียดของแต่ละ plugin อยู่ใน README ของ plugin นั้น ๆ

## Checklist ที่ใช้ร่วมกัน

`pr-workflow` และ `review-agents` อ่าน checklist เดียวกันจาก
[`shared/review-checklist.md`](shared/review-checklist.md) ผ่าน symlink ที่
`plugins/*/references/review-checklist.md` — แก้ไฟล์เดียวใน `shared/` พอ

## พัฒนา / ทดสอบ

```
claude plugin validate .            # ตรวจ marketplace.json + plugin.json ทุกตัว
claude plugin validate . --strict   # เข้มกว่า — ฟ้อง field ที่ไม่รู้จักด้วย
```

ดูกติกาการแก้ไฟล์ในนี้เพิ่มเติมที่ [`CLAUDE.md`](CLAUDE.md)
