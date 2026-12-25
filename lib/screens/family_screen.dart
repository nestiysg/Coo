import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/content.dart';
import '../data/dates.dart';
import '../data/engine.dart';
import '../data/models.dart';
import '../data/store.dart';
import '../screens/account_screen.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/sync_service.dart';
import '../services/theme_controller.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/country_picker.dart';
import '../widgets/art.dart';
import '../widgets/nestiy.dart';
import '../widgets/ui.dart';
import 'sources_screen.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  bool _editing = false;
  IsoDate? _eventDate;
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  final _child = TextEditingController();

  @override
  void dispose() {
    _p1.dispose();
    _p2.dispose();
    _child.dispose();
    super.dispose();
  }

  void _startEditing(FamilyProfile p) {
    _p1.text = p.parentNames.isNotEmpty ? p.parentNames[0] : '';
    _p2.text = p.parentNames.length > 1 ? p.parentNames[1] : '';
    _child.text = p.childName;
    setState(() => _editing = true);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final profile = store.profile!;
    final today = store.today;
    final stage = currentStage(profile, today);
    final status = switch (stage) {
      StageId.planning => 'Planning',
      StageId.pregnancy =>
        'Week ${pregnancyWeek(profile, today)?.weeks} of pregnancy',
      _ =>
        '${formatAge(profile.birthDate!, today)} old · ${stageById(stage).label}',
    };

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
        children: [
          Text('Family', style: CooText.display),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: Puffy.tile(
              radius: CooRadius.lg,
              tint: stageTint[stage],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [NestiyImage(stagePose(stage), size: 120)],
                ),
                const SizedBox(height: 8),
                Text(profile.childName, style: CooText.title),
                Text(
                  status,
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
                Text(
                  profile.parentNames.isEmpty
                      ? 'Your family'
                      : profile.parentNames.join(' & '),
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
              ],
            ),
          ),

          // The big life events that move the journey on.
          if (stage == StageId.pregnancy)
            _EventCard(
              title: 'Has ${profile.childName} arrived? 🎉',
              body: 'Add the birth date and Coo will switch to newborn steps: registration, screening and first check-ups.',
              field: DateField(
                label: 'Date of birth',
                value: _eventDate,
                first: addDays(today, -120),
                last: today,
                initial: today,
                onChanged: (d) => setState(() => _eventDate = d),
              ),
              action: 'Welcome our baby',
              onAction: _eventDate == null
                  ? null
                  : () {
                      store.updateProfile(
                        (p) => p.copyWith(birthDate: _eventDate),
                      );
                      setState(() => _eventDate = null);
                    },
            ),
          if (stage == StageId.planning)
            _EventCard(
              title: 'Expecting? Congratulations!',
              body: 'Add your due date and Coo will start your week-by-week pregnancy steps.',
              field: DateField(
                label: 'Due date',
                value: _eventDate,
                first: today,
                last: addDays(today, pregnancyDays),
                initial: addDays(today, 240),
                onChanged: (d) => setState(() => _eventDate = d),
              ),
              action: 'Start pregnancy steps',
              onAction: _eventDate == null
                  ? null
                  : () {
                      store.updateProfile(
                        (p) => p.copyWith(dueDate: _eventDate),
                      );
                      setState(() => _eventDate = null);
                    },
            ),

          const SizedBox(height: 20),
          const _AccountCard(),
          const SizedBox(height: 12),
          const _CountryCard(),
          const SizedBox(height: 12),
          const _AppearanceCard(),
          const Divider(height: 48),
          const SectionTitle('Details'),
          if (_editing) ...[
            const SizedBox(height: 12),
            LabeledField(label: 'Your name', controller: _p1),
            const SizedBox(height: 14),
            LabeledField(label: 'Partner’s name', controller: _p2),
            const SizedBox(height: 14),
            LabeledField(label: 'Child’s name', controller: _child),
            const SizedBox(height: 14),
            CooButton(
              label: 'Save',
              onPressed: () {
                store.updateProfile(
                  (p) => p.copyWith(
                    parentNames: [
                      _p1.text.trim(),
                      _p2.text.trim(),
                    ].where((n) => n.isNotEmpty).toList(),
                    childName: _child.text.trim().isEmpty
                        ? p.childName
                        : _child.text.trim(),
                  ),
                );
                setState(() => _editing = false);
              },
            ),
          ] else ...[
            const SizedBox(height: 8),
            _Detail(
              'Parents',
              profile.parentNames.isEmpty
                  ? '—'
                  : profile.parentNames.join(' & '),
            ),
            _Detail('Child', profile.childName),
            if (profile.dueDate != null)
              _Detail('Due date', formatLong(profile.dueDate!)),
            if (profile.birthDate != null)
              _Detail('Date of birth', formatLong(profile.birthDate!)),
            _Detail('Using Coo since', formatLong(profile.createdAt)),
            const SizedBox(height: 14),
            CooButton(
              label: 'Edit details',
              kind: ButtonKind.secondary,
              onPressed: () => _startEditing(profile),
            ),
          ],
          const Divider(height: 48),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: CooColors.soft,
              borderRadius: BorderRadius.circular(CooRadius.md),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About Coo’s guidance', style: CooText.smallBold),
                const SizedBox(height: 4),
                Text(
                  'Coo gives general information to help you stay organised. It is not medical advice. '
                  'Schedules for vaccines, check-ups and paperwork vary by country, so always follow your doctor, '
                  'midwife and local authorities. In an emergency, call your local emergency number.',
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
                const SizedBox(height: 4),
                TextButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SourcesScreen(),
                    ),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: const Text('See the health sources'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const LinkRow(
            icon: Icons.lock_outline_rounded,
            label: 'Privacy Policy',
            url: privacyPolicyUrl,
          ),
          const LinkRow(
            icon: Icons.description_outlined,
            label: 'Terms of Use',
            url: termsUrl,
          ),
          const SizedBox(height: 16),
          CooButton(
            label: 'Delete Coo data on this phone',
            kind: ButtonKind.ghost,
            onPressed: () async {
              final yes = await confirmDialog(
                context,
                title: 'Delete everything?',
                body:
                    'This removes your family profile, progress and all Vault records from this device. '
                    'It can’t be undone.',
                yes: 'Delete everything',
              );
              if (yes) store.resetAll();
            },
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.title,
    required this.body,
    required this.field,
    required this.action,
    required this.onAction,
  });
  final String title;
  final String body;
  final Widget field;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 20),
    child: CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: CooText.heading),
          const SizedBox(height: 4),
          Text(body, style: CooText.small.copyWith(color: CooColors.muted)),
          const SizedBox(height: 12),
          field,
          const SizedBox(height: 12),
          CooButton(label: action, onPressed: onAction),
        ],
      ),
    ),
  );
}

class _Detail extends StatelessWidget {
  const _Detail(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: CooColors.line)),
    ),
    child: Row(
      children: [
        Text(label, style: CooText.small.copyWith(color: CooColors.muted)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(value, style: CooText.bodyBold, textAlign: TextAlign.end),
        ),
      ],
    ),
  );
}

/// The Nestiy account: save the journey, or see that it's saved; sign out; delete the account.
class _AccountCard extends StatelessWidget {
  const _AccountCard();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final sync = context.watch<SyncService>();
    final user = auth.user;
    if (user == null) {
      return CooCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset(
                  'assets/brand/nestiy_logo_mark.png',
                  width: 36,
                  height: 36,
                  semanticLabel: 'Nestiy',
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Save to a Nestiy account',
                    style: CooText.heading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Right now Coo is saved only on this phone. With a free Nestiy account it’s backed up and never lost.',
              style: CooText.small.copyWith(color: CooColors.muted),
            ),
            const SizedBox(height: 12),
            CooButton(
              label: 'Sign in or create an account',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const AccountScreen()),
              ),
            ),
          ],
        ),
      );
    }
    final (String status, Color tone) = switch (sync.state) {
      SyncState.saved => (
        'Saved to your account${sync.lastSavedAt == null ? '' : ' · ${_ago(sync.lastSavedAt!)}'}',
        CooColors.teal,
      ),
      SyncState.syncing => ('Saving…', CooColors.muted),
      SyncState.offline => (
        'Waiting for internet. Changes are kept on this phone.',
        CooColors.brandDark,
      ),
      SyncState.error => (
        sync.lastError ?? 'Couldn’t save. Will try again.',
        CooColors.danger,
      ),
      SyncState.off => ('Connecting…', CooColors.muted),
    };
    return CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Image.asset(
                'assets/brand/nestiy_logo_mark.png',
                width: 36,
                height: 36,
                semanticLabel: 'Nestiy',
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nestiy account', style: CooText.heading),
                    Text(user.email, style: CooText.small),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                sync.state == SyncState.saved
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_queue_rounded,
                size: 18,
                color: tone,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(status, style: CooText.small.copyWith(color: tone)),
              ),
              if (sync.state == SyncState.offline ||
                  sync.state == SyncState.error)
                TextButton(
                  onPressed: sync.retry,
                  child: const Text('Try again'),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () async {
                  final yes = await confirmDialog(
                    context,
                    title: 'Sign out?',
                    body: 'Coo stays on this phone. Sign in again any time to keep saving to your account.',
                    yes: 'Sign out',
                  );
                  if (yes) await auth.logout();
                },
                child: const Text('Sign out'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: CooColors.danger),
                onPressed: () => _deleteAccount(context, auth),
                child: const Text('Delete account'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _ago(DateTime t) {
    final m = DateTime.now().difference(t).inMinutes;
    return m < 1
        ? 'just now'
        : m < 60
        ? '$m min ago'
        : 'earlier today';
  }

  Future<void> _deleteAccount(BuildContext context, AuthService auth) async {
    final password = TextEditingController();
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: CooColors.white,
        surfaceTintColor: Colors.transparent,
        title: Text('Delete your Nestiy account?', style: CooText.heading),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'This permanently deletes your Nestiy account and everything saved in it, in Coo and every other Nestiy app '
              'and nestiy.com. It can’t be undone. Coo stays on this phone.',
              style: CooText.body,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Password (not needed for Apple or Google)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: CooColors.danger),
            child: const Text('Delete account'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await auth.deleteAccount(password: password.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Your Nestiy account has been deleted.'),
          ),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }
}

/// The family's country, which chooses the vaccine schedule and local rules.
class _CountryCard extends StatelessWidget {
  const _CountryCard();

  @override
  Widget build(BuildContext context) {
    final store = context.watch<CooStore>();
    final code = store.profile?.country;
    return CooCard(
      child: Row(
        children: [
          Icon(Icons.public_rounded, color: CooColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  code == null ? 'Country not set' : countryName(code),
                  style: CooText.bodyBold,
                ),
                Text(
                  countryRulesNote(code),
                  style: CooText.small.copyWith(color: CooColors.muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final c = await pickCountry(context, current: code);
              if (c == null || !context.mounted) return;
              store.updateProfile((p) => p.copyWith(country: c));
              final auth = context.read<AuthService>();
              if (auth.signedIn) {
                try {
                  await auth.updateCountry(c);
                } catch (_) {
                  // The app's choice is saved with the journey either way.
                }
              }
            },
            child: Text(code == null ? 'Choose' : 'Change'),
          ),
        ],
      ),
    );
  }
}

/// Light, dark, or match the phone's setting.
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return CooCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                theme.isDark
                    ? Icons.dark_mode_outlined
                    : Icons.light_mode_outlined,
                color: CooColors.teal,
              ),
              const SizedBox(width: 12),
              Text('Appearance', style: CooText.bodyBold),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<CooThemeMode>(
              segments: const [
                ButtonSegment(value: CooThemeMode.system, label: Text('Auto')),
                ButtonSegment(value: CooThemeMode.light, label: Text('Light')),
                ButtonSegment(value: CooThemeMode.dark, label: Text('Dark')),
              ],
              selected: {theme.mode},
              showSelectedIcon: false,
              onSelectionChanged: (v) => theme.setMode(v.first),
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: CooColors.ink,
                selectedForegroundColor: CooColors.white,
                foregroundColor: CooColors.ink,
                textStyle: CooText.smallBold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
