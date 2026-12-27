# Chisel MVP · OKR 1, 2 and 3 (branch `okr1-mvp`)

This branch rebuilds Chisel as a lean MVP for the ID455 OKR 1 deliverable: *logging a task and getting rewarded is faster than opening the feed.* The old app on `main` is untouched.

- **Installs next to the old Chisel.** App id `com.barkin.chisel.mvp`, name "Chisel MVP", so your current Chisel and its data stay as they are.
- **Build:** every push to `okr1-mvp` builds an APK. Actions tab > latest "Build Android APK (Chisel MVP)" run > artifact **Chisel-MVP-apk**.
- **What's in it:** quick add (plain-language dates like "tomorrow", "until Friday", "for 2 weeks"), voice add, one-tap complete with instant XP and coins, add-as-already-done, tasks that roll over to today, long-term goals split into steps, a calendar with goal ranges (long-press a day, then tap another), a 5-screen onboarding (3 questions → Starter/Striver, plus a tiny habit tied to a routine), Chip with short prompts, a loading skeleton, empty states, and an admin view (Me > Admin view) that checks KR1, KR4 and the 8 KR5 events on the device.

### 0.2.0 · OKR 2: no two users get the same Chisel

- **User model (KR1).** Starter–Striver starts from the 3 onboarding answers and shifts toward what the person actually does over the last 7 days: how often they open the app, how much of what's planned they finish, whether and how many tasks they add per day, whether they are doing more or less than the week before, and how many steps of their big goals they finish. Behaviour counts for up to 70% after 7 active days. Shown under Me > Your style, with a slider to override and "Let Chisel decide again".
- **Nudges (KR2).** Up to 3 a day (remote `notif_cap`), at least 90 minutes apart, timed to the person's usual hour, dropping to 1 a day after 3 ignored in a row.
- **Adaptation (KR3).** Starter: daily target 1–3, 4-of-7-days week instead of a streak, a missed day becomes a rest day, surprise coins, overload warning with a "Move" button. Striver: target = best day + 1, daily streak, a missed day becomes a make-up challenge, best-day bonus.
- **Situations (KR4).** 10 situations × 2 tones = 20 messages, each with a "Why this": habit, morning, evening, rolled, step, deadline, missed, week, comeback, level.
- **Also:** task size (Small/Medium/Big) and "Make it a goal" while adding; calendar tasks listed under Goals > Planned tasks; level-ups now give coins and items; Chip's wardrobe (hats, glasses, colors) to spend coins on.

### 0.3.0 · carve yourself in 60 days (OKR 2 and OKR 3, rewritten 28 Dec)

- **Two ways to do a task.** Mark it later as usual, or do it together: tap **Carve**, or put the phone face down on Today or Stone. Picking it up pauses and shows the minutes. No sound, no vibration, no alarm, and nudges are held back while carving.
- **A part of it counts.** Hold the circle (or open the task): *A little*, *Half*, *All of it*. The rest of the reward comes when it is finished.
- **Effort coins.** 1 coin and 1 XP per minute, up to 60 coins a day, finished or not.
- **Called back.** An unfinished task is first on Home and gets up to 2 nudges with a picture of the stone, then silence.
- **The 60-day camp (Stone tab).** Your own Chip stands in a stone. Each week with enough days of effort frees one of 8 pieces. A missed piece waits and extra days free it later. After day 60, with all pieces out, one last effort steps it off the stone.
- **Starter and Striver rules.** Week goal 4 of 7 / 7 of 7 with 2 skip days; blocks 5→10→20 min / 25 min; missed day forgiven / spend a skip day; small surprises / bigger full-week rewards; put-off tasks come back smaller (40, 20, 5 min) / same size.
- **Moss.** After 2 quiet days moss grows. Wipe it off, a 2-minute carve starts, and the first effort pays 15 coins extra.
- **Using rewards.** Workshop (stones, chisels, robes), 4 camp-only rewards, and *Treats*: tickets for real breaks, bought with coins and used whenever.
- **Getting quieter.** From week 6 one nudge a day and fewer surprises, none in the last 4 days. The dashboard shows how many carvings start without a nudge, week by week.
- **For demos:** Me > Admin view > Demo stone jumps to day 1, 7, 21, 35, 56, 60 or 3 quiet days, and puts your real stone back after.

## Master app: see everyone's data and step in

`master/index.html` is a web dashboard for the team. It shows every tester's events and taps, the OKR 1 key results across all users, day-1 and day-7 return, a funnel, each person's timeline, and lets you message one person or everyone (Chip shows it in their app) and change settings remotely (XP and coin multipliers, voice on/off, Chip's tips).

**One-time setup**
1. Supabase > SQL Editor > New query: paste all of `supabase-master.sql` and Run.
2. Open the master app: https://barkink7.github.io/Chisel/master/ (or open `master/index.html` in a browser).
3. Create an account and sign in. The first account that signs in becomes the only admin.
4. Supabase > Authentication > Sign In / Providers: turn off "Allow new users to sign up", so nobody else can make an account.

Testers' apps (0.1.1 and later) send data every 30 seconds while open. They send anonymous events, taps and screens, the first name if they typed one, and their Starter/Striver score. Task titles, the when & where text and what was said by voice never leave the phone. Each tester can turn sharing off in Me. Open the master app with `?demo` at the end of the address to see it with sample data.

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
