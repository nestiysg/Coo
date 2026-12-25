// Country rules: each country's vaccine schedule, birth registration and school entry.
//
// IMPORTANT: this is a summary written from each country's official schedule as of
// November 2026. Schedules change; every pack links to the official source and tells
// parents to confirm with their doctor. A qualified clinician must review each pack before
// a public launch, and again whenever the official schedule changes.
//
// Countries without a pack use Coo's general guidance (content.dart).

import 'content.dart';
import 'models.dart';

/// Changes a pack makes to a general step.
class StepPatch {
  const StepPatch({this.why, this.localNote, this.window, this.summary});
  final String? why;
  final String? localNote;
  final String? summary;
  final StepWindow? window;
}

class CountryPack {
  const CountryPack({
    required this.code,
    required this.name,
    required this.vaccineSource,
    required this.vaccineUrl,
    required this.vaccineSteps,
    this.replaces = _genericVaccineSteps,
    this.patches = const {},
    this.reviewed = 'November 2026',
  });

  final String code;
  final String name;
  final String vaccineSource;
  final String vaccineUrl;

  /// The country's own vaccine visits, which replace the general ones.
  final List<JourneyStep> vaccineSteps;

  /// General step ids this pack replaces.
  final List<String> replaces;
  final Map<String, StepPatch> patches;
  final String reviewed;
}

const _genericVaccineSteps = [
  'baby-vacc-2m',
  'baby-vacc-4m',
  'baby-vacc-6m',
  'baby-12m',
  'tod-18m',
  'pre-4y',
];

const _vaccineTasks = [
  StepTask('book', 'Book the appointment'),
  StepTask('record', 'Record the vaccines given'),
];

JourneyStep _v(
  String id,
  StageId stage,
  String title,
  String summary,
  String why,
  StepWindow window, {
  required String source,
  required String url,
  Priority priority = Priority.must,
}) => JourneyStep(
  id: id,
  stage: stage,
  title: title,
  summary: summary,
  why: why,
  window: window,
  priority: priority,
  record: RecordCategory.vaccines,
  tasks: _vaccineTasks,
  localNote: 'Confirm the exact vaccines with your doctor or clinic; schedules are updated from time to time.',
  sourceName: source,
  sourceUrl: url,
);

StepWindow _w(TimeUnit u, num from, num to) =>
    StepWindow(Anchor.birth, u, from, to);

/* ───────────── Singapore ───────────── */

const _sgSrc = 'HealthHub Singapore: Childhood immunisations';
const _sgUrl =
    'https://www.healthhub.sg/well-being-and-lifestyle/personal-care/all-you-need-to-know-about-vaccinations';

final _sg = CountryPack(
  code: 'SG',
  name: 'Singapore',
  vaccineSource: _sgSrc,
  vaccineUrl: _sgUrl,
  vaccineSteps: [
    _v(
      'sg-vacc-birth',
      StageId.baby,
      'Vaccines at birth',
      'BCG and the first hepatitis B dose',
      'In Singapore, babies usually get the BCG (tuberculosis) vaccine and the first hepatitis B dose at birth, before leaving hospital. Check they are in your baby’s health booklet.',
      _w(TimeUnit.day, 0, 7),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-1m',
      StageId.baby,
      'One-month vaccine',
      'Second hepatitis B dose',
      'The second hepatitis B dose is usually given at about 1 month, at a polyclinic or your GP.',
      _w(TimeUnit.week, 4, 6),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-2m',
      StageId.baby,
      'Two-month vaccines',
      'Usually the 5-in-1 or 6-in-1 vaccine',
      'At about 2 months, babies usually get a combined vaccine protecting against diphtheria, tetanus, whooping cough, polio and Hib (the 6-in-1 also covers hepatitis B).',
      _w(TimeUnit.week, 8, 10),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-4m',
      StageId.baby,
      'Four-month vaccines',
      'Combined vaccine and pneumococcal',
      'At about 4 months: the next dose of the combined vaccine and the first pneumococcal (PCV) dose.',
      _w(TimeUnit.month, 4, 5),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-6m',
      StageId.baby,
      'Six-month vaccines',
      'Combined vaccine, pneumococcal and flu',
      'At about 6 months: the combined vaccine and pneumococcal doses. The yearly flu vaccine is recommended from 6 months to 5 years.',
      _w(TimeUnit.month, 6, 7),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-12m',
      StageId.baby,
      'First-birthday vaccines',
      'MMR, pneumococcal booster and chickenpox',
      'At about 12 months: measles, mumps and rubella (MMR), the pneumococcal booster and the chickenpox (varicella) vaccine.',
      _w(TimeUnit.month, 12, 13),
      source: _sgSrc,
      url: _sgUrl,
    ),
    _v(
      'sg-vacc-18m',
      StageId.toddler,
      '15 to 18-month vaccines',
      'Second MMR / chickenpox dose and booster',
      'Between 15 and 18 months: the second measles, mumps, rubella and chickenpox doses, and at 18 months the booster of the combined vaccine.',
      _w(TimeUnit.month, 15, 19),
      source: _sgSrc,
      url: _sgUrl,
    ),
  ],
  patches: {
    'preg-vaccines': StepPatch(
      localNote: 'In Singapore, the whooping cough (Tdap) vaccine is recommended in every pregnancy, and the flu vaccine at any stage. Ask your obstetrician or polyclinic.',
    ),
    'baby-register': StepPatch(
      localNote: 'In Singapore, register the birth within 42 days through the LifeSG app or with ICA. You’ll get a digital birth certificate.',
    ),
    'sch-research': StepPatch(
      window: _w(TimeUnit.month, 60, 70),
      localNote: 'Primary 1 starts in January of the year your child turns 7. Check school details and phases on the MOE website.',
    ),
    'sch-register': StepPatch(
      window: _w(TimeUnit.month, 66, 80),
      summary: 'The Primary 1 Registration Exercise',
      localNote: 'The P1 Registration Exercise is usually held around July of the year before your child starts Primary 1. Check the exact dates on the MOE website.',
    ),
    'sch-docs': StepPatch(window: _w(TimeUnit.month, 66, 80)),
    'sch-health': StepPatch(window: _w(TimeUnit.month, 72, 80)),
    'sch-ready': StepPatch(window: _w(TimeUnit.month, 74, 84)),
    'sch-first-day': StepPatch(window: _w(TimeUnit.month, 80, 86)),
  },
);

/* ───────────── United States ───────────── */

const _usSrc = 'CDC (US): Vaccines by age';
const _usUrl = 'https://www.cdc.gov/vaccines/by-age/index.html';

final _us = CountryPack(
  code: 'US',
  name: 'United States',
  vaccineSource: _usSrc,
  vaccineUrl: _usUrl,
  vaccineSteps: [
    _v(
      'us-vacc-birth',
      StageId.baby,
      'Newborn vaccines and RSV protection',
      'Hepatitis B, and RSV antibody in season',
      'Your pediatrician will advise on the hepatitis B vaccine, usually started at birth, and on an RSV antibody for your baby during RSV season if you didn’t have the RSV vaccine in pregnancy.',
      _w(TimeUnit.day, 0, 7),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-2m',
      StageId.baby,
      'Two-month vaccines',
      'DTaP, Hib, polio, pneumococcal, rotavirus',
      'At the 2-month visit babies usually get DTaP, Hib, polio (IPV), pneumococcal (PCV) and rotavirus vaccines, and often the next hepatitis B dose.',
      _w(TimeUnit.week, 8, 10),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-4m',
      StageId.baby,
      'Four-month vaccines',
      'Second doses of the 2-month vaccines',
      'At 4 months: second doses of DTaP, Hib, polio, pneumococcal and rotavirus.',
      _w(TimeUnit.month, 4, 5),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-6m',
      StageId.baby,
      'Six-month vaccines',
      'Further doses, plus yearly flu from 6 months',
      'At 6 months: further DTaP and pneumococcal doses and, depending on the brands used, Hib and rotavirus; polio and hepatitis B doses fall between 6 and 18 months. The flu vaccine is recommended every year from 6 months.',
      _w(TimeUnit.month, 6, 7),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-12m',
      StageId.toddler,
      '12 to 15-month vaccines',
      'MMR, chickenpox, boosters, hepatitis A',
      'Between 12 and 15 months: MMR, chickenpox (varicella), Hib and pneumococcal boosters, and the first hepatitis A dose (two doses by 23 months).',
      _w(TimeUnit.month, 12, 15),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-15m',
      StageId.toddler,
      '15 to 18-month vaccines',
      'DTaP booster',
      'Between 15 and 18 months: the fourth DTaP dose.',
      _w(TimeUnit.month, 15, 18),
      source: _usSrc,
      url: _usUrl,
    ),
    _v(
      'us-vacc-4y',
      StageId.preschool,
      '4 to 6-year vaccines',
      'Boosters before kindergarten',
      'Between 4 and 6 years: DTaP, polio, MMR and chickenpox boosters. Schools usually ask for proof.',
      _w(TimeUnit.month, 48, 72),
      source: _usSrc,
      url: _usUrl,
    ),
  ],
  patches: {
    'preg-vaccines': StepPatch(
      localNote: 'In the US, Tdap is recommended between 27 and 36 weeks of every pregnancy, the flu vaccine in flu season, and an RSV vaccine at 32 to 36 weeks in RSV season (or an RSV antibody for your baby after birth).',
    ),
    'baby-register': StepPatch(
      localNote: 'In the US, the hospital usually starts the birth certificate. Order certified copies from your state’s vital records office, and apply for your baby’s Social Security number (often on the same hospital form).',
    ),
    'sch-register': StepPatch(
      localNote: 'Kindergarten usually starts at age 5. The age cut-off and enrollment dates depend on your state and school district.',
    ),
  },
);

/* ───────────── United Kingdom ───────────── */

const _gbSrc = 'NHS (UK): Vaccinations and when to have them';
const _gbUrl =
    'https://www.nhs.uk/vaccinations/nhs-vaccinations-and-when-to-have-them/';

final _gb = CountryPack(
  code: 'GB',
  name: 'United Kingdom',
  vaccineSource: _gbSrc,
  vaccineUrl: _gbUrl,
  vaccineSteps: [
    _v(
      'gb-vacc-8w',
      StageId.baby,
      '8-week vaccines',
      'The 6-in-1 vaccine and others',
      'At 8 weeks: the 6-in-1 vaccine, plus others such as rotavirus and MenB. Your GP surgery usually sends an invitation.',
      _w(TimeUnit.week, 8, 10),
      source: _gbSrc,
      url: _gbUrl,
    ),
    _v(
      'gb-vacc-12w',
      StageId.baby,
      '12-week vaccines',
      'Second 6-in-1 dose and others',
      'At 12 weeks: the second 6-in-1 dose, plus others on the current schedule.',
      _w(TimeUnit.week, 12, 14),
      source: _gbSrc,
      url: _gbUrl,
    ),
    _v(
      'gb-vacc-16w',
      StageId.baby,
      '16-week vaccines',
      'Third 6-in-1 dose and others',
      'At 16 weeks: the third 6-in-1 dose, plus others on the current schedule.',
      _w(TimeUnit.week, 16, 18),
      source: _gbSrc,
      url: _gbUrl,
    ),
    _v(
      'gb-vacc-1y',
      StageId.baby,
      'One-year vaccines',
      'MMR and boosters',
      'At 1 year: the first MMR (measles, mumps and rubella) dose and boosters. The exact mix changed in 2025 and 2026, so check the NHS page.',
      _w(TimeUnit.month, 12, 13),
      source: _gbSrc,
      url: _gbUrl,
    ),
    _v(
      'gb-vacc-18m',
      StageId.toddler,
      '18-month vaccines',
      'A newer appointment with further doses',
      'From 2026 there is an 18-month appointment with further doses. Your GP surgery will invite you.',
      _w(TimeUnit.month, 18, 19),
      source: _gbSrc,
      url: _gbUrl,
    ),
    _v(
      'gb-vacc-3y4m',
      StageId.preschool,
      'Pre-school booster',
      'At about 3 years and 4 months',
      'At about 3 years and 4 months: the pre-school booster (4-in-1) and MMR if not already given. Children aged 2 and over are also offered a yearly flu nasal spray.',
      _w(TimeUnit.month, 40, 44),
      source: _gbSrc,
      url: _gbUrl,
    ),
  ],
  patches: {
    'preg-vaccines': StepPatch(
      localNote: 'In the UK, the whooping cough vaccine is offered from 16 weeks (ideally 20 to 32), the RSV vaccine from 28 weeks, and the flu vaccine in autumn and winter.',
    ),
    'baby-register': StepPatch(
      localNote: 'Register the birth within 42 days in England, Wales and Northern Ireland, or 21 days in Scotland, at a register office.',
    ),
    'sch-research': StepPatch(window: _w(TimeUnit.month, 32, 40)),
    'sch-register': StepPatch(
      window: _w(TimeUnit.month, 36, 46),
      localNote: 'Children start Reception in the September after their 4th birthday. In England, apply to your council by 15 January.',
    ),
    'sch-docs': StepPatch(window: _w(TimeUnit.month, 38, 46)),
    'sch-health': StepPatch(window: _w(TimeUnit.month, 44, 50)),
    'sch-ready': StepPatch(window: _w(TimeUnit.month, 44, 52)),
    'sch-first-day': StepPatch(window: _w(TimeUnit.month, 48, 56)),
  },
);

/* ───────────── Australia ───────────── */

const _auSrc = 'Australian Government: Childhood immunisation schedule';
const _auUrl =
    'https://www.health.gov.au/childhood-immunisation/immunisation-schedule';

final _au = CountryPack(
  code: 'AU',
  name: 'Australia',
  vaccineSource: _auSrc,
  vaccineUrl: _auUrl,
  vaccineSteps: [
    _v(
      'au-vacc-birth',
      StageId.baby,
      'Vaccine at birth',
      'Hepatitis B',
      'Babies are usually given hepatitis B at birth, in hospital.',
      _w(TimeUnit.day, 0, 7),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-2m',
      StageId.baby,
      'Two-month vaccines',
      'From 6 weeks of age',
      'From 6 weeks: the combined DTPa-hepB-IPV-Hib vaccine, pneumococcal and rotavirus (plus others in some states and for some children).',
      _w(TimeUnit.week, 6, 10),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-4m',
      StageId.baby,
      'Four-month vaccines',
      'Second doses',
      'At 4 months: second doses of the combined vaccine, pneumococcal and rotavirus.',
      _w(TimeUnit.month, 4, 5),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-6m',
      StageId.baby,
      'Six-month vaccines',
      'Combined vaccine, plus yearly flu',
      'At 6 months: the combined vaccine. The flu vaccine is free every year from 6 months to under 5 years.',
      _w(TimeUnit.month, 6, 7),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-12m',
      StageId.baby,
      '12-month vaccines',
      'MMR, meningococcal and pneumococcal',
      'At 12 months: measles-mumps-rubella, meningococcal ACWY and pneumococcal.',
      _w(TimeUnit.month, 12, 13),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-18m',
      StageId.toddler,
      '18-month vaccines',
      'MMRV, DTPa and Hib',
      'At 18 months: measles-mumps-rubella-varicella (MMRV), DTPa and Hib.',
      _w(TimeUnit.month, 18, 19),
      source: _auSrc,
      url: _auUrl,
    ),
    _v(
      'au-vacc-4y',
      StageId.preschool,
      'Four-year vaccines',
      'Before school',
      'At 4 years: DTPa-IPV. Many childcare centres and schools ask for an immunisation history statement.',
      _w(TimeUnit.month, 48, 50),
      source: _auSrc,
      url: _auUrl,
    ),
  ],
  patches: {
    'preg-vaccines': StepPatch(
      localNote: 'In Australia, whooping cough is recommended at 20 to 32 weeks of every pregnancy, the flu vaccine at any stage, and the RSV vaccine at 28 to 36 weeks.',
    ),
    'baby-register': StepPatch(
      localNote: 'Register the birth with your state or territory’s Births, Deaths and Marriages registry, usually within 60 days.',
    ),
    'sch-register': StepPatch(
      localNote: 'Children start their first school year (called Foundation, Kindergarten, Prep, Pre-primary or Transition) at about 5; the age cut-off depends on your state.',
    ),
  },
);

final Map<String, CountryPack> countryPacks = {
  for (final p in [_sg, _us, _gb, _au]) p.code: p,
};

CountryPack? packFor(String? code) =>
    code == null ? null : countryPacks[code.toUpperCase()];

/// The journey steps for a country: general steps, with the country's own vaccine visits and
/// local rules where Coo has a pack for it.
List<JourneyStep> stepsForCountry(String? code) {
  final pack = packFor(code);
  if (pack == null) return journeySteps;
  return _cache.putIfAbsent(pack.code, () {
    final out = <JourneyStep>[];
    for (final s in journeySteps) {
      if (pack.replaces.contains(s.id)) continue;
      final p = pack.patches[s.id];
      out.add(
        p == null
            ? s
            : s.copyWith(
                why: p.why,
                localNote: p.localNote,
                window: p.window,
                summary: p.summary,
              ),
      );
    }
    out.addAll(pack.vaccineSteps);
    return List.unmodifiable(out);
  });
}

final Map<String, List<JourneyStep>> _cache = {};
