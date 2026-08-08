# Review Checklist — Code Review Gate

เกณฑ์รีวิวทั่วไปที่ skill `ship` / `review-pr` (plugin `pr-workflow`) และ agent
`code-reviewer` (plugin `review-agents`) ใช้เป็น **gate ก่อน merge**
ทุกข้อใน 🔴 ต้องผ่านครบ — ข้อเดียวไม่ผ่าน = ห้าม merge

> **อ่านก่อนเสมอ:** ถ้า project ที่กำลังรันมี `CLAUDE.md` หรือเอกสาร convention ของตัวเอง
> ให้ยึดของ project นั้นเป็นหลัก รายการด้านล่างเป็น baseline ทั่วไปสำหรับ TypeScript/Node
> — ใช้เสริมในจุดที่ project ไม่ได้เขียนไว้ ไม่ใช่มาทับของ project

> วิธีใช้: reviewer ไล่เช็คทีละข้อ อ้าง `path:line` ทุกครั้งที่ตก
> แล้วปิดท้ายด้วย verdict ตาม [template](#verdict-template) ข้างล่าง

---

## 🔴 Blocking — ห้าม merge จนกว่าจะแก้

### เงิน / ตัวเลขที่มีผลทางธุรกิจ
- [ ] **เงินต้องคำนวณผ่าน utility กลางของ project เสมอ ห้ามใช้ float ลอย ๆ กลางทาง**
      ถ้า project ใช้ integer cents (เช่น `src/lib/money.ts`) ห้าม `toFixed()` / `parseFloat()` / คูณหาร 100 เองนอก utility
- [ ] **ส่วนลด/discount ต้องถูก clamp ในช่วงที่ถูกต้อง** (เช่น `[0, subtotal]`) — ถ้ามีการ clamp ซ้ำหลายชั้นเพื่อ defense in depth ห้ามตัดชั้นใดชั้นหนึ่งออกเพราะดู "ซ้ำซ้อน"
- [ ] **ภาษี/ค่าธรรมเนียมคิดบนฐานที่ถูกต้องตาม spec** (เช่น subtotal − discount ไม่ใช่ subtotal ดิบ)

### Concurrency
- [ ] **check-then-act ที่คร่อม `await` ต้องอยู่ใต้ lock/mutex ของ project**
      ถ้ามีโค้ด `get → ตรวจ → put` โดยมี `await` คั่นกลาง แล้วไม่มีการล็อก = race condition
- [ ] **ทรัพยากรที่จำกัด (สต็อก, quota, balance) ห้ามติดลบหรือเกินขอบเขตในทุกกรณี** รวมถึงตอนยิงพร้อมกัน
- [ ] **อย่า "optimize" กลไก async ที่จงใจทำให้ concurrency bug เผยตัว** (เช่น store ที่ await ทุก get/put) ให้กลายเป็น sync ธรรมดา — มันจะกลบบั๊กแทนที่จะเผยให้เห็น

### Checkout / Idempotency (ถ้ามี flow แบบนี้ใน project)
- [ ] **บันทึก idempotency key หลังงานสำเร็จเท่านั้น** ถ้าบันทึกก่อน attempt ที่ fail จะ retry ไม่ได้อีกเลย
- [ ] **key ซ้ำ → คืนผลลัพธ์เดิม และห้ามทำ side effect ซ้ำ** (เช่น จองสต็อกซ้ำ, เก็บเงินซ้ำ)
- [ ] **ถ้าขั้นตอนกลางทางล้มเหลว ต้อง rollback สิ่งที่ทำไปแล้วก่อน throw** ไม่ปล่อยให้รั่วค้าง
- [ ] **ลำดับขั้นตอนของ flow หลักต้องไม่สลับ** ตามที่ spec/CLAUDE.md ของ project กำหนด

### ความปลอดภัย
- [ ] **ห้าม secret / credential / token ใด ๆ อยู่ในดิฟฟ์**
- [ ] **input จาก request ภายนอกต้องถูก validate ก่อนใช้งาน**
- [ ] **ไม่ log ข้อมูล sensitive** (token, password hash, payload เต็ม ๆ, PII)

### CI
- [ ] typecheck/lint ของ project เขียว (strict mode — ห้ามใช้ `any` / `@ts-ignore` กลบปัญหาแทนการแก้)
- [ ] เทสต์ทั้งหมดเขียว รวมเทสต์ concurrency ถ้ามี

---

## 🟡 Should fix — ควรแก้ แต่ไม่บล็อก

- [ ] **ทุก endpoint/ฟังก์ชันใหม่ต้องมีเทสต์อย่างน้อย happy path + 1 edge case**
- [ ] **อะไรที่แตะ shared state ต้องมีเทสต์ concurrency** (เช่น `Promise.all` ยิงพร้อมกัน) ไม่ใช่แค่ sequential
- [ ] **ห้าม `forEach(async ...)`** — ใช้ `for..of` (ถ้าต้องเรียงลำดับ) หรือ `Promise.all` (ถ้าขนานได้)
      `forEach` ไม่ await callback ผลคือ error หายเงียบและลำดับพัง
- [ ] **error ต้องมี message ที่ actionable ไม่กลืน exception เงียบ ๆ** ห้าม `catch {}` เปล่า ๆ
- [ ] **error handling ตรงตาม convention ของ project** (เช่น throw plain `Error` แล้วให้ middleware แปลงเป็น HTTP response ที่ชั้นเดียว ไม่ใช่ปนกันหลายชั้น)
- [ ] **เวลาที่มีผลต่อ logic ควรฉีดผ่าน abstraction ที่ mock ได้** (เช่น `Clock` param) ห้ามเรียก `new Date()` ตรง ๆ กลาง logic ไม่งั้นเทสต์จะ deterministic ไม่ได้
- [ ] **การแก้เล็กที่สุดเท่าที่ทำให้ spec เป็นจริง** — refactor นอกขอบเขต / เปลี่ยนโครงสร้างที่ไม่เกี่ยวกับงานที่ทำ ควรแยก PR
- [ ] เทสต์ตรงกับเกณฑ์ผ่านที่ระบุไว้ใน issue/spec/`docs/ASSIGNMENTS.md` ของ project (ถ้ามี)

---

## 🔵 Nit — ข้อเสนอแนะ

- [ ] ฟอร์แมตแล้วตาม formatter ของ project (Prettier/ESLint ฯลฯ)
- [ ] ตัวแปรที่เป็นหน่วยเฉพาะ (เงิน, เวลา) ตั้งชื่อบอกหน่วยชัดเจน เช่น `subtotalCents`, `expiresAtMs`
- [ ] exported function ของ service มี JSDoc บอก `@throws` ให้ครบ
- [ ] ไม่มี `dist/`, `.DS_Store`, ไฟล์ scratch หลุดเข้า diff
- [ ] commit message สั้น ชัด บอก "ทำอะไร/ทำไม"

---

## Verdict template

```
🔴 Blocking (N)
  - path/to/file.ts:12 — <ปัญหา> → <วิธีแก้>

🟡 Should fix (N)
  - path/to/file.ts:34 — ...

🔵 Nit (N)
  - path/to/file.ts:56 — ...

Verdict: ✅ พร้อม merge / ❌ ยังไม่พร้อม — ติด <ข้อไหน>
```

---

## ตัวอย่างจาก Lab B (`checkout-service`)

ไฟล์นี้ถูกดึงต้นแบบมาจาก `docs/review-checklist.md` ของ
`01-ns-lab-checkout-service-solution` ตัวอย่างการ map เกณฑ์ทั่วไปด้านบนเข้ากับ
project จริงหนึ่งตัวมีดังนี้ (ใช้เป็นตัวอย่างประกอบ **ไม่ใช่กฎตายตัวของทุก project**):

- "เงินผ่าน utility กลาง" → `src/lib/money.ts` (`percentOf`, `addCents`) และ `taxOf` ใน `pricingService.ts`, ภาษี `TAX_BPS = 700`
- "check-then-act ใต้ lock" → `withLock('sku:<sku>')` ใน `inventoryService.reserve/release`, `withLock('idem:<key>')` ใน `orderService.checkout`
- "store แบบ async ที่จงใจไม่ optimize" → `src/repositories/asyncStore.ts` รอ `setTimeout(0)` ทุก `get`/`put`
- "idempotency key บันทึกหลังสำเร็จ" → `idempotencyStore.put()` อยู่หลัง `doCheckout()` คืนค่าใน `orderService`
- "ลำดับ flow หลักไม่สลับ" → resolve coupon → price cart → reserve → persist
- "error handling ชั้นเดียว" → services โยน plain `Error`, `src/middleware/errorHandler.ts` แปลงเป็น 400 ที่จุดเดียว
- "เวลาฉีดผ่าน abstraction" → `couponService.discountForCoupon` รับ `Clock` param, เทสต์ใช้ `fixedClock(iso)`

---

## หมายเหตุการดูแลไฟล์นี้

ไฟล์นี้เป็น **ต้นฉบับเดียว** อยู่ที่ `shared/review-checklist.md` ของ marketplace repo
`ns-claude-plugins` — plugin `pr-workflow` และ `review-agents` อ้างไฟล์นี้ผ่าน symlink ที่
`plugins/*/references/review-checklist.md` แก้ที่นี่ที่เดียวพอ ห้ามแก้ผ่าน symlink
โดยตรง (จะเห็นเหมือนแก้ไฟล์เดียวกันอยู่แล้ว แต่ให้ยึด path นี้เป็นจุดอ้างอิงหลัก)
