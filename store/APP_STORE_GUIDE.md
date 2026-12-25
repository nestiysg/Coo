# Coo: App Store guide

What to paste and choose in https://appstoreconnect.apple.com, in order.
Bundle ID `com.nestiy.coo`, version **1.2.0**. Everything is free and nothing is sold in the app.

## Before you submit

- [ ] **A doctor, midwife or child health nurse has checked Coo's guidance.** Coo tells parents when to have
      tests, vaccines and check-ups, so a mistake could matter. This hasn't been done yet.
- [ ] **A tappable Privacy Policy link in the app.** Apple asks for one inside the app (guideline 5.1.1).
      Coo only names nestiy.com in text today. *Needs a small app update.*
- [ ] **Sources that open for the health steps.** Apple asks for easy-to-find sources for health
      information (guideline 1.4.1). Coo shows them as plain text, and only for Singapore, US, UK and
      Australia steps. *Needs an app update.*
- [ ] **iPhone only, or iPad too?** Coo runs on both today, so iPad screenshots are required (they are in
      this pack). My Wallet is iPhone only. Decide before the first release: iPad support can't be taken
      away from an app once people have it.
- [ ] **On TestFlight:** Apple, Google and email sign-in all work, and so does Family → Delete account.
- [ ] **A review account:** a normal nestiy.com account you keep, with a strong password. Sign in to Coo
      with it once and add a family.
- [ ] App Store Connect → **Business**: no agreement is waiting for you, and your **EU trader status** is
      filled in.

## 1. App Information

| Field | Value |
| --- | --- |
| Name | `Coo by Nestiy` |
| Subtitle (30 max) | `Baby, toddler & family planner` |
| Primary category | **Lifestyle** |
| Secondary category | leave empty |
| Content rights | No third-party content |

## 2. Age rating

| Question | Answer |
| --- | --- |
| Medical or treatment information | **Frequent** (tests, vaccines and check-ups are a main part of Coo) |
| Health or wellness topics | **Yes** |
| Parental controls, age assurance | No |
| Unrestricted web access | No |
| Users' content shared with others, messaging or chat | No |
| Advertising | No |
| Violence, sexual content, profanity, drugs, alcohol, gambling | None / No |

Apple works out the age rating from this. Don't answer "None" for medical information to get a lower
rating: a wrong answer can get the app rejected.

**Regulated medical device** (App Information → App Store Regulations & Permits): choose **No**. Coo keeps
lists, dates and records. It doesn't diagnose, treat or monitor anything.

## 3. Price and countries

- Price: **Free**.
- Countries: start with **Singapore, United States, United Kingdom and Australia**, the four with their
  own rules in Coo. Add more later.
- Apple Silicon Macs and Apple Vision Pro: not available.

## 4. App Privacy

- Privacy Policy URL: `https://www.nestiy.com/privacy-policy.html` (section 20 is Coo)
- Do you collect data from this app? **Yes** (when someone signs in, their journey is saved to their account)

Tick these. For every one: used for **App Functionality** only, linked to the user **Yes**, tracking **No**.

| Category | Type | What it is in Coo |
| --- | --- | --- |
| Contact Info | Name | Parents' and child's names |
| Contact Info | Email Address | The Nestiy account |
| Health & Fitness | Health | Check-ups, vaccines, growth, feeds |
| Sensitive Info | Sensitive Info | Due date, pregnancy and birth details |
| User Content | Other User Content | Notes, own tasks and steps, records |
| Identifiers | User ID | The Nestiy account ID |

Leave out location, photos, contacts, purchases, usage data and diagnostics: Coo doesn't collect them.
Then click **Publish**.

## 5. The version page

### Screenshots
Drag in all eight, in order (01 to 08).

| Tab | Folder | Size |
| --- | --- | --- |
| iPhone 6.9" (required) | `appstore/iphone-large` | 1320 × 2868 |
| iPhone 6.3" (optional) | `appstore/iphone` | 1206 × 2622 |
| iPad 13" (required while Coo runs on iPad) | `appstore/ipad` | 2064 × 2752 |

### Header and Search Results artwork
In the artwork box with the **Header** and **Search Results** tabs, upload:

| Tab | File |
| --- | --- |
| Header | `appstore/featuring/header-5244x2950.png` |
| Search Results | `appstore/featuring/search-results-3840x1646.png` |

Then click **Preview** to check the crop. The pictures have no words, and the main Nestiy is in the middle.

### Promotional text (170 max)
```
From first dream to first day of school. See what's next each week, log feeds in one tap, and keep check-ups, growth, milestones and documents in one place.
```

### Description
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
• Or sign in with Apple, Google or email to save your journey and use it on another phone
• Delete your data or your account in the app at any time
• Light and dark themes
• Free, with no ads

Coo gives general information to help you stay organised. It is not medical advice and not a medical device, and it does not diagnose or treat any condition. Always follow your own doctor, midwife or child health nurse.

Privacy Policy: https://www.nestiy.com/privacy-policy.html
Terms of Use: https://www.nestiy.com/terms.html
Questions? hello@nestiy.com
```

### Keywords (100 max)
```
parenting,newborn,pregnancy,feeding,breastfeeding,tracker,milestones,growth,checklist,mum,dad,family
```

### Other fields

| Field | Value |
| --- | --- |
| Support URL | `https://www.nestiy.com/#contact` |
| Marketing URL | leave empty until Coo is announced on nestiy.com |
| Copyright | `2026 Nestiy` |
| Build | the newest one you have tested on TestFlight |
| Version release | **Manually release this version** |

### App Review Information
Sign-in required: **Yes**. Enter the review account's email and password, and your own contact details.

Notes:
```
Coo is a free planner for parents. It keeps checklists, dates, feeds and records from planning a baby to starting school.

No sign-in is needed to try it: on the first screen tap "Explore with a sample family", then "With a newborn" or "Expecting". Signing in (Apple, Google or email) only saves the journey to the user's Nestiy account. The review account above can be used for that. To delete the account in the app: Family > Delete account.

Coo gives general information only. It is not a medical device, does not diagnose, treat or calculate doses, and tells users on every step to follow their own doctor or midwife. Steps for Singapore, the US, the UK and Australia name their official source.

Feeding reminders are local notifications, asked for only when they are first needed. There are no purchases, no ads and no tracking.
```

Then **Add for Review → Submit**.

## If Apple writes back

| They mention | What to do |
| --- | --- |
| 1.4.1 (health sources) | Tell them where the sources are in the app. If they want more, send me the message |
| 2.1 (can't sign in) | Check the review account, then reply with its details |
| 5.1.1 (privacy or account deletion) | Point to the Privacy Policy link and Family → Delete account |
| Anything else | Paste the message to me and I'll draft the reply and any fix |
