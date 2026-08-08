# review-agents

Subagent สองตัวสำหรับงานรีวิวและ refactor รันใน isolated worktree (`isolation: worktree`)
เพื่อไม่ปนกับ working tree หลัก

## Agents

| เรียกใช้ | ทำอะไร |
|---|---|
| `@review-agents:code-reviewer` | รีวิวโค้ดหา bug และความเสี่ยง อ่านอย่างเดียว ห้ามแก้ไฟล์ ตรวจตาม `references/review-checklist.md` |
| `@review-agents:refactor-worker` | รับงาน refactor/เพิ่มฟังก์ชันทีละ 1 unit ที่ขอบเขตและนิยามเสร็จชัดเจน แก้ไฟล์ได้ ต้องรันเทสต์เขียวก่อนจบงาน |

`code-reviewer` ใช้ checklist ร่วมกับ plugin `pr-workflow` ผ่านไฟล์เดียวกัน — แก้ที่
`shared/review-checklist.md` ของ marketplace repo ที่เดียวพอ
