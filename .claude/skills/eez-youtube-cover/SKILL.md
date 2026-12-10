---
name: eez-youtube-cover
description: Make a new EEZ (Ethereum Economic Zone) YouTube video cover / thumbnail in Figma from the existing EEZ cover system, then export it and optionally add it to eez.io/media. Use whenever someone asks for an EEZ YouTube cover, thumbnail, video cover, talk/podcast/fireside/workshop/community-call cover, or "a cover like the others" for an EEZ video. Asks for the video details first, clones the closest existing cover in the Gnosis Brand Figma file, and places the new cover next to the others.
---

# EEZ YouTube cover

New covers are built by **cloning an existing cover** in Figma and swapping its text and photo. Never draw a cover from scratch: the clones carry the logo lockup, EEZ marks, fonts and spacing.

## Before you start

- Claude Code with the **Figma** plugin connected (`/plugin` → install `figma`, then sign in).
- **Edit access** to the Gnosis Brand Figma file below. Ask the design team if the link doesn't open.
- For new speaker photos: macOS 14 or later (background removal uses Apple Vision through Swift, which ships with Xcode's command line tools). Elsewhere, `pip install rembg`.
- For the optional website step: this repository cloned locally and the `gh` CLI signed in.

## Where the covers live

- Figma file: **Gnosis Brand** — `Zp5EQ2ZuyyLDa0mv0tQBze`
- Page: **`   ⮑  Dec 10 - EEZ Covers`** — page id `15033:2`
  https://www.figma.com/design/Zp5EQ2ZuyyLDa0mv0tQBze/Gnosis-Brand?node-id=15033-2
- The finished covers sit in a two-column grid: columns at x = 3139 and x = 4497, each frame 1280×720, rows about 815 px apart (y = 590, 1413, 2204, 3038, 3985…). New covers go in the **first empty grid cell**; if the grid is full, start a new row ~100 px below the lowest cover, left column first.
- The big image at 0,0 ("covers-page 1") is a reference board. Leave it alone.
- **People library**: the section **"People library — cut-out photos (reuse these)"** (id `15077:106`) below the grid. Each card holds a rectangle named `Person / <Full Name>` whose image fill is a ready-to-use cut-out. Names starting with `?` are unconfirmed: ask the person who it is and rename the card when they tell you.
- If a template id below no longer resolves, re-list the page's frames and pick by name/look; the user may have moved things.

## Step 1 — Ask before building

Ask the person for these in one message (use AskUserQuestion where there are options). Do not guess style: confirm the layout and ground with them.

1. **YouTube link** (gives the video id for file names and the site).
2. **What kind of video**: talk, workshop, fireside, podcast, community call, other.
3. **Event or show** (Dappcon, EthCC, ETHGlobal, Devcon, Bankless…).
4. **Speaker name(s)**.
5. **Cover headline**: a short hook, 2–5 words, not the full YouTube title. Offer 2–3 options drafted from the video title if they don't have one.
6. **Speaker photo(s)** — check the people library first (Step 2b). For each speaker already there, say you'll reuse their photo. Only for speakers **not** in the library, ask for a photo: any normal photo works (a clear, well-lit shot of one person, ideally waist-up and at least 1000 px tall); the skill removes the background itself. Ask them to avoid group shots and heavily cropped heads.
7. **Layout** — offer the families below with a recommendation based on the video kind.
8. **Optional**: a partner logo (SVG/PNG), and whether to add the cover to eez.io/media.

## Step 2 — Pick the template

| Family | Look | Template frame ids | Good for |
|---|---|---|---|
| **Green photo** | EEZ green `#3BE57E` ground, black/white headline, B&W cut-out, white outline EEZ mark | `15074:36` (two people, "What is EEZ?"), `15074:57` (one person + small kicker line) | Talks, explainers |
| **Green → purple gradient** | green top half fading to purple `#3F2ACD`; black headline on green, white on purple | `15074:70` (lockup top-left, 3-line title + subline), `15074:113` (one big 4-line title) | Talks, community calls |
| **Black statement** | black ground, white + green headline, small subline, lockup + partner logo, gradient EEZ mark | `15074:83`, `15074:98` | Workshops, technical deep dives, no photo needed |
| **Black speaker** | black ground, "Fireside Chat"-style headline, bold speaker line, B&W photo right | `15074:123` (two speakers), `15074:130` (one speaker) | Firesides, interviews |
| **Podcast** | black, two photos, show logo, red highlight band | `15074:49` | Podcast appearances |

## Step 2b — Get the speaker photos

**Reuse first.** Read the people library (`15077:106`): list its `Person / …` rectangles and match speakers by name (ignore accents and case). A match means you copy that rectangle's IMAGE paint (its `imageHash` and `filters`) onto the cover's photo rectangle in Step 3 — no upload needed.

**New person.** If someone isn't in the library and the person gave you a photo:
1. Cut it out with this skill's script (Apple Vision, runs on macOS 14+, nothing to install). It is in `scripts/cutout.swift` inside this skill's folder:
   `swift <skill folder>/scripts/cutout.swift <photo> <out>.png`
   It writes a transparent PNG cropped to the person, black and white. Add `--color` to keep colour, `--all` to keep every person in the shot. Exit code 3 means no person was found: ask for another photo.
   Not on a Mac: `pip install rembg` then `rembg i <photo> <out>.png`, and let Figma make it black and white in Step 3.
2. Check the cut-out before using it: composite it on EEZ green and look at it (hair edges, missing hands, leftover background). If it's poor, ask for a different photo.
3. Add the person to the library: duplicate any card in `15077:106`, place it in the next slot (4 per row), rename the card and rectangle to `Person / <Full Name>` and the label text, then upload the cut-out onto the new rectangle with `upload_assets` (`scaleMode: "FIT"`). Keep the green fill under the image.

## Step 3 — Build in Figma

Load the `figma:figma-use` skill before any `use_figma` call, and `figma:figma-generate-design` before the first one that changes the canvas. Call `create_session` with the file key first and reuse the session id.

1. **Clone** the template on page `15033:2` (`await figma.setCurrentPageAsync(page)` first), append the clone to the page, move it to the free grid cell, and name it `EEZ Cover — <short title> (<videoId>)`.
2. **Text**: edit only the existing TEXT nodes. Load every font the node uses (`getStyledTextSegments(['fontName'])`) before changing it, and keep the per-word colour/weight pattern of the template (e.g. white word + green word; Black weight for names, Medium for "and"/"at"). Use `setRangeFills` / `setRangeFontName` after replacing characters.
3. **Photo**: find the template's photo rectangle(s) (RECTANGLE with an IMAGE fill).
   - **From the library**: set the rectangle's fills to a single IMAGE paint with the library paint's `imageHash` and `filters`, `scaleMode: "FILL"`.
   - **New upload**: call `upload_assets` with `nodeIds: [<rectangle id>]`, `scaleMode: "FILL"` and `currentPageId: "15033:2"`, then POST the cut-out within 10 minutes:
     `curl -sf -X POST -H "Content-Type: image/png" --data-binary @<cut-out>.png "<submitUrl>"`
     The upload replaces all of that rectangle's fills.
   - Either way, keep the look of the other covers: image filters `saturation: -1` and a little contrast (`contrast` around 0.5–0.65). Then fit the rectangle to the photo **without moving it off the template's spot**: note the rectangle's right and bottom edges, resize it to the image's aspect ratio (height about 720–760 px, so the person isn't stretched), and set x/y so those right and bottom edges stay where they were. Templates hide layers behind the person (e.g. a logo lockup), so moving the photo can uncover them: after placing, screenshot and look for anything newly visible, and either move the photo back or hide that layer.
   - The cover's background is the template's frame fill (green, green-to-purple gradient or black). Never put a photo background back in.
4. Remove template-only layers that no longer apply (e.g. a second speaker photo, a partner logo the video doesn't have).
5. **Screenshot** the new frame (`await frame.screenshot()`) and check it against the rules below. Fix and screenshot once more if needed.

## Design rules (check every cover)

- **Spell EEZ correctly** — double-check every text layer for typos before export.
- Headline font **Geist Medium**, letter spacing −3 %, line height 78–92 %. Sublines Geist Medium/Bold 40–50 px. Names Geist Black.
- Colours only from the system: green `#3BE57E`, purple `#3F2ACD`, black `#000000` / ink `#0A0A0A`, white. Text that crosses the purple part of a gradient turns white; text over white clothing stays black.
- Keep text inside a 5 % margin and keep the **bottom-right corner clear**: YouTube puts the duration there and eez.io puts its play badge there.
- Photos are black and white.
- One EEZ logo lockup per cover; never redraw or resize the logo out of proportion.
- EEZ guardrail: never imply mainnet is live.

## Step 4 — Export

- Export the frame as PNG at scale 1 (1280×720) with `download_assets` (`defaultFormat: "png"`, `defaultScale: 1`) and download the URL right away.
- Save it as `<YYYY-MM-DD>_<videoId>_<slug>.png` in a folder the person names (default `~/Desktop/EEZ-covers/`). YouTube needs under 2 MB; if larger, convert to JPEG quality 90 with `sips`.
- Send the file to the person and give the Figma link to the frame: `https://www.figma.com/design/Zp5EQ2ZuyyLDa0mv0tQBze/Gnosis-Brand?node-id=<frame id with - instead of :>`.
- Uploading the thumbnail to YouTube is done by whoever manages the channel; this skill cannot do it.

## Step 5 — Optional: add it to eez.io/media

Only if the person asked. Work in this repository (`eez-association/eez.io`) and finish with a pull request against `main`.

1. Start from the latest `main`. With write access, branch directly; without it, work from a fork (`gh repo fork eez-association/eez.io`) and keep the fork synced with `gh repo sync <you>/eez.io`. Branch name: `media/<videoId>-cover`.
2. Image: `sips -s format jpeg -s formatOptions 84 -z 540 960 <png> --out pages/assets/media/<videoId>.jpg` (on Linux use ImageMagick: `magick <png> -resize 960x540 -quality 84 <out>`), and copy it to `dist/assets/media/`.
3. If the video is new on the page, copy an existing `<a class="vid">` card in **both** `pages/media.html` and `dist/media.html` and change the link, image, tag line ("Talk · Event") and title. `assemble.py` can't run here (its sources aren't in the repo), and `tools/extra_pages.py` also rewrites other HTML files, so revert those if you run it.
4. Preview with `node serve.mjs` (port 8895) and check /media, then commit, push and open the PR. Ask the person before opening it.
