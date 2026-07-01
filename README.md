# Mom's Home Dashboard

A dedicated, "always-on" B4X (B4A/B4i) tablet app for a kitchen/living-room
mounted screen: a digital clock & greeting, a cross-fading family photo
frame, and a 4-playlist DJ media controller.

## Project structure

```
PLAYLIST_MORNING_COFFEE.md   Curated Spotify tracklist for the "Morning Coffee" playlist
src/
  Main.bas                   B4A entry point - boots B4XPages, locks landscape
  Starter.bas                Background service holding the persistent MediaEngine
  MainPage.bas               The dashboard: builds the 3-panel layout, wires everything up
  MediaEngine.bas            Class: cross-platform (B4A/B4i) audio engine behind the 4 buttons
  SlideshowManager.bas       Class: cross-fading photo frame
  ClockManager.bas           Class: clock / date / dynamic Hebrew greeting
  KeepAlive.bas              PreventSleep/AllowSleep - the "Always-On" screen implementation
  Manifest.txt               Manifest Editor additions (permissions, orientation lock)
Files/
  Photos/                    Drop family/pet photos here (see its README.md)
  Audio/                     Drop the 4 mixed audio files here (see its README.md)
```

## How the pieces fit together

- **`MainPage.bas`** is the only file that touches layout. It calls
  `xui.CreatePanel/CreateLabel/CreateButton/CreateImageView` to build the
  Left (Information Hub) / Center (Memories Frame) / Right (DJ Controller)
  panels at 25% / 50% / 25% width, all sized off `Root.Width`/`Root.Height`
  so it scales to any tablet resolution.
- **`ClockManager`** and **`SlideshowManager`** are plain classes that only
  know about the `B4XView` labels/images handed to them - they have no idea
  the layout is code-generated, so you can later swap in a visual-designer
  layout without touching them.
- **`MediaEngine`** lives in `Starter` (a Service module), not in the page,
  so music keeps playing even if the page is rebuilt (e.g. after a rare
  Activity recreation). It hides the B4A `MediaPlayer` vs. B4i
  `AVAudioPlayer` difference behind one simple API:
  `PlayPlaylist(key)`, `TogglePlayPause`, `SetVolume(0..1)`.
- **`KeepAlive.PreventSleep`** is called once in `MainPage.B4XPage_Created`
  and sets `FLAG_KEEP_SCREEN_ON` on Android / `idleTimerDisabled` on iOS -
  the tablet screen will not dim or lock while the app is in the foreground.

## Setup checklist

1. Create a new B4X (B4A recommended for a mounted Android tablet) project
   using the **B4XPages** template.
2. Add the `XUI` library reference (and the community **B4XSeekBar** class,
   used for the volume slider - see the comment at the top of
   `MainPage.bas`).
3. Copy the modules from `src/` into the project (`Main`/`Starter` as their
   respective module types, the rest as Class Modules; `MainPage` as a
   B4XPage).
4. Add your own photos to `Files/Photos/` and audio mixes to `Files/Audio/`,
   updating the filename lists in `SlideshowManager.bas` /
   `MediaEngine.bas` if you rename anything.
5. Apply the manifest additions in `src/Manifest.txt`.
6. Wire up a real weather API call where `MainPage.BuildLeftInfoPanel`
   currently sets placeholder text on `lblWeather`.
7. Build the "Morning Coffee" mix using the tracklist in
   `PLAYLIST_MORNING_COFFEE.md`, export as `coffee_mix.mp3`.

## Customization points (all marked `>>> ... <<<` in the code)

- Background theme color (warm cream vs. slate grey) — `MainPage.BuildLayout`
- Hebrew greeting strings — `ClockManager.GreetingForHour`
- Playlist button labels/colors — `MainPage.BuildRightControlsPanel`
- Audio filenames — `MediaEngine.FileForKey`
- Photo filenames — `SlideshowManager.LoadPhotoList`
