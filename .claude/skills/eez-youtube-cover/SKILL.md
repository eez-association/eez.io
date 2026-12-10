---
name: eez-youtube-cover
description: Make a new EEZ (Ethereum Economic Zone) YouTube video cover / thumbnail in Figma from the existing EEZ cover system, then export it and optionally add it to eez.io/media. Use whenever someone asks for an EEZ YouTube cover, thumbnail, video cover, talk/podcast/fireside/workshop/community-call cover, or "a cover like the others" for an EEZ video. Asks for the video details first, clones the closest existing cover in the Gnosis Brand Figma file, and places the new cover next to the others.
---

# EEZ YouTube cover

New covers are built by **cloning an existing cover** in Figma and swapping its text and photo. Never draw a cover from scratch: the clones carry the logo lockup, EEZ marks, fonts and spacing.

## Before you start

- Claude Code with the **Figma** plugin connected (`/plugin` → install `figma`, then sign in).
- **Edit access** to the Gnosis Brand Figma file below. Ask the design team if the link doesn't open.
- For the optional website step: this repository cloned locally and the `gh` CLI signed in.

## Where the covers live

- Figma file: **Gnosis Brand** — `Zp5EQ2ZuyyLDa0mv0tQBze`
- Page: **`   ⮑  Dec 10 - EEZ Covers`** — page id `15033:2`
  https://www.figma.com/design/Zp5EQ2ZuyyLDa0mv0tQBze/Gnosis-Brand?node-id=15033-2
- The finished covers sit in a two-column grid: columns at x = 3139 and x = 4497, each frame 1280×720, rows about 815 px apart (y = 590, 1413, 2204, 3038, 3985…). New covers go in the **first empty grid cell**; if the grid is full, start a new row ~100 px below the lowest cover, left column first.
- The big image at 0,0 ("covers-page 1") is a reference board. Leave it alone.
- If a template id below no longer resolves, re-list the page's frames and pick by name/look; the user may have moved things.

## Step 1 — Ask before building

Ask the person for these in one message (use AskUserQuestion where there are options). Do not guess style: confirm the layout and ground with them.

1. **YouTube link** (gives the video id for file names and the site).
2. **What kind of video**: talk, workshop, fireside, podcast, community call, other.
3. **Event or show** (Dappcon, EthCC, ETHGlobal, Devcon, Bankless…).
4. **Speaker name(s)**.
5. **Cover headline**: a short hook, 2–5 words, not the full YouTube title. Offer 2–3 options drafted from the video title if they don't have one.
6. **Speaker photo(s)**: local file path(s), ideally a **cut-out** (transparent PNG, person only) at least 1000 px tall. The covers place people straight on the coloured ground, so a normal photo shows its background as a grey block. If they only have a normal photo, say so and offer: they cut it out first (remove.bg, Photoshop, Figma "Remove background"), or use the **Black statement** layout, which needs no photo.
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

## Step 3 — Build in Figma

Load the `figma:figma-use` skill before any `use_figma` call, and `figma:figma-generate-design` before the first one that changes the canvas. Call `create_session` with the file key first and reuse the session id.

1. **Clone** the template on page `15033:2` (`await figma.setCurrentPageAsync(page)` first), append the clone to the page, move it to the free grid cell, and name it `EEZ Cover — <short title> (<videoId>)`.
2. **Text**: edit only the existing TEXT nodes. Load every font the node uses (`getStyledTextSegments(['fontName'])`) before changing it, and keep the per-word colour/weight pattern of the template (e.g. white word + green word; Black weight for names, Medium for "and"/"at"). Use `setRangeFills` / `setRangeFontName` after replacing characters.
3. **Photo**: find the template's photo rectangle(s) (RECTANGLE with an IMAGE fill). Call `upload_assets` with `nodeIds: [<rectangle id>]`, `scaleMode: "FILL"` and `currentPageId: "15033:2"`, then POST the bytes to the returned `submitUrl` within 10 minutes:
   `curl -sf -X POST -H "Content-Type: image/png" --data-binary @<photo> "<submitUrl>"`
   The upload replaces all of that rectangle's fills with the new image. After upload, make it black and white if it isn't: set the image paint's `filters: { saturation: -1 }` (clone fills, edit, reassign). Resize/move the rectangle so the head sits like the template's.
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
