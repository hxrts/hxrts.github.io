# AGENTS.md

Guidance for AI coding agents working in this repository: Sam Hart's personal
homepage (hxrts.com) and CV.

## Stack

- Zola static site, Nix flake, `just`. No npm, pug, stylus, or analytics.
- `nix develop` enters the dev shell (zola, texlive, watchexec, just, git).
- `just serve` previews locally and also rebuilds the CV when `cv/*.tex` changes.
- `just build` builds the CV, then the site into `./public`. `just cv` builds only the CV.
- CI (`.github/workflows/pages.yml`) builds with Zola and deploys to GitHub Pages on pushes to `master`.

## Layout

- `content/_index.md`: all page content, as `[[extra.sections]]` entries in TOML front matter (title, width, markdown body).
- `templates/index.html`: renders the sections. `sass/style.scss`: compiled by Zola.
- `static/`: copied verbatim (CNAME, favicon, `assets/secret.*`, keybase.txt).
- Content and styling are intentionally unchanged from the original site; do not restyle without being asked.

## CV (`cv/cv.tex`)

- `just cv` builds two PDFs: the public `static/assets/SHB_CV.pdf` (no address/phone, committed) and `private/SHB_CV.pdf` (gitignored) with `ADDRESS`/`PHONE` from `.env` injected as `\cvaddress`/`\cvphone`. Never put the address or phone in `cv.tex`.
- `static/assets/SHB_CV.pdf` is generated from `cv/cv.tex` with xelatex (fonts in `cv/fonts`). Edit the `.tex`, never the PDF; rebuild with `just cv` and commit the regenerated PDF with the source.
- Keep the CV at 6 pages unless content genuinely requires more. Check the rendered pages (pdftoppm/montage via `nix shell nixpkgs#poppler-utils nixpkgs#imagemagick`) after layout changes, not just the log.
- Use the macros, not ad hoc spacing:
  - `\sect{TITLE}`: section heading. Cancels the previous item's trailing skip, so the gap before every section is 30pt; heading to content is 12pt; it is glued to the first item so a heading is never stranded at the bottom of a page.
  - `\entry{title}{description}`: title line plus description in one unbreakable `\vtop`, so a page break never falls between them. Title to description 8pt, 15pt after.
  - `\pub{}` (publication, 15pt after) and `\li{}` (one-line item, 10pt after).
  - `\ti{}` for italics.
- `CONTACT`/`EDUCATION` headings use the same 12pt heading-to-content gap as `\sect`.
- Spacing is a deliberate scale (see the comment above `\sect`); change the scale, not individual instances.
- Citation counts in the publications section come from Google Scholar (profile user `9Jhj4pwAAAAJ`). Scholar blocks automated access with captchas; do not try to evade this. Ask the user for numbers or use OpenAlex/PubMed/Crossref.

## Identity and content rules

- The author is Sam (Samuel Hart Berman); published genomics work as S. H. Berman, other work as Sam Hart.
- Anything attributed to Susan Berman or Sarah C. Berman is not theirs. Verify author position before adding a paper.
- Add only items the user has confirmed. `work/additions.md` (gitignored) lists candidate additions found by research; once an item is added to the CV (or a correction made), remove it from that file in the same step.
- Fix typos and keep journal names, dates, and "co-authored with" phrasing consistent with neighbouring entries.

## Git

- Branch `master`. Do not commit unless asked. `work/`, `.cache/`, `public/`, and `result` are gitignored.
