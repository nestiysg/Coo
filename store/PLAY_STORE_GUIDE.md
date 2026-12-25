# Coo: Google Play guide

What to do in https://play.google.com/console, in order. Package name `com.nestiy.coo` (it can never change).

## Before you start

- [ ] **Check your developer account type** (Settings → Developer account). Google says health apps must come
      from an **Organisation** account, and lists medical apps as an example. Coo covers pregnancy, vaccines
      and check-ups, so expect this to apply. An Organisation account needs a free **D-U-N-S number**, which
      can take up to 30 days. If your account is Personal, sort this out first.
- [ ] **A doctor, midwife or child health nurse has checked Coo's guidance.** Not done yet.
- [x] **Privacy Policy link and health sources in the app**, from the next Android build.
- [ ] **Coo has been tried on a real Android phone:** it opens, email sign-in works, reminders arrive.
- [ ] A review account (the same one as for Apple).

## 1. Create the app
**Create app** → name `Coo by Nestiy`, language English, **App**, **Free**, tick the declarations.

## 2. First upload, by hand (once)
1. Open https://github.com/nestiysg/Coo/actions/runs/51752635980 signed in to GitHub. Under **Artifacts**
   download **coo-aab-4** and unzip it: you get `app-release.aab`. (Kept for 14 days; ask me for a new one.)
2. Play Console → Coo → **Testing → Internal testing → Create new release**.
3. App signing: **Use Google-generated key**.
4. Upload `app-release.aab` and paste the release notes:
```
Welcome to Coo! See what's next each week, log feeds in one tap, and keep your family's records in one place.
```
5. **Next → Save → Start rollout to Internal testing**.
6. **Testers** tab: make an email list of your testers' Gmail addresses, then send them the opt-in link.

## 3. Let GitHub upload the next ones
**Users and permissions** → your service account → **App permissions → Add app → Coo** → tick *View app
information* and *Release apps to testing tracks*. After that, tell me "Release Play test".

## 4. Turn on Google sign-in for Android
1. Play Console → Coo → **App integrity → App signing**: copy the **SHA-1** of the *App signing key*.
2. https://console.cloud.google.com/apis/credentials → project **NestiyWebPage** → **Create credentials →
   OAuth client ID → Android**. Name `Coo Android`, package `com.nestiy.coo`, paste the SHA-1.
3. Tell me "Android Google done" and I'll switch the button on in the next build.

## 5. Store listing (Grow → Store presence → Main store listing)

| Field | Value |
| --- | --- |
| App name (30) | `Coo by Nestiy` |
| Short description (80) | `Know what's next, log feeds and keep your family's records in one place.` |
| App icon | `play/app-icon-512.png` |
| Feature graphic | `play/feature-graphic-1024x500.png` |
| Phone screenshots | `play/screenshots/`, all eight in order |
| Tablet screenshots, video | leave empty |

**Full description**
```
Coo helps parents stay organised, from planning a baby to the first day of school. Nestiy, your friendly guide, shows you what's coming up and keeps everything in one place.

KNOW WHAT'S NEXT
• Six stages: Planning, Pregnancy, Baby, Toddler, Preschool and School
• This week's steps, what's coming up, and a catch-up list if you join later
• Each step says why it matters and gives you a checklist
• Add your own tasks, steps and appointment dates
• Dates for vaccine visits, birth registration and school entry in Singapore, the US, the UK and Australia, and general guidance elsewhere

LOG FEEDS IN ONE TAP
• Time breastfeeds by side, or log a bottle
• See which side was last and when the next feed is due
• Choose your own gap between feeds, with reminders if you want them
• Today's feeds and the last 7 days at a glance

EVERY RECORD IN ONE PLACE
• The Vault keeps notes on check-ups, vaccines, growth, milestones and documents
• Simple weight and height charts
• A calendar of the next 12 months

YOURS TO KEEP
• Start without an account: everything stays on your phone
• Or sign in with your Nestiy account to save your journey and use it on another phone
• Delete your data or your account in the app at any time
• Light and dark themes
• Free, with no ads

Coo gives general information to help you stay organised. It is not medical advice and not a medical device, and it does not diagnose, treat, cure or prevent any condition. Always follow your own doctor, midwife or child health nurse.

Questions? hello@nestiy.com
```

**Store settings:** category **Parenting**, email `hello@nestiy.com`, website `https://www.nestiy.com`.

## 6. App content (Policy → App content)

| Section | Answer |
| --- | --- |
| Privacy policy | `https://www.nestiy.com/privacy-policy.html` |
| Ads | No |
| App access | Some parts need sign-in: give the review account, and add "No sign-in is needed to try the app: tap Explore with a sample family" |
| Content rating | Category *All other app types*; answer **No** to violence, sexual content, drugs, gambling, users interacting, sharing location and purchases |
| Target audience | **18 and over** only. Coo is about children but made for parents |
| News, government, financial features | No |
| Health apps | **Yes, it has health features.** Tick what matches: pregnancy / reproductive health, and vaccine and health records. Don't tick medical device, clinical decision support or research |
| Advertising ID | No |

## 7. Data safety

- Collects or shares user data: **Yes** (when someone signs in). Encrypted in transit: **Yes**.
- Account creation: username and password (add OAuth once Google sign-in is on).
- Delete account URL: `https://www.nestiy.com/delete-account.html`

For each: **Collected** yes, **Shared** no, **Optional**, for **App functionality** (and **Account
management** for name, email and user ID).

| Category | Type |
| --- | --- |
| Personal info | Name, Email address, User IDs, Other info (the child's birth or due date) |
| Health and fitness | Health info |
| App activity | Other user-generated content |

## 8. Go public
- **Organisation account:** open the tested release → **Promote release → Production** → choose Singapore,
  United States, United Kingdom and Australia → **Send for review**.
- **Newer Personal account:** Google first wants a closed test with at least 12 testers for 14 days, and
  may still refuse a health app from a Personal account.
