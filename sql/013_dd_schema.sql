-- sql/013_dd_schema.sql — dd-builder Slice 2 (Brief-002, corrected Dec 1, 2026)
-- D1 tables for Schema.org + images. CREATE TABLE IF NOT EXISTS only.
-- No DROP, no ALTER of old tables (design_families, business_models,
-- stock_images, builds, etc. stay untouched until the kill switch in
-- ARCHITECTURE-dd-builder.md section 5).
-- Design note (verified Dec 1, 2026 against schema.org V30.1):
-- LocalBusiness has TWO parents (Organization AND Place), so parentage is
-- a junction table (type_parents), never a single parent column.
-- Every multi-valued field is a junction table, never a comma-joined string.

-- --- Vocabulary: types ----------------------------------------------------
CREATE TABLE IF NOT EXISTS schema_types (
  id TEXT PRIMARY KEY,          -- full URI, e.g. https://schema.org/Dentist
  name TEXT NOT NULL,           -- bare name, e.g. Dentist
  kind TEXT NOT NULL,           -- Class / DataType / Enumeration
  description TEXT,
  superseded_by TEXT,           -- full URI or NULL; source file only, never guessed
  source_version TEXT NOT NULL  -- e.g. V30.1
);
CREATE INDEX IF NOT EXISTS idx_schema_types_name ON schema_types(name);
CREATE INDEX IF NOT EXISTS idx_schema_types_kind ON schema_types(kind);

-- Multiple inheritance: one row per rdfs:subClassOf link.
CREATE TABLE IF NOT EXISTS type_parents (
  child_type_id TEXT NOT NULL,
  parent_type_id TEXT NOT NULL,
  PRIMARY KEY (child_type_id, parent_type_id)
);
CREATE INDEX IF NOT EXISTS idx_type_parents_parent ON type_parents(parent_type_id);

-- --- Vocabulary: properties ------------------------------------------------
CREATE TABLE IF NOT EXISTS schema_properties (
  id TEXT PRIMARY KEY,          -- full URI, e.g. https://schema.org/image
  name TEXT NOT NULL,
  description TEXT,
  super_property_id TEXT,       -- full URI or NULL (logo -> image)
  superseded_by TEXT,
  source_version TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_schema_properties_name ON schema_properties(name);

CREATE TABLE IF NOT EXISTS property_domains (
  property_id TEXT NOT NULL,
  domain_type_id TEXT NOT NULL,
  PRIMARY KEY (property_id, domain_type_id)
);
CREATE INDEX IF NOT EXISTS idx_property_domains_domain ON property_domains(domain_type_id);

CREATE TABLE IF NOT EXISTS property_ranges (
  property_id TEXT NOT NULL,
  range_type_id TEXT NOT NULL,
  PRIMARY KEY (property_id, range_type_id)
);

-- Derived convenience: (type, property) pairs, with expected types as text.
-- Source of truth is property_domains + the type_parents closure, not this table.
CREATE TABLE IF NOT EXISTS schema_type_properties (
  type_name TEXT NOT NULL,
  property_name TEXT NOT NULL,
  expected_types TEXT,
  PRIMARY KEY (type_name, property_name)
);
CREATE INDEX IF NOT EXISTS idx_schema_type_properties_property
  ON schema_type_properties(property_name);

CREATE TABLE IF NOT EXISTS enumeration_members (
  enumeration_type_id TEXT NOT NULL,
  member_id TEXT NOT NULL,
  member_name TEXT NOT NULL,
  PRIMARY KEY (enumeration_type_id, member_id)
);

CREATE TABLE IF NOT EXISTS vocabulary_meta (
  version TEXT NOT NULL,        -- e.g. V30.1
  release_date TEXT NOT NULL,   -- e.g. 2026-09-16
  source_file TEXT NOT NULL,    -- e.g. schemaorg-current-https.jsonld
  imported_at TEXT NOT NULL
);

-- --- Attic: retired only, never a generation source ------------------------
CREATE TABLE IF NOT EXISTS attic_terms (
  term TEXT PRIMARY KEY,
  kind TEXT,
  superseded_by TEXT,
  retired_in TEXT,
  note TEXT
);

-- --- Industries + junction ---------------------------------------------------
-- business_model_type values are NOT invented here. Seed the enum in a
-- later brief with the taxonomy Malachi approves.
CREATE TABLE IF NOT EXISTS industries (
  naics_code TEXT PRIMARY KEY,
  title TEXT,
  business_model_type TEXT,
  requires_license_display INTEGER
);
CREATE TABLE IF NOT EXISTS industry_schema_types (
  naics_code TEXT NOT NULL,
  schema_org_type TEXT NOT NULL,
  PRIMARY KEY (naics_code, schema_org_type)
);

-- --- Service templates / UI blueprints / compliance rules -------------------
-- Tables only in this slice. Rows come in a later slice from O*NET / NAICS,
-- with sources cited per row. Do NOT seed these three tables here.
CREATE TABLE IF NOT EXISTS service_templates (
  id TEXT PRIMARY KEY,
  naics_code TEXT,
  service_name TEXT,
  onet_dwa_code TEXT,
  typical_deliverables_json TEXT,
  pricing_model TEXT
);
CREATE TABLE IF NOT EXISTS ui_blueprints (
  id TEXT PRIMARY KEY,
  business_model_type TEXT,
  required_pages_json TEXT,
  primary_cta_type TEXT,
  trust_signals_json TEXT,
  data_entities_json TEXT
);
CREATE TABLE IF NOT EXISTS compliance_rules (
  id TEXT PRIMARY KEY,
  naics_code TEXT,
  state_code TEXT,
  required_disclosures TEXT,
  regulatory_body TEXT
);

-- --- Images ------------------------------------------------------------------
-- One row per image asset (ImageObject node, or bare-URL image value).
-- URLs only. Never store image binaries in D1.
CREATE TABLE IF NOT EXISTS images (
  id TEXT PRIMARY KEY,          -- ImageObject @id/URI when present, else generated
  content_url TEXT,             -- actual file URL (contentUrl, or the bare URL value)
  url TEXT,                     -- url property (may be a page about the image)
  name TEXT,
  caption TEXT,
  description TEXT,
  encoding_format TEXT,         -- e.g. image/jpeg
  content_size TEXT,
  width TEXT,
  height TEXT,
  thumbnail_url TEXT,
  license TEXT,
  acquire_license_page TEXT,
  credit_text TEXT,
  creator TEXT,
  copyright_holder TEXT,
  copyright_notice TEXT,
  date_published TEXT,
  upload_date TEXT,
  in_language TEXT,
  exif_data TEXT,
  representative_of_page INTEGER,
  source_property TEXT,         -- image / logo / photo / thumbnail
  source_version TEXT
);
CREATE INDEX IF NOT EXISTS idx_images_source_property ON images(source_property);

-- Many-to-many: one row per (entity, image-property, image).
-- Required because image is multi-valued, the same image can be an image
-- for one entity and a logo for another, and logo/photo are distinct
-- subproperties of image.
CREATE TABLE IF NOT EXISTS entity_images (
  owner_type_id TEXT NOT NULL,
  owner_id TEXT NOT NULL,
  property_name TEXT NOT NULL,  -- image / logo / photo / thumbnail
  image_id TEXT NOT NULL,
  sort_order INTEGER NOT NULL DEFAULT 0,
  is_primary INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (owner_type_id, owner_id, property_name, image_id)
);
CREATE INDEX IF NOT EXISTS idx_entity_images_image ON entity_images(image_id);
