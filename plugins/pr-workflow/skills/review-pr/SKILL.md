---
name: review-pr
description: รีวิว pull request ตามหมายเลขที่ระบุ แล้วสรุปผลใน terminal (ไม่โพสต์กลับ GitHub)
user-invocable: true
allowed-tools: Read, Grep, Glob, Bash(gh pr view:*), Bash(gh pr diff:*), Bash(gh pr checks:*)
argument-hint: pr-number
model: opus
effort: xhigh
---

รีวิว pull request หมายเลข "$1" (ถ้าไม่ได้ระบุมา ให้ถามผู้ใช้ก่อน ห้ามเดาหมายเลข)

ทำตามลำดับ:

1. ดูข้อมูล PR: `gh pr view $1`
2. ดู diff ทั้งหมด: `gh pr diff $1`
3. เปิดไฟล์ที่ถูกแก้แบบเต็มด้วย `Read`/`Grep`/`Glob` เพื่อดูบริบทรอบ ๆ ที่ diff ไม่แสดง — ห้ามรีวิวจาก diff เพียว ๆ
4. ตรวจ 4 แกน:
   - **ความถูกต้อง** — bug ชัดเจน, edge case, race condition, ลำดับการทำงานผิด
   - **Convention ของ repo** — ถ้า project มี `CLAUDE.md` หรือเอกสาร convention ให้ยึดของ project นั้นเป็นหลักก่อนเสมอ (เช่น กติกาเรื่องหน่วยเงิน, concurrency primitive, รูปแบบ error handling, หรือ "การแก้ต้องเล็กที่สุดเท่าที่ทำให้ spec เป็นจริง")
     **Read `${CLAUDE_PLUGIN_ROOT}/references/review-checklist.md` ก่อนรีวิวเสมอ** แล้วไล่เช็คตามทุกหมวดในไฟล์นั้นทีละข้อ (🔴 Blocking / 🟡 Should fix / 🔵 Nit) เป็น baseline เสริมในจุดที่ project ไม่ได้เขียนไว้ ห้ามใช้เกณฑ์จากความจำ ให้ยึดไฟล์ ณ ตอนรันเป็นฉบับจริงเสมอ
   - **ความปลอดภัย** — secret/token หลุดใน diff, input ที่ไม่ได้ validate
   - **เทสต์** — มีเทสต์ครอบการเปลี่ยนแปลงไหม ถ้า repo มี `docs/ASSIGNMENTS.md` หรือเกณฑ์ผ่านที่ระบุไว้ใน spec/issue ให้เทียบด้วย ถ้าไม่มีให้ข้ามข้อนี้ไปเงียบ ๆ
5. เช็คสถานะ CI: `gh pr checks $1` (ถ้า repo ไม่มี workflow ให้ข้ามข้อนี้ไปเงียบ ๆ ไม่ต้องรายงานเป็นปัญหา)
6. สรุปผลใน terminal จัดกลุ่มตามความรุนแรง พร้อมอ้าง `path:line` ทุกข้อ:
   - 🔴 **Blocking** — ต้องแก้ก่อน merge
   - 🟡 **Should fix** — ควรแก้ แต่ไม่บล็อก
   - 🔵 **Nit** — ข้อเสนอแนะเล็กน้อย
   - ปิดท้ายด้วย verdict สรุปสั้น ๆ ว่า PR นี้พร้อม merge หรือยัง

ข้อห้าม:
- ห้ามโพสต์ comment / approve / request-changes / merge / close กลับขึ้น GitHub — รายงานผลใน terminal เท่านั้น
- ห้ามแก้ไฟล์ใด ๆ ใน working tree — skill นี้อ่านอย่างเดียว
