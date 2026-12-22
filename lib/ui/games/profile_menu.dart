/// The profile's menu: a sheet from the bottom, in reach of the thumb, with
/// the ways to find a game first and the app's own pages below.
library;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

enum ProfileMenuItem { months, link, paste, settings, about, changeAccount }

/// Shows the menu and returns what was picked, or null. [mine] is the user's
/// own username on their profile, null on another player's.
Future<ProfileMenuItem?> showProfileMenu(BuildContext context, {String? mine}) =>
    showModalBottomSheet<ProfileMenuItem>(
      context: context,
      showDragHandle: true,
      // As tall as its rows; it scrolls on small screens and large text.
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.colors.page,
      builder: (_) => _ProfileMenu(mine: mine),
    );

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu({required this.mine});

  final String? mine;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('Find a game', style: displayStyle(16)),
        ),
        const _Group([
          _Row(
            ProfileMenuItem.months,
            Icons.calendar_month_rounded,
            'Older games',
            'Browse by month and opponent',
          ),
          _Row(
            ProfileMenuItem.link,
            Icons.link_rounded,
            'Find a game by link',
            'Paste a chess.com game link',
          ),
          _Row(
            ProfileMenuItem.paste,
            Icons.content_paste_rounded,
            'Analyse from PGN',
            "For a game that isn't listed yet",
          ),
        ]),
        if (mine case final name?) ...[
          const SizedBox(height: 16),
          _Group([
            const _Row(
              ProfileMenuItem.settings,
              Icons.tune_rounded,
              'Settings',
              'Theme, analysis depth, storage',
            ),
            _Row(
              ProfileMenuItem.changeAccount,
              Icons.swap_horiz_rounded,
              'Change account',
              'Now $name',
            ),
            const _Row(
              ProfileMenuItem.about,
              Icons.info_outline_rounded,
              'About',
              'Licences and credits',
            ),
          ]),
        ],
      ],
    ),
  );
}

class _Group extends StatelessWidget {
  const _Group(this.rows);

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          // Starts under the text, past the icon.
          if (i > 0) const Divider(indent: 68),
          row,
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.item, this.icon, this.title, this.subtitle);

  final ProfileMenuItem item;
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: () => Navigator.of(context).pop(item),
    leading: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: context.colors.raisedHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: context.colors.text),
    ),
    title: Text(title),
    subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
