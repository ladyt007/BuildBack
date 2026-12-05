# Aisle 32: Game Design and Launch Plan

(Formerly "Supermarket Sweep". Where this document says Supermarket Sweep, read Aisle 32. See DECISIONS.md for newer decisions, which win over anything here.)

## Vision
A retro-arcade grocery-store game that doubles as practice for real life: following a parent, staying within a budget, working from a list, trying new foods, and daily routines. It started from a real trip to the store with Sherry and James. James is autistic, and a busy supermarket is hard: crowds, noise, a parent who stops without warning, and a list to follow. The game turns that trip into something fun to master so a child can rehearse it first.

- Who it's for: kids, especially autistic kids, and their families. Fun for any player.
- What it's not: a lesson with a game painted on top. Learning comes from play; the player is never shamed for mistakes.

## Core gameplay: follow the parent
You push the cart behind Sherry through a busy store and keep up without crashing.

Loop: (1) Sherry walks, browses, drops items in the cart. (2) She stops without warning or walks away to chat or grab something. (3) You pull the cart safely aside and wait. (4) She heads off and you follow, taking corners wide and keeping a safe gap.

Player must avoid other shoppers, turn corners properly, never knock a display, never bump Sherry's heels (costs points).

Scoring: points for smooth following, safe stops, clean corners. A "happy smiles" meter fills when you do well and drops when you rush or crash. Enough smiles earns the Convince Mom bonus.

Cart feel: responsive with a little retro float. Forgiving steering, braking easy to learn and satisfying to master.

Sherry's AI: moods that decide pace and stops: Browsing (slow, frequent stops), In a Hurry (fast, few stops), Chatting (long stops), Distracted (changes direction). Behavior is learnable, not random. Early levels telegraph a stop (she slows, turns her head); later levels give less warning. Calm mode keeps signals on for every level.

Other shoppers: NPCs with simple patterns (slow walker, running kid, shopper reaching for a shelf). Lively but never unfair.

## Learning goals (skill to mechanic)
| Real-world skill | Game mechanic |
| --- | --- |
| Staying with a parent in a crowd | Follow-the-parent loop, safe stops |
| Reading a grocery list | Item Retrieval: right items, size, color |
| Budgeting | Play money, per-level limit, running total on screen |
| Spotting sales | Weekly Flyer: some sale items unmarked on the shelf |
| Comparing prices | Unit-price tags in later levels |
| Self-control and choice | Put Back: return wrong items |
| Negotiating with a parent | Convince Mom: earn smiles, then ask for a favorite item |
| Trying new foods | Sample Taste Test (no pressure) |
| Checkout | Pay with play money, bag so eggs and bread are not crushed |
| Packing and spatial planning | Trunk Packing, Tetris-style |
| Food safety | Expiration dates and spoiled food (Seek the Mold boss) |

Favorite foods as rewards: before a level the player or a grown-up picks a few favorites (mac and cheese, cookies, candy, fruit snacks, a specific chip). Enough smiles lets you convince Mom to buy one; it appears in the car at the end.

Parent/teacher settings: set the grocery list, budget, and store layout to mirror their real store and weekly list.

## Levels, side quests and mini games
A full level is a day in the life: get ready at home, ride to the store, shop with Sherry, check out, pack the trunk, then unload and put everything away at home.

Side quests during the shop:
- Item Retrieval: Sherry takes a call and sends you for items on her list. Score is percent correct; low score means retry.
- Item Matching: match products to shelf, brand or label.
- Put Back: return wrong items you or Sherry picked up for bonus points.
- Weekly Flyer: always open on screen; some sale items are unmarked on the shelf.
- Budget Mode: spending limit with a running total; go over and you must put something back.

Sample Taste Test (bonus): samples are offered and the player chooses how far to go: look, smell, touch, lick, taste. Every step earns points; skipping is always allowed; nobody fails for refusing.

Boosts: Express Shopping (super speed), Magnet (pulls nearby list items into the cart).

Convince Mom (major bonus): with enough smiles, ask Sherry for a favorite item through a short mini game (right moment, right words).

Checkout and Bagging: pay with play money, bag heavy items first, fragile on top.

Find the Car: short parking-lot obstacle walk with the cart; watch for moving cars; find your car by color or light blink.

Trunk Packing (Tetris-style): bags and boxes as shaped blocks; rotate and fit so the trunk closes. Fragile and cold items add rules at higher levels (frozen food in the cooler bag).

First playable version scope: core following loop, Item Retrieval, simple budget, Trunk Packing. Everything else comes in updates.

## Get ready: life skills hidden in the morning routine
Every day starts at home. The player gets James ready; life skills ride inside funny, fast mini games.
- Brush teeth; get dressed (socks, clothes); shower.
- Skipped hygiene leads to a gentle gag: green vapor, Mom faints, retry. Never shown as "dirty" or "bad".
- Sensory options: choose the water sound, turn off the stink-cloud effect, pick clothing styles.
- Parents and teachers see in settings which routines were practiced.
- Build order: the teeth-brushing opener is cheap, gets a laugh, teaches the idea of the whole game. Include in the first playable.

## Home phase: unload, unpack, and the fridge challenge
1. Unload the car, two methods: Doorstep Method (carry everything to the door, then inside) or Teamwork Method (split the load with Sherry or pass bags in a chain). The game shows how each plays out (time, effort, dropped bags); neither is wrong. Bulk-store trips (Costco, BJ's, Sam's Club) have more bags and heavier loads and are a good home for tastings.
2. Check the haul: compare the list to what's in the house.
3. Clean out the fridge: find smelly or old items; James holds his nose ("This stinks!"); tap each item and compare its date to today's date on screen; good items stay, expired go in the trash; wipe sticky spills. The Mold Monarch boss can hide at the back.
4. Pack the fridge (Tetris-style): shelves and drawers with food-safety scoring (raw meat on the bottom shelf, dairy and eggs in the cold zone, produce in drawers, frozen items straight to the freezer). Cold items first; gentle melt meter on ice cream, no harsh timers early.
Success gives a big smile reward; the rest goes to the pantry.
Design notes: the stink is a cartoon green cloud and James's reaction, never a gross close-up, with a setting to turn it off. Date checking teaches a real habit. Teamwork shows cooperation as well as independence.

## Secret bosses and hidden moves
| Secret boss | How to find it | What it teaches |
| --- | --- | --- |
| Seek the Mold (Mold Monarch) | Find the one spoiled item on a shelf, then defeat the boss by checking dates and tossing expired items | Reading expiration dates, food safety |
| Price Tag Phantom | Appears when you grab an item without checking its price tag | Comparing prices, unit price |
| Freezer Aisle Yeti | Unlocks if you shop the frozen aisle last | Order of shopping, cold food |
| Rush Hour Crowd | Final boss: a packed Saturday-afternoon store | Everything at once |

Hidden moves: button codes unlock a cart color or goofy horn; finding every flyer item in a level reveals a bonus aisle; a perfect smile meter unlocks a golden cart. Bosses are puzzle or timing challenges using normal game skills, never violence; failing just restarts the fight.

## Characters and customization
Defaults are James and Sherry; every player can make them look like their own family.
- Player character: skin tone, hair style and color, face, clothes (shirts, pants, shoes, hats, backpack). Accessories include glasses, headphones or ear defenders, hearing aids, mobility aid. Boy or girl.
- Parent: skin tone and race, hair, clothes, age, body type. Can be mom, dad, grandparent, aunt, uncle, sibling.
- Unlockables: outfits and cart skins earned by smiles and level completion, never sold to kids.
- Players can rename both characters.

## Look, sound and tech
- Art: low-poly 3D, warm cozy palette, chunky characters, soft lighting, rounded friendly faces. Grocery items bold and readable at a glance.
- Retro feel: arcade scoring, lives as smiles, high-score board, short levels, bright pop-up text ("Nice turn!").
- Audio: chiptune music with a calm option; soft effects; store crowd, music and announcements adjustable separately. The in-game store can be quieter than a real one.
- Engine: Godot 4 (free, cross-platform). Core pieces: cart physics, Sherry/NPC state machines with pathfinding, customization system, grid-based packing puzzles, parent/teacher settings, on-device save and profiles.
- Platforms: tablets and phones first, PC and Steam later.

## Autism-friendly design
Autistic people are not all alike, so these are settings the player chooses.
- No shame, no scary failure: "try again" with calm sound; no harsh buzzers, flashing or yelling.
- Predictable rules: the same cue always means the same thing.
- Sensory controls: separate volume sliders, reduced motion, no flashing, low-crowd mode.
- Visual supports: pictured shopping list, clear budget bar, progress map.
- Pace controls: pause anytime, no hard timers early, optional "slow Sherry" mode.
- Choice over pressure: food rounds optional; skipping is valid.
- Real-store practice: optional photo-based "my store" layout to rehearse before a trip.
- Reading levels: short text, voice-over option, pictures for every item.
- Teaching approach: small steps, fading hints, positive reinforcement. Avoid compliance-focused framing that autism self-advocates criticize.
- Involve autistic adults and kids (starting with James) as playtesters; consider an autistic consultant and an OT or special-ed teacher to review the learning design.
- Claims: a practice and learning tool; never claim it treats or cures anything.

## Path to market
Phases: (1) protect and name: trademark search, domain and app-store name check; (2) prototype: one store, one level; (3) playtest with James, other families, a teacher or OT; (4) production build: final art, customization, 5 to 8 levels, first secret boss, parent/teacher settings, sound; (5) compliance and polish: privacy review, accessibility check, device testing; (6) launch on Apple App Store and Google Play, then Steam, with press kit and trailer; (7) updates: stores, bosses, outfits.

Team: game developer, 3D artist, sound person, producer; she and Claude are developing it, so hire only where needed.

Store fees (approximate, confirm before budgeting): Apple Developer Program about $99/year; Google Play about $25 one-time; Steam about $100 per game.

Funding to explore: self-fund the prototype; grants for accessible and educational tech and disability projects; partnerships with autism organizations, schools and therapy providers; crowdfunding once there is a demo and trailer.

Business model: direct brand sponsorships and school/clinic licenses; no ads. Sponsor slots, Brand-free mode, parent gate, class codes and license keys, privacy-first analytics (see DECISIONS.md). Choose sponsors carefully (suitable for children; be thoughtful about heavily sugared products starring in a game that teaches shopping choices). Do not set sponsor prices until there are real player numbers. Start with local and regional grocers, family businesses, and hygiene and household brands.

Legal checks (get professional advice): COPPA for under-13 users (collect little data, offline-first); Apple Kids Category and Google family policies; no real brand names or logos without permission; written agreements with every developer and artist so she owns the game, art and code.

Marketing: the story is the hook, a mom who built a game from a real trip with her son. Reach autism parent communities, special-ed teachers, OTs and family bloggers. A short demo video of the cart-and-mom chase does most of the selling.

Next steps:
- [ ] Final name and trademark check
- [ ] Lock first-version scope
- [ ] Rebuild playable prototype
- [ ] Have James and family try it
- [ ] Look into grants and autism-organization partners
- [ ] Confirm the legal checks with a lawyer
