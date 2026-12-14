# ISM Digital Museum — Supabase Requirements & Test Evidence
**Шалгасан огноо:** 2026-12-14  
**Project:** `SWE334_ISMmuseum` / `eycvjafolcdyjrpjxxqh`  
**Stack:** React (Vite) + Supabase PostgreSQL / Auth / Storage + GitHub / Vercel

## 1. Assignment requirements ↔ implementation

| Даалгаврын Supabase шаардлага | Хэрэгжилт / баталгаажуулалт |
|---|---|
| PostgreSQL хүснэгт, PK, FK | 8 public хүснэгт; 9 FK; 8 PK; 6 ангилал |
| Authentication | `signUp`, `signInWithPassword`, `signOut`; 1 email-confirmed хэрэглэгч |
| Roles: guest / student / admin | Зочин public контент; оюутан зөвхөн өөрийн бүтээл; админ `museum_admins` хүснэгтэд бүртгэгдсэн |
| RLS | 8/8 public хүснэгт дээр RLS идэвхтэй; owner болон admin predicate-тай бодлого |
| Storage | `museum-assets` bucket, 5 MB, JPEG/PNG/WebP/GIF; owner/admin upload/write policies |
| CRUD | Student exhibit CREATE/READ/UPDATE/DELETE, admin approve/reject; admin Teachers/Events/Event Photos/Timeline/Categories CRUD |
| Search/filter | Frontend-ээс нэр, он, ангилал, технологиор хайж шүүнэ |
| Creators | `profiles` ба `exhibits.creator_id` холбоо; нийтлэгдсэн бүтээлтэй оюутны профайл |
| Time Machine | `milestones` + `events`; админ Studio-аас milestone засварлах |
| Бодит дата | 10 багш, 6 арга хэмжээ, 6 цомгийн бичлэг, 4 үе шат, 6 ангилал, 1 нийтлэгдсэн музейн бүтээл |

## 2. Database Foreign Keys

`profiles.id → auth.users.id`; `museum_admins.user_id → auth.users.id`;  
`exhibits.creator_id → auth.users.id` болон `profiles.id`;  
`exhibits.category_id → exhibition_categories.id`;  
`events.coordinator_teacher_id → teachers.id`; `events.created_by → profiles.id`;  
`event_photos.event_id → events.id`; `milestones.related_event_id → events.id`.  
**Total: 9 verified FK constraints.** Сонголтот FK-г баталгаагүй мэдээллээр зохиож бөглөөгүй.

## 3. Executed RLS/CRUD verification

| Test | Result |
|---|---|
| Guest / anon cannot read `pending` exhibit | PASS — transaction test, rolled back |
| Guest / anon can read `published` exhibit | PASS |
| Non-admin simulated JWT cannot read admin membership | PASS |
| Non-admin simulated JWT cannot update another creator's exhibit | PASS |
| Non-admin simulated JWT cannot modify teacher record | PASS |
| Admin's authenticated JWT can INSERT `pending` exhibit | PASS |
| Admin can change exhibit to `published` | PASS |
| Admin can DELETE exhibit | PASS |
| Admin can UPDATE teachers and events | PASS |
| Renaming a category synchronises `exhibits.category` | PASS |
| GitHub Actions `npm install` + `npm run build` | PASS on checked revision |

**Тестийн арга:** DB owner-аас transaction нээж, `SET LOCAL ROLE anon/authenticated` болон `request.jwt.claim.sub` ашиглан хэрэглэгчийн эрхийг загварчилж шалгасан. Бүх туршилтын бичлэг, шинэчлэлийг `ROLLBACK` хийсэн тул үндсэн дата өөрчлөгдөөгүй. Энэ нь бодит браузер дээр хоёр тусдаа хэрэглэгчээр гүйцэтгэсэн E2E тестийг бүрэн орлохгүй.

## 4. Storage and Auth — remaining manual checks

**Storage:** Bucket, MIME/size limit болон 4 Storage RLS policy шалгагдсан. Гэхдээ 2026-12-14-нд `storage.objects` дотор `museum-assets`-д **0 файл** байна. Бодит browser upload хийж дууссаны дараа л энэ хэсгийг бүрэн ажиллагаатай гэж нотолно.

Админ аккаунтаараа музейд нэвтэрч → **Миний студи → Миний бүтээл** → `ISM Digital Museum` → **Засах** → PNG/JPG зургийг сонгоод хадгална. Ингэснээр Storage upload болон үзмэртэй зураг холбох ажиллагаа бодитой болно. Зургийг оруулсны дараа `storage.objects` дээр мөр нэмэгдсэн эсэхийг шалгаарай.

**Auth:** Нэвтрэх/гарах код, email-confirmed admin хэрэглэгч батлагдсан. Шинэ хэрэглэгч бүртгэл, email confirmation redirect, хоёр хэрэглэгчийн UI-ээр хоорондын эрхийн ялгааг браузер дээр тусад нь шалгах шаардлагатай. Supabase Dashboard → Authentication → URL Configuration дотор `https://swe334ismmuseum.vercel.app` болон локал redirect зөв эсэхийг баталгаажуулна.

**Security Advisor warning:** `auth_leaked_password_protection` warning байна. Supabase баримтжуулалтаар leaked-password protection нь Pro plan ба түүнээс дээш багцад боломжтой, Free багцад идэвхжүүлэх боломжгүй. Энэ нь даалгаврын зайлшгүй шаардлага биш. Нууц service-role key, secret key-ийг frontend-д ашиглаагүй.

## 5. Technical evidence and links

- [GitHub source](https://github.com/B23FA1882/SWE334_ISMmuseum)
- [ERD](https://github.com/B23FA1882/SWE334_ISMmuseum/blob/main/docs/ERD.md)
- [Main schema](https://github.com/B23FA1882/SWE334_ISMmuseum/blob/main/supabase/schema.sql)
- [Relationship migration](https://github.com/B23FA1882/SWE334_ISMmuseum/blob/main/supabase/connect_relationships.sql)
- [Category sync migration](https://github.com/B23FA1882/SWE334_ISMmuseum/blob/main/supabase/sync_category_names.sql)
- [Public demo](https://swe334ismmuseum.vercel.app)
- [Supabase dashboard](https://supabase.com/dashboard/project/eycvjafolcdyjrpjxxqh)

## 6. Teacher demo script

1. Нүүр, багш нар, арга хэмжээ, Time Machine → Supabase-аас бодит мэдээлэл уншиж байгаа эсэх.
2. Зочин → зөвхөн нийтлэгдсэн үзмэр.
3. Оюутан → бүртгүүлэх/нэвтрэх, бүтээл нэмэх/засах/устгах, зураг upload.
4. Админ → хяналтад буй бүтээлийг publish; багш, арга хэмжээ, түүх, ангилал CRUD.
5. SQL Editor → PK/FK болон RLS policies, Storage bucket харуулах.
6. Өөр хэрэглэгчийн мэдээлэлд зөвшөөрөлгүй засвар хийх оролдлого амжилтгүй болохыг харуулах.
