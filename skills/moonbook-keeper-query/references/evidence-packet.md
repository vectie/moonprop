# MoonProp Pet Evidence Packet

Use `moonbook.pet-evidence.v1` to pass a deterministic, sanitized result from a
book-owned adapter to the pet-facing model. Keep canonical paths, raw
provenance, internal IDs, database metadata, fingerprints, and query
implementation outside this public view.

## Required public fields

- exact protocol;
- bounded generation and optional expiry time;
- active-book and visible-surface scope;
- allowlisted adapter identity;
- normalized intent, term, locale, and filters;
- public dataset label, active version, and review status;
- result count and approved item fields;
- claim scope, uncertainty, and `does_not_prove` boundaries;
- only explicitly approved public source labels or URLs.

Reject the structured route if the packet is stale, malformed, scoped to a
different book or surface, mismatched to the question, missing its boundary, or
contains fields not approved for pet-facing output.

An empty result establishes only bounded absence. Review-gated, approximate,
inferred, stale, and incomplete values must stay qualified.
