# FLORA visual direction: Field Frequency

The approved [16-screen concept](concepts/flora-field-frequency-ui-concept.png)
sets the direction for the Android app. FLORA is a camera-first field journal:
playful at discovery, quiet when reading personal notes. The interface uses
scrapbook paper, a pressed-flower accent, violet camera hardware, and a lime
camera action. Plant photos remain the primary content.

## Tokens

| Role | Color |
| --- | --- |
| Paper | `#F8F5F8` |
| Ink | `#241934` |
| Surface | `#FFFFFF` |
| Night | `#21152F` |
| Violet action | `#6948E8` |
| Shutter lime | `#D8F872` |
| Soft lilac | `#F0E7FF` |
| Soft mint | `#DCF2D4` |
| Peach accent | `#FFC5B6` |
| Muted text | `#62576B` |
| Dividers | `#E4DBE8` |

Space Grotesk carries large titles, stamps, and the camera wordmark. DM Sans
carries body text, controls, and captions. Both are bundled for offline use.

## Materials and layout

- A shared paper palette and lime camera action connect the main tabs.
- The camera is assembled from Flutter widgets and painters around the live
  preview. Its translucent housing, screws, circuit traces, viewfinder guides,
  and shutter are interface elements, not a screenshot.
- Personal photos sit in paper frames with small lavender tape details. A
  generated pressed violet is decorative in onboarding, empty states, profile,
  and section covers. It is not a species reference or a plant suggestion.
- Sample catalog entries use distinct glyphs and colors. The eight entries
  remain illustrative until reviewed imagery and botanical content are ready.
- Core actions keep their names across the journey: **Add a plant**, **Find
  plant suggestions**, **Save plant**, and **View in Journal**. The user chooses
  a name or saves Unknown.
- Forms, privacy details, and backups use calmer surfaces and readable
  hierarchy. Decorative elements do not cover controls or user photos.

## Motion and accessibility

Motion is limited to a few brief reveals and shutter feedback. It stops when
Android or FLORA reduced motion is on. Touch targets remain at least 48 dp,
icon-only actions have labels, text scales with system or FLORA preferences,
and status is conveyed in words as well as color.

## Current limits

The concept board shows a possible fuller Plantdex and richer plant imagery.
The running app still uses the small illustrative sample catalog and locally
stored user photos. Live camera and filter performance need physical Android
device checks. Suggestions are model guesses and require the configured cloud
endpoint; they are never automatic identifications.
