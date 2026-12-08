# vlixl.com

The personal site of Valentin Avren (vlixl): computer science, machine
learning, music and writing. Built with Flutter for the web and hosted on
Cloudflare Pages.

Color palette: https://coolors.co/2f5cf2-1796f7-b546e4-ff538e-ff8c28-ffb31d-ffcd00

## Pages

| Address              | What's there                                        |
| -------------------- | --------------------------------------------------- |
| `/`                  | Hero, About, Work, a preview of music and writing   |
| `/music`             | Featured track and every release                    |
| `/music/<name>`      | One song: cover, player, about it, more music       |
| `/writing`           | Every piece of writing, newest first                |
| `/writing/<name>`    | One piece, on a plain page for reading              |

Every page ends with Contact, and the music player keeps playing between
pages.

## Run it

```bash
flutter run -d chrome            # while working, with hot reload
flutter build web --release      # the real site, into build/web
```

To try the built site the way Cloudflare serves it (so addresses like
`/writing` load directly), serve `build/web` with the small script in
`tool/`:

```bash
python3 tool/serve.py 8787       # then open http://localhost:8787
```

## Publish

1. If you added, removed or renamed a piece of writing, update the sitemap
   first: `dart run tool/sitemap.dart`
2. `flutter build web --release`
3. Upload `build/web` to Cloudflare Pages.

Clean addresses (`/writing` rather than `/#/writing`) work because Cloudflare
Pages answers any address it has no file for with `index.html`. That only
happens while there is **no `404.html`** in the site, so don't add one to
`web/`.

### Once, after the first deploy with these changes

- In Google Search Console, submit `https://vlixl.com/sitemap.xml`
  (Indexing → Sitemaps).
- Link previews are cached by the apps that show them. If an old link still
  shows the old preview, ask the app to look again: LinkedIn's
  [Post Inspector](https://www.linkedin.com/post-inspector/), or Facebook's
  [Sharing Debugger](https://developers.facebook.com/tools/debug/). Others
  refresh on their own within about a week.

## Edit content

Most text, the projects, the releases and the social links live in
`lib/data/content.dart`. Search it for `TODO(vlixl)` to find what's still a
placeholder.

### Writing

Each piece is a `.md` file in `assets/writing/`. The file name becomes its
address: `The Great Rabbit.md` → `/writing/the-great-rabbit`.

```
---
title: The Great Rabbit
date: 2026-04-14
kind: Story
note: For my father.
---
The text, exactly as it should look.

A blank line starts a new paragraph or stanza.
```

- `title` is shown as written; `date` (YYYY-MM-DD) sets the order, newest
  first. `kind` (Poem, Story, Essay, ...) and `note` (a line under the title)
  are optional.
- Every line break is kept. `*italic*`, `**bold**` and `***both***` work, and
  a line of just `---` becomes a divider.
- After adding, removing or renaming a piece, run
  `dart run tool/sitemap.dart` so search engines hear about it.

### Music

- Put the `.mp3` in `assets/music/`, then add a `_single(...)` line to
  `Content.releases` with the title (matching the file name), year, two
  colors for the cover and the length in seconds.
- Each song gets its own page at `/music/<name>` (`Dawn's Ode` →
  `/music/dawns-ode`). Until you add a few words to the song's `_single(...)`
  line, "About this piece" says you haven't written about it yet, and "For"
  is hidden:
  `summary: 'One line…', about: 'A few sentences…', instruments: 'Piano'`.
- After adding or renaming a song, run `dart run tool/sitemap.dart`.
- `Content.featured` picks the track shown first and on the home page.
- Covers are two-color gradients for now. Set `coverAsset` on a release to
  use real artwork.

### Work

Add to `Content.projects`. Give one a `url` to make its card clickable;
without one it shows as "Soon".

### Photos

- Shown on the site: `assets/images/` (`portrait.webp` for the home page,
  `piano.webp` for Music, `typewriter.webp` for Writing). Their paths are set
  in `content.dart`.
- Keep originals in `assets/unused/`. That folder isn't part of the site and
  isn't saved in git (it's in `.gitignore`), so big files there cost
  nothing, but back them up somewhere else. Shrink a photo before using it,
  to about 2400 px wide as `.webp` (the current ones are 60–170 KB).

### Fonts

The fonts are bundled in `assets/fonts/` and listed under `fonts:` in
`pubspec.yaml`, so visitors never download them from anywhere else. Only
the styles the site uses are included: Plus Jakarta Sans Regular and
Medium, Outfit Medium (the wordmark), and Newsreader Regular, Italic, Bold
and Bold Italic (the writing pages). To use another weight or style, add
its file there and in `pubspec.yaml`.

### Link preview image

`web/share.jpg` is the picture shown when someone shares a vlixl.com link.
It's drawn from `tool/share/share.svg` (your portrait, the logo, the
wordmark and the tagline). To change it, edit the SVG, then run
`bash tool/share/make.sh`. That needs Inkscape, Python with Pillow and the
Outfit font installed on your computer (`assets/fonts/Outfit-Medium.ttf`).

The text in the preview (title and description) is in `web/index.html`,
next to the `og:` tags.

## Structure

```
lib/
  main.dart             app start, clean URLs
  theme/                palette (the 7 logo colors), text styles, bevels
  data/
    content.dart        site text, projects, releases, links: edit here
    models.dart         Track, Release, SocialLink, Facet, Project
    writing.dart        reads the pieces in assets/writing
    slug.dart           file name → address (shared with tool/sitemap.dart)
  pages/
    routes.dart         every address: which page it shows, tab titles
    page_shell.dart     what every page shares: nav, contact, player,
                        background
    home_page.dart      /
    music_page.dart     /music
    song_page.dart      /music/<name>
    writing_page.dart   /writing
    reading_page.dart   /writing/<name>
    splash.dart         loading screen
  sections/             hero, about, work, more (home previews), music,
                        featured, discography, contact
  widgets/
    brand.dart          ColorBar, Diamond, Wordmark, Eyebrow
    layout.dart         Section, SectionHeader, GridWrap, gutters
    photo_banner.dart   full-screen photo that opens Music and Writing
    prose.dart          lays out a piece of writing
    nav_bar.dart        top bar, phone menu, and the Nav links
    arrow_link.dart     "ALL MUSIC →" style text links
    share.dart          share and copy buttons (share menu on phones)
    geo_button.dart     the beveled button
    hover.dart          hover state for any widget
    reveal.dart         fade-in on scroll
    logo_mark.dart      animated logo
    track_cover.dart    gradient placeholder covers
    backdrop.dart       background shapes
  player/               playback state, controls, the docked player, and
                        media_session.dart (lock screen and media keys)
assets/
  images/               photos shown on the site
  writing/              poems, stories and essays (.md)
  music/                the tracks (.mp3)
  fonts/                the bundled fonts
  unused/               originals, not on the site or in git
web/
  index.html            page title, description, link preview tags
  sitemap.xml           made by tool/sitemap.dart
  robots.txt, share.jpg, icons, manifest
tool/
  sitemap.dart          rebuilds web/sitemap.xml
  serve.py              serves build/web locally, like Cloudflare
  share/                source and script for web/share.jpg
```

To add a page: make it in `lib/pages/` around a `PageShell`, then add it to
`SitePage` and `Routes` in `routes.dart` (its address, the page it builds and
its tab title), and to `tool/sitemap.dart`.
