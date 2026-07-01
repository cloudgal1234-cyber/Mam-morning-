# Audio folder

Place the 4 mixed audio files for the DJ Media Controller here (this maps to
`Files/Audio` in the compiled app, i.e. `File.DirAssets & "/Audio"`).

Required filenames (as referenced by `src/MediaEngine.bas` → `FileForKey`):

| Button | Filename |
|---|---|
| Morning Coffee (קפה של בוקר) | `coffee_mix.mp3` |
| Cooking Grooves (מוזיקה לבישולים) | `cooking_mix.mp3` |
| Nostalgia Trip (נוסטלגיה) | `nostalgia_mix.mp3` |
| Relax & Unwind (רוגע) | `relax_mix.mp3` |

See `PLAYLIST_MORNING_COFFEE.md` in the repo root for a curated tracklist to
build `coffee_mix.mp3` from (export a continuous mix from Spotify/your DAW of
choice, ~45-60 minutes).
