# CLAUDE.md

คำแนะนำสำหรับ Claude Code เวลาทำงานใน repo นี้

## repo นี้คืออะไร

`ns-claude-plugins` เป็น **Claude Code plugin marketplace** — ไม่ใช่ application code
โครงสร้างคือ `.claude-plugin/marketplace.json` ที่ root ชี้ไปยัง plugin แต่ละตัวใน
`plugins/*` ตาม [Claude Code plugin marketplace spec](https://code.claude.com/docs/en/plugin-marketplaces.md)

Content ต้นทางถูกดึงมาจาก `.claude/` ของ `01-ns-lab-checkout-service-solution`
(Bootcamp Lab B) — **repo นี้คือ upstream ของตอนนี้** ถ้าจะแก้ skill/agent/hook
ให้แก้ที่นี่ก่อน แล้วค่อยตัดสินใจว่าจะ sync กลับ lab นั้นไหม (lab เดิมมีสำเนา
เก่าเก็บไว้ที่ `.claude/` ของมันเอง ไม่ sync กันอัตโนมัติ)

## กติกาเวลาแก้ plugin ในนี้

1. **path ในไฟล์ skill/agent ต้องใช้ `${CLAUDE_PLUGIN_ROOT}` เสมอ** ห้ามอ้าง path
   สัมพัทธ์กับ project root (เช่น `docs/foo.md`) — plugin ต้องทำงานได้ใน repo
   ปลายทางใด ๆ ไม่ใช่แค่ repo ต้นทางที่ดึงมา
2. **sibling component ในปลั๊กอินเดียวกันอ้างชื่อแบบ namespaced เสมอ**
   เช่น `Skill(pr-workflow:ship)` ไม่ใช่ `Skill(ship)` — ยืนยันจาก official plugin
   `claude-security` ที่ใช้ `Workflow(claude-security:scan)` / `Agent(claude-security:...)`
   กับ component ของตัวเอง
3. **`model`/`effort` ใน plugin SKILL.md ให้ระวัง** — สำรวจ plugin ที่ Anthropic ship
   จริง (31 skills) ไม่มีตัวไหนใช้ field นี้เลยสักตัว มีแต่ agents ที่ใช้ (`model` 23
   ครั้ง, `effort` 7 ครั้ง) ก่อน commit ให้รัน `claude plugin validate . --strict`
   เสมอ ถ้าโดนฟ้อง unrecognized field ให้ถอดออกจาก skill แล้วย้าย logic ไป agent แทน
4. **`shared/review-checklist.md` เป็นไฟล์จริงไฟล์เดียว** — `plugins/pr-workflow/references/`
   และ `plugins/review-agents/references/` เป็น symlink ชี้กลับมา แก้ที่ `shared/`
   ที่เดียวพอ (ถ้า clone บนเครื่องที่ไม่รองรับ symlink ให้ copy แทนแล้วหมายเหตุว่า
   ต้อง sync มือ)
5. **bump `version` ใน `plugin.json` ทุกครั้งที่แก้เนื้อ plugin** — ถ้าไม่ bump
   ผู้ใช้ที่ install ไปแล้วจะไม่เห็นการอัปเดตจนกว่าจะ refresh ด้วยวิธีอื่น
6. **hooks ต้อง degrade อย่างเงียบ ๆ เมื่อ repo ปลายทางไม่มี dependency ที่ hook
   ต้องการ** (เช่นไม่มี `jq`, ไม่มี npm script `typecheck`, ไม่ได้ใช้ prettier) —
   ห้ามให้ hook บล็อกงานของ repo ที่ไม่เข้าเงื่อนไขที่ hook ออกแบบมา

## ตรวจก่อน commit

```bash
claude plugin validate .
claude plugin validate . --strict
```

แล้วทดสอบ install จาก local path ตาม README.md ก่อน push จริง
