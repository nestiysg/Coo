import 'dates.dart';
import 'models.dart';

/// A sample family so people can explore Coo before entering their own details:
/// Nesti and Bo, expecting "Pip", currently 24 weeks pregnant.
({FamilyProfile profile, Map<String, StepProgress> progress, List<VaultRecord> records})
    demoFamily(IsoDate today) {
  // 24 weeks + 2 days pregnant → due date is 16 weeks − 2 days from today.
  final dueDate = addDays(today, 16 * 7 - 2);
  final lmp = addDays(dueDate, -pregnancyDays);
  IsoDate at(int weeks) => addDays(lmp, weeks * 7);
  Map<String, bool> all(List<String> ids) => {for (final id in ids) id: true};

  final progress = <String, StepProgress>{
    'preg-confirm': StepProgress(tasks: all(['test', 'book', 'lmp']), done: true, doneAt: at(6)),
    'preg-warning': StepProgress(tasks: all(['read', 'number']), done: true, doneAt: at(7)),
    'preg-provider': StepProgress(tasks: all(['options', 'choose']), done: true, doneAt: at(10)),
    'preg-first-scan': StepProgress(tasks: all(['book', 'screening', 'save']), done: true, doneAt: at(12)),
    'preg-work': StepProgress(tasks: all(['tell', 'dates']), done: true, doneAt: at(16)),
    'preg-anatomy': StepProgress(tasks: all(['book', 'save']), done: true, doneAt: at(20)),
    'preg-glucose': StepProgress(tasks: all(['why', 'fasting'])),
    'preg-vaccines': StepProgress(tasks: all(['ask'])),
  };

  var i = 0;
  VaultRecord rec(RecordCategory c, String title, IsoDate date, {String? notes, String? stepId}) {
    i++;
    return VaultRecord(
      id: 'demo-$i',
      category: c,
      title: title,
      date: date,
      notes: notes,
      stepId: stepId,
      createdAt: '${date}T09:00:00.000Z',
    );
  }

  final records = [
    rec(RecordCategory.health, 'Anatomy scan: all normal', at(20),
        notes: 'Placenta high, growth on track.', stepId: 'preg-anatomy'),
    rec(RecordCategory.health, 'Dating scan', at(12), notes: 'Due date confirmed.', stepId: 'preg-first-scan'),
    rec(RecordCategory.health, 'First pregnancy appointment', at(8),
        notes: 'Blood tests taken. Blood pressure 112/70.'),
    rec(RecordCategory.documents, 'Maternity leave letter to employer', at(16), stepId: 'preg-work'),
    rec(RecordCategory.milestones, 'First kicks felt', at(19), notes: 'Bo felt them too!'),
    rec(RecordCategory.vaccines, 'Flu vaccine (in pregnancy)', at(22)),
  ];

  return (
    profile: FamilyProfile(
      parentNames: const ['Nesti', 'Bo'],
      childName: 'Pip',
      dueDate: dueDate,
      createdAt: at(6),
    ),
    progress: progress,
    records: records,
  );
}
