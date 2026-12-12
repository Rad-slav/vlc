# VLC Redesign (Juxtopposed Edition)

A working Qt 6 / QML implementation of [Juxtopposed's VLC Redesign](https://www.figma.com/community/file/1691465999134370980/vlc-redesign) (walkthrough: [I Redesigned VLC After 25 Years](https://www.youtube.com/watch?v=ERFeOgqk324)) built directly inside a fork of [videolan/vlc](https://github.com/videolan/vlc) (VLC 4.0).

## Implemented Redesign Architecture

### 1. Design System (`modules/gui/qt/style/` & `maininterface/`)
- **Neutral Surfaces & Reduced Contrast Glare**: Neutral deep greys (`#141414` / `#181818` / `#202020` / `#2A2A2A`) in dark mode and crisp soft whites (`#FAFAFB` / `#F2F2F4` / `#FFFFFF`) in light mode.
- **9 Curated Accent Colors + Custom Hex (Live Switching)**:
  - Default VLC Orange (`#FF8800`), Coral Red (`#EF4444`), Amber Gold (`#F59E0B`), Emerald (`#10B981`), Teal (`#14B8A6`), Sky Blue (`#3B82F6`), Indigo (`#6366F1`), Violet (`#8B5CF6`), Rose (`#EC4899`), plus any custom `#RRGGBB` hex or System accent.
  - Updates the entire Qt/QML `SystemPalette` live without restart via `MainCtx.accentColor`.
- **Typography & Soft-Rectangular Geometry**:
  - `Inter` UI font stack + `DM Mono` monospace stack for timestamps, counters, and technical metrics (`VLCStyle.fontFamilyUI`, `VLCStyle.fontFamilyMono`).
  - Soft-rectangular border radii (`4dp`, `6dp`, `8dp`) preserving VLC's geometric identity without pill-shaped clutter.

### 2. Player UI (`modules/gui/qt/player/`)
- **Quiet Left-Aligned Bottom Control Bar**:
  - Left: `Previous`, emphasized `Play/Pause`, `Next`.
  - Right: dedicated `Subtitles` popover, `Audio & Output` popover (with Video tracks tab), `Play Queue`, `Inspector` side panel toggle, **Sideways Traffic-Cone Volume Slider**, and `Fullscreen`.
  - Centered layout remains available as an alternate toolbar profile.
- **Thick Seek Bar**: `8dp` (`11dp` on hover) track with live accent progress, chapter markers, `DM Mono` timestamps on left/right, hover chapter/time card, optional audio-waveform overlay, and interactive subtitle cue timing strip.
- **Auto-Hiding TopBar**: Remains hover-accessible in both windowed and fullscreen modes; shows compact library drawer trigger, clickable Folder/Show breadcrumb chip, unified menu, title, PiP, Bookmarks/Chapters toggle, Queue toggle, and Fullscreen.
- **Centered Bottom Resume Toast**: Floating soft-rectangular prompt above the seek bar with Continue, Dismiss, and countdown progress bar.
- **Docked 4-Tab Right Player Inspector (`PlayerInspectorPanel.qml`)**:
  - **Subtitles**: Sliders for primary/secondary delay & speed, font family, Relative vs. Precise (px) size mode, outline/margin, default language, **Show Presets** (`QSettings`), and subtitle timeline toggle.
  - **Audio**: Track & audio output device picker, audio delay slider, friendly EQ preset cards, and 10-band Equalizer sliders.
  - **Video**: Aspect ratio, crop, deinterlace, friendly video preset swatches, flip/rotate, and brightness/contrast/saturation/gamma sliders.
  - **Playback**: Speed slider & quick pills, A-B loop, reverse, **Sleep Timer** with live countdown, waveform seekbar toggle, subtitle timeline toggle, and Media Metadata HUD toggle.
- **Bookmarks & Chapters Side Drawer** (`Ctrl+B` quick bookmark + chapter list) & **Compact Library Drawer** (browse/enqueue without leaving playback).
- **Audio Player Mode**: Elevated album artwork card, ambient artwork blur, and waveform seekbar.

### 3. Library, Queue & Settings (`maininterface/`, `medialibrary/`, `playlist/`, `dialogs/`)
- **Sidebar & Pinning**: Clean top-level navigation with persistent Pinned items (`QSettings`) and Recent Files access.
- **Refreshed Home & Browse Controls**: Non-blank Home dashboard (`NoMedialibHome` + `HomePage`) with quick open actions and recents; explicit toolbar View Mode icon, Sort dropdown including **Unwatched first** / **Watched first**, and folder breadcrumbs.
- **Queue UX**: Clear "Queue" terminology distinct from saved "Playlists", with drag-and-drop empty state.
- **13-Category Searchable Settings (`SettingsDialog.qml`)**: General, Interface, Privacy, Controls (with direct Hotkeys access), Playback, Video, Audio, Subtitles & OSD (human-readable subtitle autodetection dropdown + pressed-shortcut OSD toggle), Library, Network, Performance, Recording & Casting, Extensions — with Basic on top, expandable Advanced underneath, and `(i)` info tooltips.
- **Onboarding & Toolbar Editor**: First-run accent picker & essential shortcuts intro page; framed dashed drop zones in Toolbar Customization.

## Building & CI

GitHub Actions (`.github/workflows/build.yml`) compiles and verifies using VideoLAN's official build containers:
- `linux-qt-meson`: Meson + Ninja build on `vlc-debian-unstable` + Qt unit/QML tests.
- `win64-package`: Cross-compiled Windows 64-bit package (`.zip`) using `vlc-debian-win64-posix` and prebuilt contribs.
