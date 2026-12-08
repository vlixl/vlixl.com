# vlixl.com

The portfolio of Valentin Avren (vlixl): computer science, machine learning
and music. Built with Flutter (web).

color pallette: https://coolors.co/2f5cf2-1796f7-b546e4-ff538e-ff8c28-ffb31d-ffcd00

## Run

```bash
flutter run -d chrome            # dev, hot reload
flutter build web --release      # production build → build/web
```

## Edit content

Text, projects, releases, tracks and socials all live in
`lib/data/content.dart`. Search it for `TODO(vlixl)` to find the placeholders.

- **Audio:** put files in `assets/music/`, list that folder under `assets:` in
  `pubspec.yaml`, and set `audioUrl: 'assets/music/name.mp3'` on a `Track`
  (a full `https://` URL works too). A track without audio plays in preview
  mode: the player animates but makes no sound.
- **Projects:** add to `Content.projects`. Give one a `url` to make its card
  clickable; without one it shows as "soon".
- **Cover art:** each release gets a two-color gradient placeholder from its
  `colors`. Set `coverAsset` to use real artwork instead.
- **Photos:** `Content.heroPhoto` (landing screen) and `Content.musicPhoto`
  (music section banner).

## Structure

```
lib/
  main.dart           app root and routes
  theme/              palette (the 7 logo colors), type, beveled shapes
  data/
    content.dart      all site text, releases, links: edit here
    models.dart       Track, Release, SocialLink, Facet, Project
  widgets/
    brand.dart        ColorBar, Diamond, Wordmark, Eyebrow
    layout.dart       Section, SectionHeader, GridWrap, gutters
    geo_button.dart   the beveled button
    hover.dart        Hover: hover state for any widget
    reveal.dart       fade-in on scroll
    nav_bar.dart      top bar and mobile menu
    logo_mark.dart    logo drawn from vectors, animated
    track_cover.dart  gradient placeholder covers
    backdrop.dart     parallax background shapes
  player/
    player_controller.dart  playback state (PlayerScope)
    controls.dart     Equalizer, PlayButton, SpectrumProgress
    player_bar.dart   the docked mini-player
  sections/           hero, about, work, music (featured + discography),
                      contact
  pages/              splash (loading screen), home; add new pages here
                      and register them in main.dart
```
