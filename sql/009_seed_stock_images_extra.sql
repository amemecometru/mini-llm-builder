-- 009_seed_stock_images_extra.sql — EXTRA seed rows for stock_images (llm-mini-builder)
-- 8 NEW rows, all verified 2026-11-26: HEAD on each
-- https://images.unsplash.com/photo-<id>?w=1400&q=80 returned 200 image/jpeg,
-- and each image was visually inspected (thumbnail) before its alt/role/tag
-- was assigned. No photo ID was invented. No URL duplicates any row in
-- sql/008_seed_stock_images.sql. Credit is source-only ('Unsplash') — no
-- photographer name was invented (unsplash.com is blocked for direct fetch
-- in this environment).
-- Sources: Unsplash image IDs found in indexed pages (GitHub diffs, business
-- sites embedding Unsplash, curated Unsplash ID lists), then HEAD-verified.
-- Roles added: work 5, person 2, after 1. Tags added: trades 5, plumbing 2,
-- electrical 1. Combined with 008: 34 rows total.
-- Apply: npx wrangler d1 execute dipdesigns-db --remote --file sql/009_seed_stock_images_extra.sql
--
-- REPLACEMENTS for the weak generic rows in 008 (do NOT delete the weak rows
-- here — these are the better alternatives, already inserted below under
-- their own ids; to swap, delete the weak row and re-point the new row):
--   trades-hero-1 (mountain peaks) -> no direct hero replacement found.
--     Closest usable hero: trades-work-5 (carpenter cutting timber on site,
--     wide shot) if re-tagged hero/trades.
--   trades-work-3 (wet-floor sign) -> trades-work-5 carpenter with circular
--     saw, or trades-work-8 worker at a miter saw.
--   trades-work-4 (office laptop) -> trades-work-7 sunlit woodworking shop,
--     or trades-work-6 cordless drill on a workshop floor.
--   trades-person-2/3/4/5 (generic portraits) -> electrical-person-2
--     (electrician at a panel) and trades-person-6 (worker cleaning
--     shutters). Only 2 real worker portraits were found; still short 3.
--
-- DISCARDED after visual inspection (verified 200 but not trades / not
-- usable as labelled): 1556909114-f6e7ad7d3136 couple cooking in a kitchen;
-- 1472099645785-5658abf4ff4e, 1506794778202-cad84cf45f1d,
-- 1500648767791-00dcc994a43e, 1438761681033-6461ffad8d80,
-- 1534528741775-53994a69daeb, 1517841905240-472988babdf9,
-- 1560250097-0b93528c311a, 1594744803329-e58b31de8bf5,
-- 1527203561188-dae1bc1a417f — generic portraits, same problem as the weak
-- rows; 1600606585687-c15e3de5725f two dachshunds; 1558591710-4b4a1ae0f04d
-- abstract white waves; 1589244159943-460088ed5c92 flower shop; 
-- 1594897030264-ab7d87efc473 paint splash abstract; 1506744038136-46273834b3fb
-- Yosemite valley; 1500530855697-b586d89ba3ee desert road;
-- 1664575602554-2087b04935a5 woman with a laptop; 1543286386-2e659306cd6c
-- hand-drawn chart. 404s discarded: 1621873495884-845a939892d7 (HVAC),
-- 1581094794329-c8112c0e3529, 1543169098-507e8df1c734,
-- 1621905252189-08b45d6a269e, 1541542684-5a0b4f7cf7f2,
-- 1581091012184-7e8f1d9e9f8b. 1652676176910-04de5edd5779 (roofing search hit)
-- verified 200 but is a small guard booth, not a roofer at work — discarded.
--
-- GAPS STILL UNFILLED (do not pad): before — 0 new (still 1 total in the
-- table); printing — 0 (no verified Unsplash ID found for a press, print
-- shop, or business cards); drywall — 0 (searches return social-media
-- videos, not Unsplash IDs); roofing — 0 (one candidate was a guard booth);
-- HVAC — 0 (only candidate 404'd); hero — 0 new; landscaping — 0 new.

INSERT INTO stock_images (id, url, alt, role, tag, credit) VALUES
  ('trades-person-6', 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?w=1400&q=80', 'Worker wearing a mask and gloves cleaning window shutters', 'person', 'trades', 'Unsplash'),
  ('plumbing-work-1', 'https://images.unsplash.com/photo-1607472586893-edb57bdc0e39?w=1400&q=80', 'Industrial pipes and valves mounted on a brick wall', 'work', 'plumbing', 'Unsplash'),
  ('electrical-person-2', 'https://images.unsplash.com/photo-1621905251189-08b45d6a269e?w=1400&q=80', 'Electrician in a hard hat and gloves working on an electrical panel', 'person', 'electrical', 'Unsplash'),
  ('trades-work-5', 'https://images.unsplash.com/photo-1589939705384-5185137a7f0f?w=1400&q=80', 'Carpenter in a hard hat and safety vest cutting timber with a circular saw on a building site', 'work', 'trades', 'Unsplash'),
  ('trades-work-6', 'https://images.unsplash.com/photo-1504148455328-c376907d081c?w=1400&q=80', 'Red cordless drill on a dusty workshop floor', 'work', 'trades', 'Unsplash'),
  ('plumbing-after-3', 'https://images.unsplash.com/photo-1722650270381-dbdeabecf177?w=1400&q=80', 'Finished bathroom with a checkered floor, white tiles and a modern vanity', 'after', 'plumbing', 'Unsplash'),
  ('trades-work-7', 'https://images.unsplash.com/photo-1590880795696-20c7dfadacde?w=1400&q=80', 'Sunlit woodworking shop with benches and hand tools', 'work', 'trades', 'Unsplash'),
  ('trades-work-8', 'https://images.unsplash.com/photo-1505798577917-a65157d3320a?w=1400&q=80', 'Worker cutting timber with a yellow miter saw indoors', 'work', 'trades', 'Unsplash');
