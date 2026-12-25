// Where Coo's health guidance comes from, so parents can read the official page themselves.
//
// Page addresses checked December 2026. Countries with their own pack (country_rules.dart)
// show their own schedule on the vaccine steps; everything else uses the pages here.

import 'content.dart';
import 'country_rules.dart';
import 'models.dart';

class HealthSource {
  const HealthSource(this.name, this.url);

  /// Who wrote it and what it's called, e.g. "NHS (UK): 12-week scan".
  final String name;
  final String url;
}

const _planning = HealthSource(
  'NHS (UK): Planning your pregnancy',
  'https://www.nhs.uk/pregnancy/trying-for-a-baby/planning-your-pregnancy/',
);
const _care = HealthSource(
  'NHS (UK): Antenatal care and appointments',
  'https://www.nhs.uk/pregnancy/your-pregnancy-care/your-antenatal-care-and-appointments/',
);
const _reviews = HealthSource(
  'NHS (UK): Health and development reviews',
  'https://www.nhs.uk/baby/babys-development/height-weight-and-reviews/baby-reviews/',
);
const _vaccines = HealthSource(
  'NHS (UK): Vaccinations and when to have them',
  'https://www.nhs.uk/vaccinations/nhs-vaccinations-and-when-to-have-them/',
);
const _teeth = HealthSource(
  'NHS (UK): Baby and toddler tooth care',
  'https://www.nhs.uk/best-start-in-life/how-to-take-care-of-your-baby-or-toddlers-teeth/',
);
const _eyes = HealthSource(
  'NHS (UK): Eye tests for children',
  'https://www.nhs.uk/conditions/eye-tests-in-children/',
);

const Map<String, HealthSource> stepSources = {
  'plan-checkup': _planning,
  'plan-folic': _planning,
  'plan-habits': _planning,
  'plan-cycle': HealthSource(
    'NHS (UK): Fertility in the menstrual cycle',
    'https://www.nhs.uk/conditions/periods/fertility-in-the-menstrual-cycle/',
  ),
  'plan-help': HealthSource(
    'NHS (UK): Infertility',
    'https://www.nhs.uk/conditions/infertility/',
  ),
  'preg-confirm': _care,
  'preg-provider': _care,
  'preg-warning': HealthSource(
    'CDC (US): Urgent maternal warning signs',
    'https://www.cdc.gov/hearher/maternal-warning-signs/index.html',
  ),
  'preg-first-scan': HealthSource(
    'NHS (UK): 12-week scan',
    'https://www.nhs.uk/pregnancy/your-pregnancy-care/12-week-scan/',
  ),
  'preg-anatomy': HealthSource(
    'NHS (UK): 20-week scan',
    'https://www.nhs.uk/pregnancy/your-pregnancy-care/20-week-scan/',
  ),
  'preg-vaccines': HealthSource(
    'NHS (UK): Vaccinations in pregnancy',
    'https://www.nhs.uk/pregnancy/keeping-well/vaccinations/',
  ),
  'preg-glucose': HealthSource(
    'NHS (UK): Gestational diabetes',
    'https://www.nhs.uk/conditions/gestational-diabetes/',
  ),
  'preg-gbs': HealthSource(
    'NHS (UK): Group B strep',
    'https://www.nhs.uk/conditions/group-b-strep/',
  ),
  'preg-labour': HealthSource(
    'NHS (UK): Signs that labour has begun',
    'https://www.nhs.uk/pregnancy/labour-and-birth/signs-that-labour-has-begun/',
  ),
  'preg-doctor': _reviews,
  'baby-screening': HealthSource(
    'NHS (UK): Newborn screening',
    'https://www.nhs.uk/baby/newborn-screening/',
  ),
  'baby-sleep': HealthSource(
    'CDC (US): Helping babies sleep safely',
    'https://www.cdc.gov/sudden-infant-death/sleep-safely/index.html',
  ),
  'baby-first-check': _reviews,
  'baby-tummy': HealthSource(
    'NICHD (US): Safe to Sleep questions and answers',
    'https://safetosleep.nichd.nih.gov/reduce-risk/FAQ',
  ),
  'baby-parent-wellbeing': HealthSource(
    'NHS (UK): Postnatal depression',
    'https://www.nhs.uk/mental-health/conditions/post-natal-depression/overview/',
  ),
  'baby-6-week': _reviews,
  'baby-vacc-2m': _vaccines,
  'baby-vacc-4m': _vaccines,
  'baby-vacc-6m': _vaccines,
  'baby-solids': HealthSource(
    'NHS (UK): Your baby’s first solid foods',
    'https://www.nhs.uk/baby/weaning-and-feeding/babys-first-solid-foods/',
  ),
  'baby-proof': HealthSource(
    'NHS (UK): Baby and toddler safety',
    'https://www.nhs.uk/baby/first-aid-and-safety/safety/baby-and-toddler-safety/',
  ),
  'baby-dentist': _teeth,
  'baby-9m': _reviews,
  'baby-12m': _vaccines,
  'tod-18m': _vaccines,
  'tod-language': HealthSource(
    'NHS (UK): Toddler',
    'https://www.nhs.uk/best-start-in-life/toddler/',
  ),
  'tod-2y': _reviews,
  'tod-potty': HealthSource(
    'NHS (UK): Potty training your child',
    'https://www.nhs.uk/best-start-in-life/toddler/potty-training-your-child/',
  ),
  'pre-3y': _eyes,
  'pre-dentist': _teeth,
  'pre-4y': _vaccines,
  'sch-health': _eyes,
};

/// Behind the suggested gaps between feeds on the Baby tab.
const List<HealthSource> feedingSources = [
  HealthSource(
    'CDC (US): How much and how often to breastfeed',
    'https://www.cdc.gov/infant-toddler-nutrition/breastfeeding/how-much-and-how-often.html',
  ),
  HealthSource(
    'CDC (US): How much and how often to feed infant formula',
    'https://www.cdc.gov/infant-toddler-nutrition/formula-feeding/how-much-and-how-often.html',
  ),
];

/// The official page behind a step: the country's own, or the general one. Null for steps
/// that aren't about health (paperwork, packing) and for the parents' own steps.
HealthSource? sourceOf(JourneyStep step) =>
    step.sourceName != null && step.sourceUrl != null
    ? HealthSource(step.sourceName!, step.sourceUrl!)
    : stepSources[step.id];

/// Every page Coo uses for a family in [country], by stage, each once.
Map<StageId, List<HealthSource>> allSources(String? country) {
  final seen = <String>{};
  final out = <StageId, List<HealthSource>>{};
  void add(StageId stage, HealthSource s) {
    if (seen.add(s.url)) (out[stage] ??= []).add(s);
  }

  for (final stage in stages) {
    for (final step in stepsForCountry(country)) {
      final s = sourceOf(step);
      if (step.stage == stage.id && s != null) add(stage.id, s);
    }
    if (stage.id == StageId.baby) {
      for (final s in feedingSources) {
        add(stage.id, s);
      }
    }
  }
  return out;
}
