# FLORA

FLORA is an Android-first Flutter prototype for keeping a personal journal of plants you notice. It runs in guest mode and stores journal photos, notes, and game progress locally on the device. When the optional cloud suggestion service is configured, you can send a captured photo to Pl@ntNet for possible names.

## Run locally

Install Flutter and the Android SDK, then run:

```sh
flutter pub get
flutter run
```

The optional plant suggestion Worker is deployed at `https://flora-plant-suggestions.plant-suggestions.workers.dev`. To enable suggestions in a local run, use:

```sh
flutter run --dart-define=FLORA_IDENTIFY_ENDPOINT=https://flora-plant-suggestions.plant-suggestions.workers.dev
```

The Pl@ntNet key is stored as a Cloudflare Worker secret and is never included in the app. See [cloud/plant-suggestions/README.md](cloud/plant-suggestions/README.md) for deployment and limits. Builds without the endpoint still support manual naming and Unknown.

## What the app currently does

- Opens on **Explore**, a scrapbook-style starting page with recent finds and a preview of the sample guide. A dedicated **Plantdex** shows your photographed plants first, with search and a separate sample-guide tab. The center **Add a plant** action opens the camera. New observations require a photo taken in FLORA; gallery imports are unavailable. Field Cam has a square live viewfinder, front/rear switching, five subtle digicam-inspired looks, and a shutter. The square frame is only a preview; captures keep their full aspect ratio.
- Shows captured photos for review. You can add up to four extra views of the same plant; all five photos stay with the saved visit. If the cloud service is configured, tapping **Find plant suggestions** sends the original, unfiltered captures to Pl@ntNet and shows ranked possible names with model scores. You must choose a suggestion; FLORA never silently labels a plant. You can also retake, search the small sample catalog, write your own unverified name, or save as Unknown. An optional nickname, place label, and field note make the entry personal. The place label is typed by the user. An optional approximate location pin can be added on explicit request; it is rounded before local storage and is not sent for suggestions. When a camera look is applied, review lets you save the edited copy or the original. If saving fails or a photo is a duplicate, review stays open with a visible recovery message.
- On first run, explains camera capture, manual naming, and local storage, with a direct path to the first plant. A save confirmation shows the earned XP or saved count and can open the exact saved entry.
- Lists every dated visit in a photo-led Journal, with one print featured and the other visits below. Search names, places, notes, or an ISO date; filter Unknown, noted, multi-photo, or this-week visits; sort oldest or newest first; and clear filters in one tap. Open a visit or its plant page, and use the visit calendar. You can revisit the same plant with a new in-app camera photo, edit its name/nickname/place, add or remove an approximate pin, open the rounded area in an external map, and review its timeline. Then & Now lets you compare any two visits and reset to the first and latest. Each visit can hold extra in-app photos, a note, and a zoomable photo view. You can edit a visit note or delete a visit; deleting the last visit also removes its plant page. Name corrections apply to all visits for that plant and update the Plantdex without awarding XP again. Earned XP remains after deleting a visit.
- Tracks first discoveries, capped repeat XP, daily and weekly quest progress and claims, and two achievement milestones. Quests show the next XP milestone and a suggested next action; they remain optional.
- Shows a searchable Plantdex with personal photo cards and eight illustrative sample entries. The guest profile has a local display name and icon, recent plants, stats, and badges.
- Exports a local FLORA backup file containing linked plants, visits, photos, notes, discoveries, and progress. The Profile or Settings screen can restore a backup after preview and explicit replacement confirmation. Older FLORA backups can also be restored. FLORA does not upload this file. Display name, icon, accessibility preferences, and approximate plant pins are included in current backups.
- Provides Settings for larger text, reduced motion, camera sound and haptics, camera and location permission guidance, local privacy details, backup access, and a confirmed delete-all-local-data action.
- Uses an adaptive Android launcher icon and a custom launch screen.

Plant names are confirmed by the user. Pl@ntNet suggestions are model guesses, not verified identifications; their scores are useful for ranking, not proof. The sample catalog contains eight illustrative entries and is not a reviewed or complete botanical reference. Do not use FLORA to decide whether a plant is safe to eat, touch, or use as medicine.

## What is missing

- A larger, botanically reviewed catalog with distinct, rights-cleared images or artwork for every entry.
- There is no automatic naming, expert verification, or guarantee that a suggested species is correct. Cloud suggestions require an internet connection and a build configured with the deployed endpoint.
- Cloud backup and account sign-in. Exporting and restoring a local backup file can transfer data, but unsaved local data may be lost on uninstall or device loss.
- Social features, notifications, and a more developed progression and reward system.

The scrapbook redesign uses warm paper colors, uneven note edges, taped photo prints, postage-stamp details, and transparent botanical cutouts adapted from the supplied visual references. The bright lime Add button and violet accents keep actions easy to find. Explore, Plantdex, Journal, Quests, profile, review, onboarding, settings, and backup use these materials, with bundled Space Grotesk and DM Sans fonts and short optional `flutter_animate` transitions. The [16-screen concept board](docs/concepts/flora-field-frequency-ui-concept.png) was an earlier direction; some layouts and content on it are aspirational. Collage artwork is decoration, not a plant identification reference. Settings is available from Profile.

Field Cam is built from Flutter widgets and painting around a live camera preview, including its translucent violet housing and controls. Camera looks are creative effects inspired by the general feel of compact digital cameras. They are not official Canon or Sony modes. The live preview approximates the saved treatment; grain appears only after capture. Camera behavior and image processing still need testing on physical devices, especially lower-end phones.

## Screenshots

Captured on the Android emulator after the scrapbook redesign:

<img src="docs/screenshots/explore.png" alt="Explore" width="220" />
<img src="docs/screenshots/plantdex.png" alt="Personal Plantdex" width="220" />
<img src="docs/screenshots/journal.png" alt="Journal" width="220" />
<img src="docs/screenshots/quests.png" alt="Quests" width="220" />
<img src="docs/screenshots/profile.png" alt="Profile" width="220" />
<img src="docs/screenshots/camera.png" alt="Field Cam live preview" width="220" />

## Before release

Review the catalog and all plant safety language with qualified botanical sources, confirm imagery rights, test backup and restore with large real journals and on physical Android devices, and test the camera with real photos. Any future identification feature needs a validated model and a clear way to communicate uncertainty.

