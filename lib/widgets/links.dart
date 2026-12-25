import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';

const privacyPolicyUrl = 'https://www.nestiy.com/privacy-policy.html';
const termsUrl = 'https://www.nestiy.com/terms.html';

/// Opens a web page in the phone's browser; says so when it can't.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  var ok = false;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) {
    messenger.showSnackBar(SnackBar(content: Text('Couldn’t open $url')));
  }
}

/// One tappable web link with a comfortable touch area.
class LinkRow extends StatelessWidget {
  const LinkRow({super.key, required this.label, required this.url, this.icon});
  final String label;
  final String url;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    link: true,
    child: InkWell(
      onTap: () => openLink(context, url),
      borderRadius: BorderRadius.circular(CooRadius.md),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: CooColors.teal),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Text(
                label,
                style: CooText.small.copyWith(
                  color: CooColors.teal,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Icon(Icons.open_in_new_rounded, size: 16, color: CooColors.teal),
          ],
        ),
      ),
    ),
  );
}
