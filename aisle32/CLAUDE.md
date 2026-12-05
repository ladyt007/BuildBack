# Aisle 32 (working title): project brief and handoff

Read this first. It holds everything decided so far, what is built, and what is left to launch on the
App Store and Google Play. Also read `README.md` (features, file map, tests) and `SHIP.md` (accounts,
export, compliance, listings).

## The idea

A cozy, retro 32-bit-style kids' game that follows a real family errand day and hides everyday life
skills inside play. Original working titles: "Supermarket Sweep" / "Super Super Supermarket Sweep".
The title is NOT final. The name has to be changed anyway (see Open decisions). Characters "James" and
"Sherry" are placeholders based on a real family; defaults and names are fully changeable in game.

It started as a real grocery trip: follow the parent through a busy store pushing a cart, keep up when
she walks, stop safely when she stops or leaves the cart, avoid shoppers and her heels, take corners
safely. James (the player) is based on a real child who is on the autism spectrum and finds shopping
hard, so the game is also a gentle teaching tool for shopping, budgeting and daily routines. It must be
fun first: kids should want to play it without feeling it is a lesson. No shaming, ever.

Audience: kids (especially autistic kids) and their families; fun for any player.

## Decisions made (do not reverse without asking Tanya)

**Look and feel**
- Cozy, low-poly 3D with a retro 32-bit / Roblox-like feel. The 3D world renders small (about 426x240) and is scaled up with nearest filtering.
- Landscape orientation, one-finger touch controls (virtual stick plus a brake pad). Desktop keys for testing.
- Sounds and music are synthesized in code for now (no audio files yet).

**Characters (all changeable in game)**
- The child can be a boy or a girl. Options: skin tone (6), hair color (8), hair style (Short, Long, Puffs, Curly, None, Spiky), shirt color, pants or skirt, name.
- The parent can be Mom, Dad, Grandma, Grandpa, Aunt, Uncle (or any custom title and name), same options plus an optional beard.
- Default child look is based on a reference photo of the real child the game is being gifted to: deep brown skin, short black hair, blue shirt, gray joggers. Default name is James.
- Cart skins (original designs): Classic, Speedster (blue, red fins, unlocked from the start), Midnight Racer (2 stars), Golden Aura (3 stars). He loves Sonic and Dragon Ball, but real characters are protected, so use only original designs inspired by speed and fighter styles (colors, spiky hair, rings, auras). Never draw real characters or use their names or logos.
- This build is planned as a birthday gift, so the first impression and the default look matter.

**Gameplay flow (full day, all playable in the prototype)**
1. Morning: brush every tooth (green gunk and crumbs stay until the tooth is clean). Skip it and the parent faints from the smell cloud, instant retry.
2. Shower: scrub the mud off. Say you are done too early and the parent faints.
3. Store: follow the parent. Smiles go up when you follow well, down on bumps. She waits if you fall far behind. New players get softer bump penalties that fade as hints fade. Third stop triggers a surprise bathroom break (hand washing, then a small bonus).
4. Convince-the-parent bonus: enough smiles lets you ask for a favorite food (cookies, fruit snacks, mac and cheese, editable).
5. Checkout and bagging: heavy things first, eggs and bread on top, cold things in the cold bag, running total next to a budget. Tap the top item in a bag to take it out so nobody gets stuck.
6. Trunk packing: Tetris-style puzzle, tap to turn, drag to place, nothing on eggs or bread, undo always available, no fail state.
7. Home: unload by "doorstep first" or "teamwork" (compare), then check the haul against the receipt. One item is left in the car on purpose.
8. Fridge: put on gloves, check use-by dates against today's date, toss rotten food (obviously rotten items give off green vapor), wipe the spill, take the trash out, wash hands (soap, scrub, germs rub away; "hands up, done" tells you how many germs are left), then pack by zone (raw chicken on the bottom, ice cream in the freezer).
9. Dinner: wash hands, pick a favorite food, take four bites, wipe the sticky table. End of day.

**Settings (parent adjustable)**
Calm mode (slower, longer warnings, no failing), reduced motion, silly smell clouds on or off (when off, rotten food gets a plain green tint instead of moving vapor), brand-free mode (hides sponsor logos), music and sound volumes.

**Design principles**
- Autism-friendly: predictable, no sudden loud sounds, clear warnings (the parent telegraphs stops), calm mode, reduced motion, no timers that punish, no shame. Wrong choices get a kind explanation.
- Behavior-informed learning: break skills into small steps, prompts that fade as the player succeeds (hint level), lots of choice, favorite-food rewards, generalization to real life. Avoid compliance-style framing. Get autistic advisors and families to playtest before release.
- Yucky-stuff scrubbing (teeth, hands, shower, sticky table) is a shared, reusable mechanic (`scripts/scrub_board.gd`).
- Secret bosses are planned (e.g. "Mold Monarch" in the fridge).

**Money (decided approach)**
- Free to download. One-time full-game unlock bought in a parent area (parent gate).
- Sponsor slots: sold DIRECTLY to brands or stores (no ad networks), clearly labeled "Sponsored", never pushy, can be turned off with Brand-free mode, never required to play. Product names in the game are invented until a signed agreement exists.
- No third-party ads or analytics, no tracking, no pay-to-win, no loot boxes, no countdown pressure. Kids' cosmetics are earned, not sold.
- Possible later: school and therapist licenses, parent dashboard.

**Compliance guardrails**
Apple Kids Category rules (no third-party ads or analytics, narrow exceptions), COPPA (amendments effective June 23, 2025, compliance deadline April 22, 2026), CARU ad-labeling. Child-directed app on both stores. Collect nothing; all data stays on the device. Privacy policy page is required on both stores. Have a children's-app attorney review the privacy policy and the sponsor agreement template. Confirm all fees and rules on the official pages before relying on them.

## Tech

- Godot 4.4.x (standard build, not .NET), GDScript, Compatibility renderer, one project exported to iOS and Android. 1280x720, stretch canvas_items/expand, landscape.
- Autoloads: `GameState` (settings, looks, progress, saving to `user://settings.cfg`) and `Sfx` (synthesized audio).
- Collision layers: cart 1, parent 2, shopper 4, static 8.
- `emulate_touch_from_mouse` is on, so mouse equals touch on desktop.
- Menu screens (checkout, home, fridge, dinner, shower, trunk) are `TapScreen` or Control scripts that draw in `_draw()` with placeholder shapes and tap or drag regions. Replace with real art later without changing the rules code.
- Rules are plain functions (for example `Checkout.try_bag`, `Fridge.decide`, `TrunkPack.try_place`), so they are testable headless.

## Tests (headless)

```
godot --headless --import --path .
godot --headless --path . res://tests/looks_test.tscn     # every look combo, customize screen, cart skins
godot --headless --path . res://tests/trunk_test.tscn
godot --headless --path . res://tests/home_test.tscn      # checkout, home, fridge, shower, dinner
godot --headless --path . res://tests/potty_test.tscn
godot --headless --fixed-fps 60 --path . --script res://tests/morning_test.gd
godot --headless --fixed-fps 60 --path . --script res://tests/smoke.gd [-- calm]
```
Delete `user://settings.cfg` between runs (tests reset state, but a stale file can pollute). The smoke
test is a bot; run it several times because the store has randomness. A test that changes scenes can
hang the headless run; guard navigation behind a flag as `shower.gd` does.

## Honest status

- All of the above plays end to end and the logic tests pass, but NOTHING has been seen rendered. The prototype was built and tested headless with a dummy renderer. First job on a real machine: open in Godot, press F5, play the whole day, and list what looks or feels wrong (layout overlaps, text sizes on a phone, touch targets, colors, camera, speeds).
- Art is placeholder shapes. Audio is synthesized beeps and tones.
- The store level can still be failed occasionally by the test bot, which is expected, but have a real person try it.
- No store accounts, signing, export presets, privacy policy, or listings exist yet.

## To do, in order

1. Run it in the Godot editor on desktop, play the whole day, fix visual and feel problems. Test on a real phone and tablet over USB.
2. Real art pass (look in the "My characters" screen first; the child default must look like the reference). Keep original designs only.
3. Real music and sound effects (gentle, no sudden loud sounds), plus a volume safety check.
4. Finish the name: pick a final title, check trademarks and the store name.
5. Accounts: Apple Developer Program (needs a Mac with Xcode; organization account needs a D-U-N-S number), Google Play Console (check the closed-testing requirement for new accounts). Privacy policy page.
6. Export presets: Android (AAB, release keystore, keep it safe), iOS (Xcode project, signing). Final 1024 px app icon. See `SHIP.md`.
7. In-app purchase for the full-game unlock behind a parental gate (Godot billing plugins).
8. Build remaining content: more morning routines (get dressed, socks), item retrieval from a list, budget mini game, secret bosses, sponsor slots, parent dashboard, school codes, accessories (glasses, ear defenders, hearing aids, mobility aid), more store levels and the "find the car" level.
9. Test with family first (TestFlight on iOS, internal testing on Android), then a small group of families plus a teacher or occupational therapist.
10. Store listings (screenshots, trailer, age rating), submit, plan a first update within a month.

## Open decisions for Tanya

- Final game name (placeholder "Aisle 32"; "Supermarket Sweep" is a known TV-show name, so check before using).
- Whether to keep the real family's names and likeness for the public release or switch to fictional defaults (get written okay from the family either way).
- Price of the full-game unlock.
- Sponsor categories she wants to approach first.
- Whether the birthday gift version ships through TestFlight / internal testing first (fastest) before any public release.

## How to work with Tanya

- She is not a programmer. Give short, plain answers, decide for her where there is a conventional default, and ask only when a choice truly changes the result.
- She likes to keep iterating by sending ideas as she thinks of them; keep a running list and fold them in.
- Do not put any company name, personal credits, or tool or AI authorship markers into the game, store listings, privacy policy, or any shipped file.
- Run the headless tests after every change and say plainly what you could and could not verify.
