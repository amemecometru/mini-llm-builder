/**
 * Placeholder repair - Pre-Consultation.
 *
 * The model sometimes writes a bracketed DESCRIPTION of a value instead of
 * the value - "[businessName]", "[Partner Name]", "[list of file formats]".
 * Those are holes, not tokens, and they used to fail the build.
 *
 * Two passes:
 *   1. Substitute the values we can know: the business name, the year.
 *   2. Replace any section's remaining unapproved bracket with a safe
 *      placeholder, instead of dropping the section.
 *
 * Old behaviour, removed Nov 26, 2026: Pass 2 dropped any section that
 * still contained an unapproved bracket. On the Maple Grove Landscaping
 * build, Nov 26, 2026, 10:10 PM ET, the tail showed:
 *   (warn) sections dropped for unapproved placeholders
 *   [ 'services', 'process', 'proof', 'partners', 'validations' ]
 * Five sections gone for one bracket each. That is why the page looked
 * the same every time: only hero, team, guide, door, footer survived.
 *
 * New behaviour: never drop a section in Pre-Consultation. Never leave
 * a raw [bracket] on the page. Never invent a phone number, price, name,
 * or rating and present it as real.
 *
 * A bracket that looks like a number or stat - price, rating, count,
 * jobs completed, years - becomes an em dash, never a label word and
 * never an invented number. Any other bracket becomes its inner text
 * as a plain label, without brackets, so the copy still reads.
 */
import { PLACEHOLDER_TOKENS, SECTION_ORDER, type SectionId } from "./content";

const APPROVED = new Set<string>(
  PLACEHOLDER_TOKENS.map((t) => t.toLowerCase()),
);
const BRACKET = /\[[^\]]+\]/g;

function unapproved(value: unknown): string[] {
  if (typeof value === "string") {
    const found = value.match(BRACKET) ?? [];
    return found.filter(
      (raw) => !APPROVED.has(raw.slice(1, -1).trim().toLowerCase()),
    );
  }
  if (Array.isArray(value)) return value.flatMap(unapproved);
  if (value && typeof value === "object") {
    return Object.values(value).flatMap(unapproved);
  }
  return [];
}

function substitute(value: unknown, businessName: string, year: string): unknown {
  if (typeof value === "string") {
    return value
      .replace(/\[\s*business\s*name\s*\]/gi, businessName)
      .replace(/\[\s*year\s*\]/gi, year);
  }
  if (Array.isArray(value)) {
    return value.map((v) => substitute(v, businessName, year));
  }
  if (value && typeof value === "object") {
    const out: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(value)) {
      out[k] = substitute(v, businessName, year);
    }
    return out;
  }
  return value;
}

const NUMERIC_TOKEN = /price|rating|review count|jobs completed|years|year|count|amount|number|percent|\$|%/i;

function sanitizeValue(value: unknown): unknown {
  if (typeof value === "string") {
    return value.replace(BRACKET, (raw) => {
      const inner = raw.slice(1, -1).trim();
      if (APPROVED.has(inner.toLowerCase())) return raw;
      if (NUMERIC_TOKEN.test(inner)) return "—";
      return inner;
    });
  }
  if (Array.isArray(value)) {
    return value.map((v) => sanitizeValue(v));
  }
  if (value && typeof value === "object") {
    const out: Record<string, unknown> = {};
    for (const [k, v] of Object.entries(value)) {
      out[k] = sanitizeValue(v);
    }
    return out;
  }
  return value;
}

export interface PlaceholderRepairResult {
  plan: any;
  dropped: SectionId[];
}

export function repairPlaceholders(
  plan: any,
  opts: { businessName: string },
): PlaceholderRepairResult {
  const year = String(new Date().getFullYear());
  const out = JSON.parse(JSON.stringify(plan ?? {}));

  // Pass 1 - substitute the values we can know.
  out.content = substitute(out.content ?? {}, opts.businessName, year);
  if (!out.businessName) out.businessName = opts.businessName;

  // Pass 2 - replace, never drop. Keep every section that was in the plan.
  const content = out.content ?? {};
  for (const id of SECTION_ORDER) {
    if (!(id in content)) continue;
    content[id] = sanitizeValue(content[id]);
  }
  out.content = content;

  // Dropped is kept for compatibility with generate.ts, and is now
  // always empty in Pre-Consultation. No section is dropped here.
  const dropped: SectionId[] = [];

  return { plan: out, dropped };
}
