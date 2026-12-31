import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../core/widgets/state_message.dart';

/// Placeholder for a tab whose backend is not ready (약점 노트 while
/// `WEAKNESS_NOTE` is off).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ScrollableStateMessage(
        child: StateMessage(
          icon: icon,
          title: l10n.comingSoonTitle,
          body: l10n.comingSoonBody,
        ),
      ),
    );
  }
}
