import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lookta_ui/lookta_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/settings/market_preferences.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../l10n/l10n.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/app_user.dart';
import '../../catalog/application/discovery_providers.dart';
import '../../catalog/domain/discovery_models.dart';
import '../../engagement/application/device_notifications.dart';
import '../../engagement/application/engagement_providers.dart';
import '../../scrapbook/application/taste_provider.dart';
import '../../scrapbook/domain/taste.dart';
import '../application/account_providers.dart';
import '../domain/account_profile.dart';

/// What the reader likes, how they like to read, and who they are.
class ProfilePage extends ConsumerWidget {
  /// Creates the You destination.
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).asData?.value;
    // Role-bearing entry points wait for the server-authoritative profile.
    // Falling back to a synthesized shopper would let a transient fetch
    // failure silently hide an administrator's own console link.
    final profile = ref.watch(accountProfileProvider).asData?.value;
    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        key: const PageStorageKey<String>('profile-scroll'),
        slivers: [
          const _Interests(),
          if (profile != null && profile.canCurate) _Workspaces(profile),
          if (user == null)
            const _GuestAccount()
          else
            _Account(user, profile ?? AccountProfile.fromUser(user)),
          const _Reading(),
          _Quiet(signedIn: user != null),
          const SliverBarGap(),
        ],
      ),
    );
  }
}

/// A named group of settings, ruled apart.
class _Group extends StatelessWidget {
  const _Group(
    this.title, {
    required this.spot,
    required this.rows,
    this.toned = false,
  });

  final String title;
  final SpotInk spot;
  final List<Widget> rows;
  final bool toned;

  @override
  Widget build(BuildContext context) => SliverSection(
    toned: toned,
    head: SectionHead(title, spot: spot),
    slivers: [
      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: Gap.margin(context)),
        sliver: SliverConstrainedCrossAxis(
          maxExtent: 720,
          sliver: SliverList.list(
            children: [
              for (final (index, row) in rows.indexed) ...[
                // A row of tabs already ends in a rule.
                if (index > 0 && rows[index - 1] is! _Choice) const Hairline(),
                row,
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

/// The question the page opens with. Nothing while there is nothing to ask.
class _Interests extends ConsumerWidget {
  const _Interests();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories =
        ref.watch(homeDiscoveryProvider).asData?.value.categories ??
        const <DiscoveryCategory>[];
    if (categories.isEmpty) return const SliverToBoxAdapter();
    final type = context.type;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        Gap.margin(context),
        Gap.lg,
        Gap.margin(context),
        Gap.xxl,
      ),
      sliver: SliverList.list(
        children: [
          Semantics(
            header: true,
            child: Text(context.l10n.youInterestsTitle, style: type.cover),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            context.l10n.youInterestsBody,
            style: type.label.tint(context.palette.quiet),
          ),
          const SizedBox(height: Gap.lg),
          _InterestWords(categories),
        ],
      ),
    );
  }
}

/// Interests set as large words. Chosen ones turn to ink and gain a tick.
class _InterestWords extends ConsumerWidget {
  const _InterestWords(this.categories);

  final List<DiscoveryCategory> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taste = ref.watch(tasteProvider).asData?.value ?? const Taste();
    return Wrap(
      spacing: Gap.lg,
      children: [
        for (final category in categories)
          _InterestWord(
            category,
            chosen: taste.interests.contains(category.id),
            onTap: () {
              LooktaHaptics.chosen();
              ref
                  .read(tasteProvider.notifier)
                  .toggleInterest(category.id)
                  .ignore();
            },
          ),
      ],
    );
  }
}

class _InterestWord extends StatelessWidget {
  const _InterestWord(
    this.category, {
    required this.chosen,
    required this.onTap,
  });

  final DiscoveryCategory category;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = palette.spot(SpotInk.forSubject(category.id));
    return Pressable(
      selected: chosen,
      pressedScale: 0.96,
      onTap: onTap,
      child: SpringBuilder(
        value: chosen ? 1 : 0,
        spring: LooktaSprings.select,
        builder: (context, t, _) {
          final on = t.clamp(0.0, 1.0);
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    category.name,
                    style: context.type.headline.copyWith(
                      color: Color.lerp(palette.edge, ink, on),
                    ),
                  ),
                ),
                ClipRect(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: on,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: Gap.xs),
                      child: LooktaIcon(
                        LooktaGlyph.check,
                        size: 20,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Workspaces extends StatelessWidget {
  const _Workspaces(this.profile);

  final AccountProfile profile;

  @override
  Widget build(BuildContext context) => _Group(
    context.l10n.workspaces,
    spot: SpotInk.caramel,
    rows: [
      SettingRow(
        label: context.l10n.curatorStudio,
        onTap: () => context.push('/curator'),
      ),
      if (profile.canAdminister)
        SettingRow(
          label: context.l10n.adminConsole,
          onTap: () => context.push('/admin'),
        ),
    ],
  );
}

class _GuestAccount extends StatelessWidget {
  const _GuestAccount();

  @override
  Widget build(BuildContext context) => _Group(
    context.l10n.youAccount,
    spot: SpotInk.leaf,
    toned: true,
    rows: [
      Padding(
        padding: const EdgeInsets.only(bottom: Gap.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.profileGuestTitle, style: context.type.title),
            const SizedBox(height: Gap.xxs),
            Text(
              context.l10n.profileGuestBody,
              style: context.type.body.tint(context.palette.quiet),
            ),
            const SizedBox(height: Gap.md),
            InkButton(
              label: context.l10n.signIn,
              onTap: () => context.push('/login'),
            ),
            const SizedBox(height: Gap.xs),
            QuietButton(
              label: context.l10n.createAccount,
              onTap: () => context.push('/register'),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Account extends ConsumerWidget {
  const _Account(this.user, this.profile);

  final AppUser user;
  final AccountProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final quiet = context.palette.quiet;
    final unread =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;
    return _Group(
      l10n.youAccount,
      spot: SpotInk.leaf,
      toned: true,
      rows: [
        Padding(
          padding: const EdgeInsets.only(bottom: Gap.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile.displayName, style: context.type.title),
              Text(user.email, style: context.type.label.tint(quiet)),
              Text(
                _roleLabel(context, profile.role),
                style: context.type.caption.tint(quiet),
              ),
            ],
          ),
        ),
        SettingRow(
          label: l10n.notifications,
          value: unread == 0 ? null : '$unread',
          onTap: () => context.push('/notifications'),
        ),
        SettingRow(
          label: l10n.savedSearches,
          onTap: () => context.push('/saved-searches'),
        ),
        SettingRow(
          label: l10n.watchlists,
          onTap: () => context.push('/watchlists'),
        ),
        SettingRow(
          label: l10n.accountSettings,
          onTap: () => context.push('/account'),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextAction(
            label: l10n.signOut,
            onTap: () =>
                unawaited(ref.read(authControllerProvider.notifier).signOut()),
          ),
        ),
      ],
    );
  }
}

class _Reading extends ConsumerWidget {
  const _Reading();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currency = ref.watch(displayCurrencyControllerProvider);
    final country = ref.watch(shippingCountryControllerProvider);
    return _Group(
      l10n.youReading,
      spot: SpotInk.sky,
      rows: [
        _Choice(
          l10n.language,
          TabChoice(
            options: const ['ar', 'en'],
            value: ref.watch(localeControllerProvider).languageCode,
            // Each in its own script, for a reader stuck in the other one.
            labelOf: (code) => code == 'ar' ? 'العربية' : 'English',
            onChanged: (code) => ref
                .read(localeControllerProvider.notifier)
                .select(Locale(code)),
          ),
        ),
        _Choice(
          l10n.theme,
          TabChoice(
            options: const [ThemeMode.light, ThemeMode.dark, ThemeMode.system],
            value: ref.watch(themeModeControllerProvider),
            labelOf: (mode) => switch (mode) {
              ThemeMode.light => l10n.lightTheme,
              ThemeMode.dark => l10n.darkTheme,
              ThemeMode.system => l10n.systemTheme,
            },
            onChanged: (mode) =>
                ref.read(themeModeControllerProvider.notifier).select(mode),
          ),
        ),
        SettingRow(
          label: l10n.displayCurrency,
          value: l10n.currencyName(currency),
          onTap: () => unawaited(
            _choose(
              context,
              title: l10n.displayCurrency,
              codes: MarketPreferences.currencies,
              chosen: currency,
              nameOf: l10n.currencyName,
              onChosen: ref
                  .read(displayCurrencyControllerProvider.notifier)
                  .select,
            ),
          ),
        ),
        SettingRow(
          label: l10n.shippingCountry,
          value: _countryName(context, country),
          onTap: () => unawaited(
            _choose(
              context,
              title: l10n.shippingCountry,
              codes: MarketPreferences.countries,
              chosen: country,
              nameOf: (code) => _countryName(context, code),
              onChosen: ref
                  .read(shippingCountryControllerProvider.notifier)
                  .select,
            ),
          ),
        ),
      ],
    );
  }
}

/// What Lookta may do without being asked.
class _Quiet extends ConsumerWidget {
  const _Quiet({required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taste = ref.watch(tasteProvider).asData?.value ?? const Taste();
    return _Group(
      context.l10n.youQuiet,
      spot: SpotInk.violet,
      toned: true,
      rows: [
        ToggleRow(
          label: context.l10n.youPersonal,
          note: context.l10n.youPersonalNote,
          value: taste.personal,
          onChanged: (on) =>
              ref.read(tasteProvider.notifier).setPersonal(on: on).ignore(),
        ),
        if (signedIn) const _DeviceNotifications(),
      ],
    );
  }
}

/// Opt-in for device delivery, reported only once a token actually exists.
class _DeviceNotifications extends ConsumerWidget {
  const _DeviceNotifications();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deviceNotificationsProvider);
    Future<void> toggle(bool value) async {
      final enabled = await ref
          .read(deviceNotificationsProvider.notifier)
          .setEnabled(enabled: value);
      if (value && !enabled && context.mounted) {
        showNotice(context, context.l10n.deviceNotificationsDenied);
      }
    }

    return IgnorePointer(
      ignoring: state.isLoading,
      child: ToggleRow(
        label: context.l10n.deviceNotifications,
        note: context.l10n.deviceNotificationsBody,
        value: state.asData?.value ?? false,
        onChanged: (value) => unawaited(toggle(value)),
      ),
    );
  }
}

/// Offers [codes] on a sheet, the current one ticked.
Future<void> _choose(
  BuildContext context, {
  required String title,
  required List<String> codes,
  required String chosen,
  required String Function(String code) nameOf,
  required ValueChanged<String> onChosen,
}) => showPaperSheet<void>(
  context,
  title: title,
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final code in codes) ...[
        const Hairline(),
        Pressable(
          selected: code == chosen,
          onTap: () {
            LooktaHaptics.chosen();
            onChosen(code);
            Navigator.of(context).pop();
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Row(
              children: [
                Expanded(child: Text(nameOf(code), style: context.type.body)),
                if (code == chosen)
                  const LooktaIcon(LooktaGlyph.check, size: 20),
              ],
            ),
          ),
        ),
      ],
    ],
  ),
);

/// A setting whose choices are all in view.
class _Choice extends StatelessWidget {
  const _Choice(this.label, this.control);

  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.type.body),
        control,
      ],
    ),
  );
}

String _roleLabel(BuildContext context, AccountRole role) => switch (role) {
  AccountRole.shopper => context.l10n.roleShopper,
  AccountRole.curator => context.l10n.roleCurator,
  AccountRole.administrator => context.l10n.roleAdministrator,
};

/// Localized name for a supported shipping destination.
String _countryName(BuildContext context, String code) => switch (code) {
  'SA' => context.l10n.countrySA,
  'AE' => context.l10n.countryAE,
  'QA' => context.l10n.countryQA,
  'OM' => context.l10n.countryOM,
  'BH' => context.l10n.countryBH,
  'KW' => context.l10n.countryKW,
  'US' => context.l10n.countryUS,
  'GB' => context.l10n.countryGB,
  _ => code,
};
