# Photos folder

Place the family/pet photos for the "Digital Memories Frame" slideshow here
(this maps to `Files/Photos` in the compiled app, i.e. `File.DirAssets & "/Photos"`).

Update the filename list in `src/SlideshowManager.bas` → `LoadPhotoList` to
match whatever you add here. JPG or PNG both work; for best performance on
older tablets, pre-resize photos to roughly the screen's center-panel
resolution (e.g. 1200x1600) before adding them.

Expected filenames (as referenced by the sample code):
- family_01.jpg
- pet_01.jpg
- family_02.jpg
- family_03.jpg
- pet_02.jpg
- family_04.jpg
