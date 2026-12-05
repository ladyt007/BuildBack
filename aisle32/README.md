# Aisle 32 (working title)

A cozy, retro 32-bit-style grocery-store game that hides everyday life skills inside play.
One codebase builds for iPhone, iPad, and Android.

This is the first playable slice:

1. **Morning routine:** scrub every tooth, then say good morning. Skip it and the cartoon smell cloud makes the parent faint, with an instant retry.
2. **Level 1, follow the parent:** push the cart behind Sherry, stop safely when she stops, take corners wide, and don't bump anyone. Smiles go up when you follow well and drop when you crash.
3. **Convince Mom bonus:** enough smiles lets you ask for a favorite item.
4. **My characters:** change skin tone, hair, and clothes for both characters, and rename them (the parent can be Mom, Dad, Grandma, anyone).
5. **Settings:** calm mode, reduced motion, gentler morning gags, brand-free mode, volume.

## Tech

- Engine: Godot 4.4 (free, open source, no license fees). GDScript.
- Renderer: Compatibility (OpenGL), the widest device support on Android and iOS.
- The 3D world renders at a small size and is scaled up with nearest filtering for the chunky retro look.
- No third-party SDKs, no ads, no analytics, no network calls. Progress and options are saved on the device only.
- Sounds and music are generated in code, so there are no audio files yet.

## Open it

1. Install Godot 4.4.x from godotengine.org (the standard build, not .NET).
2. Open Godot, choose Import, and select this folder's `project.godot`.
3. Press F5 to play. On desktop: arrow keys or WASD to drive, Space to brake, Esc to pause. The mouse acts like touch.

## Where things are

| Path | What it is |
| --- | --- |
| `scripts/game_state.gd` | Settings, customization, progress, saving |
| `scripts/store_level.gd` | Level 1: builds the store, scoring, smiles, results |
| `scripts/cart.gd` | Cart steering and collisions |
| `scripts/sherry.gd` | The parent: moods, warnings, stops |
| `scripts/shopper.gd` | Other shoppers |
| `scripts/hud.gd`, `vstick.gd`, `brake_pad.gd` | On-screen display and touch controls |
| `scripts/brush_teeth.gd` | The morning routine mini game |
| `scripts/portrait.gd`, `customize.gd` | Character portraits and the customizer |
| `tests/` | Headless tests (see below) |

## Tests

```
godot --headless --fixed-fps 60 --path . --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --path . --script res://tests/smoke.gd -- calm
godot --headless --fixed-fps 60 --path . --script res://tests/morning_test.gd
```

The smoke test loads every screen and drives the store level with a simple bot. The morning test checks the brushing and fainting paths.

## Next on the list

- Checkout and bagging, then Find the Car and Trunk Packing (Tetris style).
- Home phase: unload, check the haul, clean out and pack the fridge.
- More morning routines (shower, getting dressed, hand washing).
- Item Retrieval side quests and the budget meter.
- Secret bosses, starting with the Mold Monarch.
- Sponsor slots (see SHIP.md), parent dashboard, school codes.
- Real art, character animation, and recorded music.

See `SHIP.md` for building and publishing to the App Store and Google Play.

## Characters
- The child can be a boy or a girl: any skin tone, hair color, hair style (short, long, puffs, curly, none), shirt, and pants or skirt.
- The parent can be Mom, Dad, Grandma, Grandpa, Aunt or Uncle (or any custom title and name), with the same options plus an optional beard.
- Test: `godot --headless --path . res://tests/looks_test.tscn`

## Trunk packing
After the store, "Next: pack the trunk" opens a Tetris-style puzzle: tap a bag to turn it, drag it into the trunk, and it settles to the bottom. Nothing may rest on the eggs or bread. Undo is always available and there is no fail state.
- Test: `godot --headless --path . res://tests/trunk_test.tscn`

## Full day flow
Morning teeth > store (follow the parent) > checkout and bagging > trunk packing > home (unload the car, check the haul against the receipt) > fridge (check dates, wipe the spill, pack).
- Checkout rules: heavy things in first, eggs and bread on top, cold things in the cold bag. Tap the top item of a bag to take it out.
- Home: choose Doorstep first or Teamwork. One item is left in the car, so checking the receipt matters.
- Fridge: tap an item to see its use-by date next to today's date, then toss or keep. Wrong choices get a kind explanation.
- Store: Sherry waits if you fall far behind; new players get softer bump penalties that fade as hints fade.
- Test: `godot --headless --path . res://tests/home_test.tscn`
- Fridge: rotten items (fuzzy cheese, rotten veggies) give off animated green vapor so it is obvious they should go; the vapor and tint follow the smell-effects and reduced-motion settings.
- Fridge hygiene order: put on gloves, clean out (dates, vapor, spill), take the trash out, wash hands (soap, then scrub), then pack the groceries.
- Yucky stuff you scrub away: teeth have green bits and old-food crumbs that stay until the tooth is nearly clean; hands have wiggly green germs that come off by rubbing (or tapping Scrub six times). "Hands up, done!" tells you how many germs are left if you stop early.

## Added: shower, dinner, bathroom stop, James's starting look
- Morning is now teeth, then shower (scrub off the mud; say you are done too early and the parent faints). The shared rub-away screen is `scripts/scrub_board.gd`.
- Surprise bathroom stop in the store (third stop): the game pauses on a hand-washing screen, then you earn +100 and a few smiles. Turn off with `GameState.side_quests`.
- Dinner after the fridge: wash up, pick a favorite food, take four bites, then wipe the sticky table.
- Default child is "James" with a deep brown skin tone, short black hair, blue shirt and gray joggers. Everything is still changeable on the My characters screen.
- Tests: `res://tests/potty_test.tscn`, and `home_test.tscn` now also covers the shower and dinner.

## Speedy look for James
- Cart skins (original designs): Classic, Speedster (blue with red fins and stripe, unlocked from the start), Midnight Racer (2 stars), Golden Aura (3 stars). Pick on My characters.
- New hair style Spiky, a bright orange top, and a golden-yellow hair color, so he can make a fighter-style hero of his own.
