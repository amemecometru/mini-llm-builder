-- 010_seed_stock_images_extra2.sql — EXTRA seed rows for stock_images (llm-mini-builder)
-- 23 NEW rows, all verified 2026-11-26: HEAD on each
-- https://images.unsplash.com/photo-<id>?w=1400&q=80 returned 200 image/jpeg,
-- each image visually inspected (thumbnail) by the hunter agent before its
-- alt/role/tag was assigned, and every URL re-HEAD-checked by the assembler.
-- No photo ID was invented. No URL or id duplicates any row in
-- sql/008_seed_stock_images.sql or sql/009_seed_stock_images_extra.sql.
-- Credit is source-only ('Unsplash') — no photographer name was invented
-- (unsplash.com is blocked for direct fetch in this environment).
-- Sources: Unsplash image IDs found in indexed pages (8b landscaping template
-- CREDITS.md, CodePen landscaping pages, GitHub IMAGE_ASSETS.md, business
-- sites and renovation articles embedding Unsplash, Jigx docs), then
-- HEAD-verified and visually inspected.
-- Roles added: hero 6, work 11, person 0, before 1, after 5.
-- Tags added: landscaping 10, trades 5, moving 2, roofing 2, painting 2,
-- hvac 1, drywall 1.
-- Combined with 008 (26) + 009 (8): 57 rows total.
-- Combined roles: hero 12, work 26, person 8, before 2, after 9.
-- Combined tags: landscaping 18, trades 23, electrical 4, plumbing 4,
-- moving 2, roofing 2, painting 2, hvac 1, drywall 1.
-- Apply: npx wrangler d1 execute dipdesigns-db --remote --file sql/010_seed_stock_images_extra2.sql
--
-- NOTES / CAVEATS:
--   drywall-before-1 (unfinished drywall, taped/mudded seams, ladder and work
--     light) is counted as role 'before', tag 'drywall' — it is genuinely an
--     unfinished room under renovation, so it fills one before slot and the
--     first drywall tag. A second drywall photo was not found.
--   roofing-hero-1 (house with green standing-seam metal roof) shows a
--     dilapidated house; no roofer or repair work is visible. Usable as a
--     roof image, not as work-in-progress.
--   hvac-work-1 (wall-mounted split AC) is in a cafe with a visible
--     "GOOD VIBES ONLY" sign; the AC unit itself is prominent.
--   trades-after-4 (finished hallway/living space) is a reserve: the source
--     page mislabelled it "Precision Trim" — use only as an after shot.
--   Alternates NOT included: 1467780839816-65e92876c0bd (tree with rope swing,
--     not work) and 1489216581601-9572938597b0 (lawn detail only, weakest).
-- GAPS STILL UNFILLED (do not pad): before — only 2 total (target was 3+);
-- printing — 0 (no verified Unsplash ID found for a press, print shop, or
-- business cards after ~15 search phrasings; real photographer leads exist
-- only as Unsplash slugs with no resolvable photo- ID, and unsplash.com is
-- blocked for direct fetch); drywall — only 1 total; roofing — only 2 total
-- and no genuine roofer-at-work shot (the best-known one, Raze Solar's
-- roofers, slug MyBBMM317A4, could not be converted to a photo- ID from
-- indexed pages); HVAC — only 1 total (a second verified photo was not
-- found; the best-known condenser photo, Sam Jotham Sutharson slug
-- gSvCiyLnCeU, likewise could not be converted); person — 0 new in this
-- batch (no verifiable carpenter/plumber/electrician/cleaner-at-work photo
-- was found in indexed pages).

INSERT INTO stock_images (id, url, alt, role, tag, credit) VALUES
  ('landscape-hero-5', 'https://images.unsplash.com/photo-1776004481053-a260805421a8?w=1400&q=80', 'Gravel path through lush flower beds to a red door in a walled garden', 'hero', 'landscaping', 'Unsplash'),
  ('landscape-hero-6', 'https://images.unsplash.com/photo-1506972585322-dc7257aa5ee4?w=1400&q=80', 'Aerial view of a manicured green lawn with a curved path beside a pond', 'hero', 'landscaping', 'Unsplash'),
  ('landscape-hero-7', 'https://images.unsplash.com/photo-1789333833167-350d65aef648?w=1400&q=80', 'Colourful flower garden in full bloom in front of a brick garden building', 'hero', 'landscaping', 'Unsplash'),
  ('landscape-hero-8', 'https://images.unsplash.com/photo-1734830586944-645144ba72b9?w=1400&q=80', 'Stepping-stone path through dense shrubs and flowering plants in a shaded garden', 'hero', 'landscaping', 'Unsplash'),
  ('landscape-hero-9', 'https://images.unsplash.com/photo-1615478397266-d94a8f153a8a?w=1400&q=80', 'Small walled courtyard garden with stone patio, terracotta pots and box hedging', 'hero', 'landscaping', 'Unsplash'),
  ('landscape-work-5', 'https://images.unsplash.com/photo-1782386963665-b83ce1d6752e?w=1400&q=80', 'Gloved hands planting young seedlings in dark garden soil with a hand trowel', 'work', 'landscaping', 'Unsplash'),
  ('landscape-work-6', 'https://images.unsplash.com/photo-1680124744811-f779e4ad6985?w=1400&q=80', 'Hand cutting a rose stem with secateurs among green leaves', 'work', 'landscaping', 'Unsplash'),
  ('landscape-work-7', 'https://images.unsplash.com/photo-1599110906632-28d25094470f?w=1400&q=80', 'Close-up of a hand-drawn landscape design plan with plant symbols and size notes', 'work', 'landscaping', 'Unsplash'),
  ('landscape-work-8', 'https://images.unsplash.com/photo-1622743057549-4532e4b49633?w=1400&q=80', 'Large flat stone pavers being laid in a garden bed beside a wooden plank', 'work', 'landscaping', 'Unsplash'),
  ('landscape-work-9', 'https://images.unsplash.com/photo-1542601906990-b4d3fb778b09?w=1400&q=80', 'Cupped hands holding a seedling in soil', 'work', 'landscaping', 'Unsplash'),
  ('moving-work-1', 'https://images.unsplash.com/photo-1636543133032-e175f2adfe25?w=1400&q=80', 'Man unloading cardboard boxes from the back of a box truck on a city street', 'work', 'moving', 'Unsplash'),
  ('moving-work-2', 'https://images.unsplash.com/photo-1600518464441-9154a4dea21b?w=1400&q=80', 'Two movers carrying a large potted plant beside a branded moving truck', 'work', 'moving', 'Unsplash'),
  ('trades-work-9', 'https://images.unsplash.com/photo-1523413555809-0fb1d4da238d?w=1400&q=80', 'Hands tiling a kitchen backsplash beside a chrome faucet, tile spacers on the wood counter', 'work', 'trades', 'Unsplash'),
  ('trades-after-1', 'https://images.unsplash.com/photo-1613685302226-a4b6e15cf75d?w=1400&q=80', 'Finished bathroom with floral wallpaper, pale vanity and gold mirror, toilet and glass shower', 'after', 'trades', 'Unsplash'),
  ('trades-after-2', 'https://images.unsplash.com/photo-1560448075-cbc16bb4af8e?w=1400&q=80', 'Finished open kitchen and dining area with wood cabinets, breakfast bar and stainless appliances', 'after', 'trades', 'Unsplash'),
  ('trades-after-3', 'https://images.unsplash.com/photo-1512918728675-ed5a9ecdebfd?w=1400&q=80', 'Finished modern bedroom with white bedding and padded headboard, en-suite bathroom visible through the doorway', 'after', 'trades', 'Unsplash'),
  ('trades-after-4', 'https://images.unsplash.com/photo-1581858726788-75bc0f6a952d?w=1400&q=80', 'Finished empty hallway and living space with wood flooring, sideboard and round mirror', 'after', 'trades', 'Unsplash'),
  ('roofing-work-1', 'https://images.unsplash.com/photo-1564783679669-f5391270417b?w=1400&q=80', 'Close-up of weathered terracotta roof tiles with green moss growth', 'work', 'roofing', 'Unsplash'),
  ('roofing-hero-1', 'https://images.unsplash.com/photo-1570690732090-275b8807dd76?w=1400&q=80', 'Weathered old house with a green standing-seam metal roof', 'hero', 'roofing', 'Unsplash'),
  ('painting-work-1', 'https://images.unsplash.com/photo-1585676737728-432f58d5fdba?w=1400&q=80', 'Paint roller coated in blue paint resting on an open blue paint can', 'work', 'painting', 'Unsplash'),
  ('painting-after-1', 'https://images.unsplash.com/photo-1620395458832-6436796c2d4c?w=1400&q=80', 'Brightly painted room with orange and teal walls, a small white table and red chairs', 'after', 'painting', 'Unsplash'),
  ('hvac-work-1', 'https://images.unsplash.com/photo-1642018929698-8d86f43ffcd5?w=1400&q=80', 'White wall-mounted split-system air conditioner above a cafe sign', 'work', 'hvac', 'Unsplash'),
  ('drywall-before-1', 'https://images.unsplash.com/photo-1628901551715-7234d14fb7a0?w=1400&q=80', 'Unfinished drywall walls with taped and mudded seams, a step ladder and work light in a dim room under renovation, with debris on the floor', 'before', 'drywall', 'Unsplash');
