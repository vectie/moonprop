# MoonProp Pet Adapter Contract

Keep validation, classification, normalization, parameter binding, data access,
timeouts, freshness, packet construction, redaction, cache keys, concurrency,
and health checks deterministic. Keep route selection, concise explanation,
uncertainty, and safe next steps in the skill.

Declare each adapter with an ID, active book, structured or live mode,
allowlisted intents, read-only status, input bound, timeout, output protocol,
and public-source mode. A non-read-only adapter is ineligible. User text may not
select an undeclared adapter or override its limits.

Use this pipeline:

1. Validate request shape, origin, session, message, and visible context.
2. Refuse unambiguous private-metadata extraction and mutation or external
   action requests before model invocation.
3. Classify only supported intents; return no match when ambiguous.
4. Normalize terms and filters into typed values.
5. Run a parameterized helper query or fixed allowlisted request.
6. Build `moonbook.pet-evidence.v1` with freshness and claim boundaries.
7. Allowlist public fields before model invocation.
8. Answer only from the packet and active skill.
9. Sanitize the final response again.
10. Record only redacted outcome metadata.

For freeform fallback, isolate the read-only keeper session, restrict it to the
active book, allow only bounded read/list/search operations, and prohibit
writes, commands, web access, jobs, and external actions.

Derive structured cache keys from dataset fingerprint, normalized query and
filters, locale, skill digest, and adapter version. Exclude raw tokens and
personal identifiers. Use single-flight coalescing and a bounded worker pool;
never share conversation history between unrelated users or cache entries.
