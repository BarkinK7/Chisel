# Chisel MVP · OKR 1 demo (branch `okr1-mvp`)

This branch rebuilds Chisel as a lean MVP for the ID455 OKR 1 deliverable: *logging a task and getting rewarded is faster than opening the feed.* The old app on `main` is untouched.

- **Installs next to the old Chisel.** App id `com.barkin.chisel.mvp`, name "Chisel MVP", so your current Chisel and its data stay as they are.
- **Build:** every push to `okr1-mvp` builds an APK. Actions tab > latest "Build Android APK (Chisel MVP)" run > artifact **Chisel-MVP-apk**.
- **What's in it:** quick add (plain-language dates like "tomorrow", "until Friday", "for 2 weeks"), voice add, one-tap complete with instant XP and coins, add-as-already-done, tasks that roll over to today, long-term goals split into steps, a calendar with goal ranges (long-press a day, then tap another), a 5-screen onboarding (3 questions → Starter/Striver, plus a tiny habit tied to a routine), Chip with short prompts, a loading skeleton, empty states, and an admin view (Me > Admin view) that checks KR1, KR4 and the 8 KR5 events on the device.

## Working on the MVP (for teammates)

1. **Get access.** Ask Barkın to add you as a collaborator (Settings > Collaborators). Don't fork: forks can't use the signing key, so their APKs won't install over Chisel MVP.
2. **Start a branch from the MVP:**
   ```bash
   git clone https://github.com/BarkinK7/Chisel.git
   cd Chisel
   git checkout okr1-mvp
   git checkout -b mvp-1.1
   ```
   Name it `mvp-something`: every push to a `mvp-*` branch builds an APK on its own.
3. **Edit `www/index.html`.** The whole app is that one file. Open it in Chrome with the phone view in DevTools to try changes. Voice and notifications only work in the installed app. Me > Admin view shows the KR checks and every recorded event.
4. **Raise the version in two places, the same number:** `"version"` in `package.json` and `const VERSION` in `www/index.html`.
5. **Get the APK.** Actions tab > latest "Build Android APK (Chisel MVP)" run on your branch > artifact **Chisel-MVP-apk**. It installs over Chisel MVP and keeps its data.
6. **Merge back.** Push your branch and open a Pull Request into `okr1-mvp` (never into `main`, which is the old Chisel).
7. **Never commit keys.** No keystore file, no Supabase secret or service_role key. Only the publishable key may appear in code.

---

# Chisel

Carve your best self. A habit and goal app where Chip, a little marble mascot, climbs from Merchant to God as you finish tasks, keep streaks and reach big goals with friends.

- `www/index.html` is the whole app. `www/cloud.js` holds the friends database address.
- `supabase-setup.sql` creates the friends database (run it once in Supabase).
- `android-res/` holds the Chip app icon at every Android size, and the white Chip icon for notifications.

## Builds

- Every push to `main` builds an APK: **Actions** tab > latest run > **Chisel-apk**.
- Every published **Release** (for example `v1.1`) builds an APK and attaches it to that release, so each version stays downloadable.
- Builds are signed with the key in the `CHISEL_KEYSTORE` secret, so a new version installs over the old one and keeps your data. Keep a copy of that key somewhere safe.
- The version shown on the phone comes from `"version"` in `package.json`. Raise it before each release.
- Name each release tag `v` + the version, like `v1.2` or `v1.3`. From 1.2 on, the app checks the latest release and shows an **Update** card when a newer one exists.

## What's in 1.2

- Two currencies: Drachma (earned by doing, buys most items) and Ambrosia (rare, buys Streak Freezes, Pardons and the Ambrosia collection of special items). Old coin balances were recalculated; bought items stay.
- New ranks offer several rewards to choose from. Halos come only from ranks; bought halos were refunded.
- Learn-by-doing onboarding, a "first week" path with 7 gifts, a daily pace and weekly pace suggestions.
- Streak Freeze (covers a missed day) and Pardon (clears a missed task's penalty). Undo now takes back every reward an action gave.
- Friend requests with accept and decline, friend and invite rewards, your own profile card, league banners on profiles.
- Up to three varied reminders a day with a white Chip status icon, and an in-app update card.
- Goal steps show up in the day's task list. Calmer typography with embedded Nunito and Fredoka fonts, a lower tab bar and a new add button.
- 1.2.1: the Ambrosia collection (Galaxy, Molten gold, Frost crystal, Phoenix wings, Golden aura, Crown of stars, Apollo's flame, Aurora), Freeze and Pardon paid in Ambrosia, tap your profile header to see your card, goal steps always on Home, the add button back in the app's style, original font weights with lighter counters.
- 1.2.2: nothing overlaps on Chip any more. Held items stay in front of hair and hats, neck pieces sit under beards, the mouth shows over mustaches, and every hat that sits on the crown tucks tall hair in.
- New items: 7 hairstyles, 4 beards, 5 hats, 5 extras, 3 eyes, 3 mouths, 3 colors, 2 hair colors. Hats no longer clash with tall hair.
