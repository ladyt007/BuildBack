# Building and publishing

Plan: one Godot project, exported twice (iOS and Android). Fees and store rules change, so confirm
each item on the official page before you rely on it.

## 0. Decisions to make first

| Decision | Recommendation |
| --- | --- |
| Final name | Pick one and check trademarks and the app-store name before art and branding. "Aisle 32" is a placeholder. |
| App/bundle ID | Reverse-domain style you control, for example `com.yourstudio.aisle32`. Use the same ID on both stores. |
| Audience setting | Child-directed (under 13). This sets privacy and ad rules on both stores. |
| Price | Free to download, with a one-time full-game unlock bought in a parent area. Test the price. |

## 1. Accounts (start now, they take days)

- **Apple Developer Program** (about $99 a year). Needs a Mac with Xcode to build and upload. Register as an individual or, better, as an organization once the LLC is set up (needs a D-U-N-S number, which can take a few weeks).
- **Google Play Console** (one-time fee, about $25). New personal accounts may need a closed test with a minimum number of testers before production release; check the current requirement.
- A **privacy policy** web page for the game. Required by both stores. For a child-directed game it must say what is collected (this build collects nothing).

## 2. Export setup (in the Godot editor)

1. Editor > Manage Export Templates > download the 4.4.x templates.
2. **Android:** install the Android SDK and JDK, set paths in Editor Settings > Export > Android, create a release keystore (keep it and its password safe; losing it blocks updates), then Project > Export > Add > Android. Turn on "Use Gradle Build" and export an **AAB** for Google Play. Orientation is already landscape.
3. **iOS:** on a Mac with Xcode, Project > Export > Add > iOS. Fill in the App Store Team ID, bundle ID, and the version. Export the Xcode project, open it in Xcode, set signing, and archive.
4. App icon: replace `icon.svg` with final art (1024x1024 PNG for iOS).

## 3. In-app purchase (the full-game unlock)

- Put it behind a **parental gate** (for example, "hold for 3 seconds" or a simple adult question).
- Use Godot's official iOS and Android billing plugins. The iOS one uses Apple's StoreKit; a native plugin can also be written in Swift/Objective-C if needed.
- No loot boxes, no countdown timers, no pressure messages.

## 4. Kids and family compliance checklist

- [ ] Mark the app as made for kids / child-directed in both stores.
- [ ] No third-party ads or analytics SDKs (Apple's Kids Category says kids' apps should not include them, with narrow exceptions).
- [ ] No data leaves the device; if that changes, update the privacy policy and get verifiable parental consent where required (COPPA).
- [ ] Sponsor content is sold directly, clearly labeled "Sponsored", and can be turned off (Brand-free mode already exists).
- [ ] Invented product names in the game; no real brand logos without a signed agreement.
- [ ] Have a children's-app attorney review the privacy policy and the sponsor agreement template.

## 5. Store listings

- Short and long description, keywords, screenshots (phone and tablet sizes), and a 30-second trailer of the cart-and-mom chase.
- Age rating questionnaire on both stores.
- Mention that autistic advisors and families helped test the game, once that is true.
- Do not claim the game treats or cures anything.

## 6. Test before you release

1. Internal test with your own family (TestFlight on iOS, internal testing track on Android).
2. A small group of families, a teacher, and an occupational therapist. Note where kids get stuck.
3. Test on an older, low-end Android phone and an older iPad for speed. The renderer choice (Compatibility) and small render size are meant to keep this smooth.

## 7. Release and after

- Submit for review on both stores. Reviews usually take from a day to about a week; plan buffer time.
- Plan a first update within a month: more morning routines, secret bosses and more store levels, based on feedback. (Checkout, trunk, home, fridge, shower and dinner are already in the prototype.)
- Sponsor slots and the parent dashboard come in the next build, once there are real player numbers to show sponsors.
