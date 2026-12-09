import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'debug_sheet.dart';

/// The ⋮ menu: switch language and open the debug options.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final isBangla = context.locale.languageCode == 'bn';
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) {
        if (value == 'language') {
          context.setLocale(Locale(isBangla ? 'en' : 'bn'));
        } else {
          showDebugSheet(context);
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'language',
          child: ListTile(
            leading: const Icon(Icons.translate),
            title: Text(context.tr('menu.languageName')),
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'debug',
          child: ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(context.tr('menu.debug')),
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    );
  }
}
