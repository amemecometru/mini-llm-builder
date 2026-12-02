// schema-org-to-d1.mjs — CORRECTED Dec 1, 2026
// Turn schema.org JSON-LD (current-https) into D1 seed SQL (011).
// Replaces the Nov 27 version, which assumed full https://schema.org/ URIs
// and "Class"/"Property" @type values. The real file uses compact prefixes:
//   @id "schema:LocalBusiness", @type "rdfs:Class" / "rdf:Property",
//   parents in rdfs:subClassOf, domains in schema:domainIncludes,
//   ranges in schema:rangeIncludes, supersededBy in schema:supersededBy.
// Verified against the downloaded file, Dec 1, 2026 (V30.1, 3,256 nodes).
//
// Usage (on your Chromebook, in ~/mini-llm-builder or dd-builder):
//   curl -L -o schemaorg-current-https.jsonld https://schema.org/version/latest/schemaorg-current-https.jsonld
//   node scripts/schema-org-to-d1.mjs schemaorg-current-https.jsonld sql/011_seed_schema_org.sql
//
// What it does, and what it does NOT do:
// - Reads the @graph array only. No network, no dependencies, Node built-ins only.
// - Keeps ONLY the LocalBusiness subtree + the handful of core types the
//   builder actually emits (Organization, Place, Service, Offer, Review,
//   AggregateRating, PostalAddress, ContactPoint). Everything else is dropped
//   on purpose: loading all 826 types / 1,540 properties into D1 is bloat.
// - Keeps ONLY properties whose domainIncludes touches a kept type.
// - Attic / retired terms are NOT in this file at all. That file is
//   schemaorg-all-https.jsonld, and it belongs in a separate retired-only
//   table (attic_terms), never in the generation tables.
// - Multi-valued fields become JUNCTION rows, never comma-joined strings:
//   type_parents (LocalBusiness -> Organization AND Place), property_domains,
//   property_ranges, enumeration_members. A single parent column would
//   silently drop LocalBusiness's second parent.
// - Output is INSERT OR REPLACE only, no DDL. Tables live in sql/013.
// - Output is plain INSERT OR REPLACE, so re-running it is safe.

import { readFileSync, writeFileSync } from "node:fs";

const [inputPath, outputPath] = process.argv.slice(2);
if (!inputPath || !outputPath) {
  console.error("Usage: node scripts/schema-org-to-d1.mjs <schemaorg-current-https.jsonld> <sql/011_seed_schema_org.sql>");
  process.exit(1);
}

const raw = JSON.parse(readFileSync(inputPath, "utf8"));
const graph = raw["@graph"];
if (!Array.isArray(graph)) throw new Error("Expected @graph array in JSON-LD file");

// Version is NOT in the file. It comes from the schema.org site footer:
// V30.1, 2026-09-16, verified live Dec 1, 2026. Update when re-seeding.
const VERSION = "V30.1";
const RELEASE_DATE = "2026-09-16";

const asArray = (v) => (v === undefined ? [] : Array.isArray(v) ? v : [v]);
// Keep only schema.org-namespace ids. Drops bibo:, og:, unece:, etc.
const nameOf = (id) => {
  const s = String(id ?? "");
  if (s.startsWith("schema:")) return s.slice("schema:".length);
  if (s.startsWith("https://schema.org/")) return s.slice("https://schema.org/".length);
  if (s.startsWith("http://schema.org/")) return s.slice("http://schema.org/".length);
  return null;
};
const esc = (s) =>
  String(s ?? "")
    .replace(/'/g, "''")
    .slice(0, 500);

// --- Collect types, properties, enumeration members ----------------------
const types = new Map(); // name -> { parents: string[], comment, supersededBy }
const props = new Map(); // name -> { comment, domains: string[], ranges: string[], superProperty, supersededBy }
const members = []; // { enumeration, member, comment }

for (const node of graph) {
  const name = nameOf(node["@id"]);
  if (!name) continue;
  const nodeTypes = asArray(node["@type"]);
  const comment = node["rdfs:comment"] ?? node["rdfs:label"] ?? "";
  const supersededBy = nameOf(node["schema:supersededBy"]?.["@id"] ?? node["schema:supersededBy"]);

  if (nodeTypes.includes("rdfs:Class")) {
    types.set(name, {
      parents: asArray(node["rdfs:subClassOf"]).map((p) => nameOf(p["@id"] ?? p)).filter(Boolean),
      comment,
      supersededBy: supersededBy ?? null,
    });
    continue;
  }
  if (nodeTypes.includes("rdf:Property")) {
    props.set(name, {
      comment,
      domains: asArray(node["schema:domainIncludes"]).map((d) => nameOf(d["@id"] ?? d)).filter(Boolean),
      ranges: asArray(node["schema:rangeIncludes"]).map((r) => nameOf(r["@id"] ?? r)).filter(Boolean),
      superProperty: nameOf(node["rdfs:subPropertyOf"]?.["@id"] ?? node["rdfs:subPropertyOf"]),
      supersededBy: supersededBy ?? null,
    });
    continue;
  }
  // Anything else typed schema:X is an enumeration member of X.
  for (const t of nodeTypes) {
    const enumName = nameOf(t);
    if (enumName) members.push({ enumeration: enumName, member: name, comment });
  }
}

// --- Keep only the LocalBusiness subtree + core emit types --------------
// Downward walk runs ONLY from LocalBusiness. The CORE types are kept
// themselves, not their whole subtrees — walking down from Organization
// or Place would pull in nearly the whole vocabulary (921 of 939 types).
// Ancestors are added afterwards so the tree stays walkable in D1.
const CORE = new Set([
  "Organization", "Place", "Service", "Offer", "AggregateOffer",
  "Review", "AggregateRating", "PostalAddress", "ContactPoint",
  "OpeningHoursSpecification", "GeoCoordinates", "ImageObject",
  "MediaObject", "CreativeWork",
]);
const keptTypes = new Set(["LocalBusiness", ...CORE]);
// Real downward rule: keep a type only if LocalBusiness is one of its
// ancestors (walk the parent chain up, not the kept set down).
const hasAncestor = (name, target, seen = new Set()) => {
  const t = types.get(name);
  if (!t) return false;
  for (const p of t.parents) {
    if (p === target) return true;
    if (!seen.has(p)) {
      seen.add(p);
      if (hasAncestor(p, target, seen)) return true;
    }
  }
  return false;
};
for (const name of types.keys()) {
  if (!keptTypes.has(name) && hasAncestor(name, "LocalBusiness")) keptTypes.add(name);
}
// Also keep ancestors of kept types, so the tree is walkable in D1.
for (const name of [...keptTypes]) {
  const t = types.get(name);
  if (t) for (const p of t.parents) keptTypes.add(p);
}

// Kind: Enumeration if any member points at it, DataType if it descends
// from DataType, else Class.
const isEnum = new Set(members.map((m) => m.enumeration));
const ancestorsOf = (name, seen = new Set()) => {
  const t = types.get(name);
  if (!t) return seen;
  for (const p of t.parents) {
    if (!seen.has(p)) {
      seen.add(p);
      ancestorsOf(p, seen);
    }
  }
  return seen;
};
const kindOf = (name) => {
  if (isEnum.has(name)) return "Enumeration";
  if (name === "DataType" || ancestorsOf(name).has("DataType")) return "DataType";
  return "Class";
};

const keptProps = new Map();
for (const [name, p] of props) {
  if (p.domains.some((d) => keptTypes.has(d))) keptProps.set(name, p);
}
// Keep enumerations referenced by kept properties' ranges (e.g. DayOfWeek
// via OpeningHoursSpecification.dayOfWeek) plus their ancestors, so their
// members survive the filter below.
for (const p of keptProps.values()) {
  for (const r of p.ranges) {
    if (types.has(r) && members.some((m) => m.enumeration === r)) {
      keptTypes.add(r);
      for (const a of ancestorsOf(r)) keptTypes.add(a);
    }
  }
}
const keptMembers = members.filter((m) => keptTypes.has(m.enumeration));

// --- Emit SQL (INSERTs only; DDL lives in sql/013) -----------------------
const out = [];
out.push("-- Schema.org seed, current-https only. Generated by scripts/schema-org-to-d1.mjs");
out.push("-- Source: https://schema.org/version/latest/schemaorg-current-https.jsonld");
out.push(`-- Vocabulary version: ${VERSION}, released ${RELEASE_DATE} (from schema.org site footer).`);
out.push("-- Attic / retired terms are NOT in this file. See attic_terms (separate).");
out.push("-- Multi-valued fields are junction rows (type_parents, property_domains,");
out.push("-- property_ranges), never comma-joined strings.");
out.push("");

for (const name of [...keptTypes].sort()) {
  const t = types.get(name);
  if (!t) continue;
  out.push(
    `INSERT OR REPLACE INTO schema_types (id, name, kind, description, superseded_by, source_version) VALUES ('https://schema.org/${esc(name)}', '${esc(name)}', '${kindOf(name)}', '${esc(t.comment)}', ${t.supersededBy ? `'https://schema.org/${esc(t.supersededBy)}'` : "NULL"}, '${VERSION}');`
  );
  for (const p of [...t.parents].sort()) {
    out.push(
      `INSERT OR REPLACE INTO type_parents (child_type_id, parent_type_id) VALUES ('https://schema.org/${esc(name)}', 'https://schema.org/${esc(p)}');`
    );
  }
}
out.push("");
for (const name of [...keptProps.keys()].sort()) {
  const p = keptProps.get(name);
  out.push(
    `INSERT OR REPLACE INTO schema_properties (id, name, description, super_property_id, superseded_by, source_version) VALUES ('https://schema.org/${esc(name)}', '${esc(name)}', '${esc(p.comment)}', ${p.superProperty ? `'https://schema.org/${esc(p.superProperty)}'` : "NULL"}, ${p.supersededBy ? `'https://schema.org/${esc(p.supersededBy)}'` : "NULL"}, '${VERSION}');`
  );
  for (const d of [...new Set(p.domains)].sort()) {
    out.push(
      `INSERT OR REPLACE INTO property_domains (property_id, domain_type_id) VALUES ('https://schema.org/${esc(name)}', 'https://schema.org/${esc(d)}');`
    );
  }
  for (const r of [...new Set(p.ranges)].sort()) {
    out.push(
      `INSERT OR REPLACE INTO property_ranges (property_id, range_type_id) VALUES ('https://schema.org/${esc(name)}', 'https://schema.org/${esc(r)}');`
    );
  }
}
out.push("");
// schema_type_properties: derived convenience (domain x property), kept for
// the getTypeProperties helper. Ranges live in property_ranges; this table
// only carries them as a display string.
for (const [propName, p] of [...keptProps.entries()].sort()) {
  for (const domain of p.domains.filter((d) => keptTypes.has(d))) {
    out.push(
      `INSERT OR REPLACE INTO schema_type_properties (type_name, property_name, expected_types) VALUES ('${esc(domain)}', '${esc(propName)}', '${esc(p.ranges.join(","))}');`
    );
  }
}
out.push("");
for (const m of keptMembers.sort((a, b) => a.enumeration.localeCompare(b.enumeration) || a.member.localeCompare(b.member))) {
  out.push(
    `INSERT OR REPLACE INTO enumeration_members (enumeration_type_id, member_id, member_name) VALUES ('https://schema.org/${esc(m.enumeration)}', 'https://schema.org/${esc(m.member)}', '${esc(m.member)}');`
  );
}
out.push("");
out.push(
  `INSERT OR REPLACE INTO vocabulary_meta (version, release_date, source_file, imported_at) VALUES ('${VERSION}', '${RELEASE_DATE}', 'schemaorg-current-https.jsonld', datetime('now'));`
);

writeFileSync(outputPath, out.join("\n") + "\n");
console.log(`types kept: ${keptTypes.size} of ${types.size}`);
console.log(`properties kept: ${keptProps.size} of ${props.size}`);
console.log(`enumeration members kept: ${keptMembers.length} of ${members.length}`);
console.log(`wrote ${outputPath}`);
