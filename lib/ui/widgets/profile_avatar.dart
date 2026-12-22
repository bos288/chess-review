/// A player's chess.com picture and title, fetched (and cached) on demand.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import 'fade_rise.dart';

class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({
    super.key,
    required this.username,
    this.white = false,
    this.size = 28,
    this.lookUp = true,
  });

  final String username;
  final bool white;
  final double size;

  /// False for a name that isn't a chess.com account: just the initial.
  final bool lookUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) => PlayerAvatar(
    name: username,
    white: white,
    size: size,
    imageUrl: lookUp
        ? ref.watch(profileProvider(username.toLowerCase())).value?.avatarUrl
        : null,
  );
}

/// The player's title badge, or nothing.
class ProfileTitle extends ConsumerWidget {
  const ProfileTitle({super.key, required this.username});

  final String username;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref
        .watch(profileProvider(username.toLowerCase()))
        .value
        ?.title;
    return title == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(right: 6),
            child: TitleBadge(title),
          );
  }
}

/// The player's country flag, or nothing.
class ProfileFlag extends ConsumerWidget {
  const ProfileFlag({super.key, required this.username, this.size = 14});

  final String username;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref
        .watch(profileProvider(username.toLowerCase()))
        .value
        ?.country;
    return country == null || CountryFlag.emoji(country) == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(left: 6),
            child: CountryFlag(country, size: size),
          );
  }
}
