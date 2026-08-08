# pr-workflow

Skills สำหรับ flow "ตรวจ → เทสต์ → commit → เปิด PR → รีวิว PR" ใช้ได้กับ TypeScript/Node
project ทั่วไป (ไม่ผูกกับ repo ใดโดยเฉพาะ)

## Skills

| เรียกใช้ | ทำอะไร |
|---|---|
| `/pr-workflow:ship "<pr-title>"` | รีวิว diff ปัจจุบันตาม checklist → รันเทสต์ → ถ้าเขียวทั้งหมด commit + เปิด PR |
| `/pr-workflow:review-pr <pr-number>` | รีวิว PR ที่เปิดแล้วเชิงลึก (อ่านไฟล์เต็ม ไม่ใช่แค่ diff) สรุปผลใน terminal 🔴/🟡/🔵 |
| `/pr-workflow:ship-and-review "<pr-title>"` | รัน `ship` ต่อด้วย `review-pr` เป็น flow เดียว |

ทั้งสาม skill อ่าน checklist ร่วมจาก `references/review-checklist.md` (baseline ทั่วไป
สำหรับ TS/Node — ถ้า project มี `CLAUDE.md` ของตัวเอง จะยึดของ project เป็นหลักก่อนเสมอ)

ไม่มี skill ตัวไหนโพสต์ comment / approve / merge / close กลับขึ้น GitHub — รายงานผลใน
terminal เท่านั้น
