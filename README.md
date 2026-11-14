# Coo

Coo guides parents step by step, from planning a baby to the first day of school,
and keeps every record in one place.

The guide is **Coo**, the mama bird. **Bo** is the papa bird and **Pip** is the child,
who grows from an egg into a schoolchild as the family moves through each stage.

![Coo screens](docs/screenshots/02-journey.png)

## Version 1: what's in it

| Area | What it does |
|---|---|
| **Onboarding** | Parents' names, then *planning*, *expecting* (due date, or calculated from the last period) or *child is here* (birth date). A "sample family" option lets anyone explore first. |
| **Journey** | A row of stage tabs (Planning → Pregnancy → Baby → Toddler → Preschool → School). The current stage shows **This week's steps**, **Coming up**, and a **Catch up** list for steps that closed before the family joined, so late joiners aren't flooded with "overdue". |
| **Step detail** | Why the step matters, a country caveat where rules vary, a checklist, an appointment date, and a link to save the result in the Vault. Ticking every task completes the step. |
| **Vault** | Records in five categories: Health & scans, Vaccines, Growth (with a weight chart), Milestones, Documents. |
| **Calendar** | The next 12 months: what's due now, then each month's steps, with booked appointments highlighted. |
| **Family** | Profile and details, the big life events ("We're expecting", "Our baby has arrived") that move the journey on, a guidance disclaimer, and delete-all-data. |

The journey has 53 steps across 6 stages, in `src/lib/journey/content.ts`.

### Important limits of v1

- **Content needs clinical review.** The guidance is general and written to be safe across
  countries. Anything that varies by country (vaccine schedules, registration deadlines,
  school intake) is flagged in the app. Before a public launch, a qualified clinician
  must review every step and the content must be localised for each launch country.
- **Data stays on the device only** (AsyncStorage). There are no accounts, no sync
  between partners and no backup yet. Deleting the app deletes the data.
- **Dates are typed** as `YYYY-MM-DD`. A native date picker is on the roadmap.
- **One child per family.**

## Run it

Requirements: Node 20+ and npm.

```bash
npm install
npm start          # then press i (iOS simulator), a (Android) or w (web)
```

On a phone, install **Expo Go** and scan the QR code.

```bash
npm test           # unit tests for dates and the journey engine
npm run typecheck  # TypeScript
npx expo lint      # ESLint
npm run export:web # static web build in dist/
```

## How it's built

- **Expo SDK 58** (React Native, TypeScript, React Compiler) with **Expo Router**
- **zustand** with AsyncStorage persistence for the profile, step progress and Vault records
- **react-native-svg** for the bird characters and icons
- **Plus Jakarta Sans** font

```
src/
  app/                    screens (Expo Router)
    onboarding.tsx
    (tabs)/               Journey, Vault, Calendar, Family
    step/[id].tsx         step detail
    vault/[category].tsx  records in one category
    record/new.tsx        add a record (modal)
  components/             characters, icons, UI kit, stage art
  constants/theme.ts      colours, fonts, spacing
  lib/
    dates.ts              calendar-day maths (time-zone safe)
    journey/content.ts    stages and steps (the guidance)
    journey/engine.ts     works out what's due, overdue, upcoming
    store.ts              persisted app state
    demo.ts               sample family
```

### How the journey engine works

Each step has a time window measured from one of three **anchors**:

- `planning`: days since the family started planning in the app
- `pregnancy`: weeks of pregnancy (due date = week 40)
- `birth`: the child's age. Before birth this is estimated from the due date and shown as *(est.)*.

From the family's dates and today's date, every step gets one status: `done`,
`due` (window open), `overdue`, `catchup` (closed before the family joined),
`upcoming`, `past` (an earlier stage) or `unavailable`. The engine is a set of
pure functions, so it is fully unit-tested.

## Roadmap ideas

1. **Ask Coo**: an AI helper that knows the child's history, with strict
   "see a doctor now" safety rules
2. Accounts and syncing between both parents, with an encrypted backup
3. Photo and document attachments in the Vault
4. Push reminders when a step opens or an appointment is near
5. Country packs: localised vaccine schedules, paperwork and school rules
6. Growth percentile charts (WHO standards), and support for more than one child
7. Export or share records, for example a vaccination record for school registration
