# Raw Sources

Put immutable source material here.

MoonClaw bootstrap runs may also write generated source packets into `bootstrap/` before Keeper ingests them into durable wiki pages.

Canonical bootstrap flow:

1. Store original material in `raw/`.
2. Write generated source packets into `raw/bootstrap/` when bootstrap discovery needs to stage local repo material.
3. Generate durable source pages in `wiki/sources/`.
4. Revise `wiki/entities/`, `wiki/concepts/`, `wiki/queries/`, and `wiki/synthesis/` from those durable pages.

Examples:

- clipped web articles
- papers
- notes exported from meetings
- images and attachments under `assets/`

Keep marketing-site assets in `../site/`, not here.
