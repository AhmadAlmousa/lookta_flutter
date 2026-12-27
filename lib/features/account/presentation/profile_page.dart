import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/settings/app_settings.dart';
import '../../../app/settings/market_preferences.dart';
import '../../../app/theme/lookta_tokens.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_expressive.dart';
import '../../../shared/widgets/lookta_image.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../../shared/widgets/lookta_state_widgets.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/app_user.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/presentation/widgets/product_grid.dart';
import '../../engagement/application/device_notifications.dart';
import '../../engagement/application/engagement_providers.dart';
import '../application/account_providers.dart';
import '../domain/account_profile.dart';

/// Identity, role destinations, device preferences, and saved products.
class ProfilePage extends ConsumerWidget {
  /// Creates the shopper Profile destination.
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final themeColorSource = ref.watch(themeColorSourceControllerProvider);
    final wallpaperColorsAvailable = ref.watch(
      wallpaperColorAvailabilityProvider,
    );
    final currency = ref.watch(displayCurrencyControllerProvider);
    final country = ref.watch(shippingCountryControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.asData?.value;
    final profileState = ref.watch(accountProfileProvider);
    final profile = profileState.asData?.value;
    // Role-bearing entry points wait for the server-authoritative profile.
    // Falling back to a synthesized shopper would let a transient fetch
    // failure silently hide an administrator's own console link.
    final identity =
        profile ?? (user == null ? null : AccountProfile.fromUser(user));
    final segmentDirection = MediaQuery.textScalerOf(context).scale(1) >= 1.35
        ? Axis.vertical
        : Axis.horizontal;
    return SingleChildScrollView(
      key: const PageStorageKey<String>('profile-scroll'),
      child: LooktaPage(
        maxWidth: 940,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            user == null
                ? _GuestCard(
                    onSignIn: () => context.push('/login'),
                    onRegister: () => context.push('/register'),
                  )
                : _AccountCard(
                    user: user,
                    profile: identity!,
                    onSignOut: () =>
                        ref.read(authControllerProvider.notifier).signOut(),
                  ),
            if (profile case final value? when value.canCurate) ...[
              const SizedBox(height: 24),
              _RoleDestinations(profile: value),
            ],
            if (user != null) ...[
              const SizedBox(height: 28),
              const _AccountTools(),
            ],
            const SizedBox(height: 28),
            LooktaGroupLabel(context.l10n.preferences),
            _MarketPreferences(
              currency: currency,
              country: country,
              onCurrency: (value) => ref
                  .read(displayCurrencyControllerProvider.notifier)
                  .select(value),
              onCountry: (value) => ref
                  .read(shippingCountryControllerProvider.notifier)
                  .select(value),
            ),
            const SizedBox(height: 26),
            LooktaGroupLabel(context.l10n.language),
            SegmentedButton<String>(
              direction: segmentDirection,
              segments: [
                ButtonSegment(
                  value: 'ar',
                  icon: const Icon(Icons.translate_rounded),
                  label: Text(context.l10n.arabic),
                ),
                ButtonSegment(
                  value: 'en',
                  icon: const Icon(Icons.language_rounded),
                  label: Text(context.l10n.english),
                ),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (selection) {
                ref
                    .read(localeControllerProvider.notifier)
                    .select(Locale(selection.first));
              },
            ),
            const SizedBox(height: 26),
            LooktaGroupLabel(context.l10n.theme),
            SegmentedButton<ThemeMode>(
              direction: segmentDirection,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(Icons.brightness_auto_outlined),
                  label: Text(context.l10n.systemTheme),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text(context.l10n.lightTheme),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text(context.l10n.darkTheme),
                ),
              ],
              selected: {themeMode},
              onSelectionChanged: (selection) {
                ref
                    .read(themeModeControllerProvider.notifier)
                    .select(selection.first);
              },
            ),
            const SizedBox(height: 26),
            LooktaGroupLabel(context.l10n.colorSource),
            Text(
              wallpaperColorsAvailable
                  ? context.l10n.colorSourceBody
                  : context.l10n.wallpaperColorsUnavailable,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<ThemeColorSource>(
              direction: segmentDirection,
              segments: [
                ButtonSegment(
                  value: ThemeColorSource.wallpaper,
                  enabled: wallpaperColorsAvailable,
                  icon: const Icon(Icons.wallpaper_rounded),
                  label: Text(context.l10n.wallpaperColors),
                ),
                ButtonSegment(
                  value: ThemeColorSource.content,
                  icon: const Icon(Icons.palette_outlined),
                  label: Text(context.l10n.contentColors),
                ),
              ],
              selected: {
                wallpaperColorsAvailable
                    ? themeColorSource
                    : ThemeColorSource.content,
              },
              onSelectionChanged: (selection) {
                ref
                    .read(themeColorSourceControllerProvider.notifier)
                    .select(selection.first);
              },
            ),
            const SizedBox(height: 42),
            _ProfileSavedProducts(signedIn: user != null),
          ],
        ),
      ),
    );
  }
}

class _MarketPreferences extends StatelessWidget {
  const _MarketPreferences({
    required this.currency,
    required this.country,
    required this.onCurrency,
    required this.onCountry,
  });

  final String currency;
  final String country;
  final ValueChanged<String> onCurrency;
  final ValueChanged<String> onCountry;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final vertical =
            constraints.maxWidth < 620 ||
            MediaQuery.textScalerOf(context).scale(1) >= 1.5;
        final countryField = DropdownButtonFormField<String>(
          initialValue: country,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: context.l10n.shippingCountry,
            prefixIcon: const Icon(Icons.local_shipping_outlined),
          ),
          // Driven by the single supported-market list so preferences can
          // never offer a destination the rest of the app cannot honour.
          items: MarketPreferences.countries
              .map(
                (code) => DropdownMenuItem(
                  value: code,
                  child: Text(_countryName(context, code)),
                ),
              )
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) {
              onCountry(value);
            }
          },
        );
        final currencyField = DropdownButtonFormField<String>(
          initialValue: currency,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: context.l10n.displayCurrency,
            prefixIcon: const Icon(Icons.currency_exchange_rounded),
          ),
          items: MarketPreferences.currencies
              .map((code) => DropdownMenuItem(value: code, child: Text(code)))
              .toList(growable: false),
          onChanged: (value) {
            if (value != null) {
              onCurrency(value);
            }
          },
        );
        if (vertical) {
          return Column(
            children: [countryField, const SizedBox(height: 14), currencyField],
          );
        }
        return Row(
          children: [
            Expanded(child: countryField),
            const SizedBox(width: 16),
            Expanded(child: currencyField),
          ],
        );
      },
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.user,
    required this.profile,
    required this.onSignOut,
  });

  final AppUser user;
  final AccountProfile profile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The same identity tile the boards give the product page's curator: one
    // flat container, the avatar on the primary role, the name and address
    // stacked, and the role stated as a badge rather than as coloured bold
    // text pretending to be a badge.
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(context.shapes.extraLarge),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: profile.avatarUrl == null
                ? CircleAvatar(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: Text(
                      profile.displayName.characters.first.toUpperCase(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: scheme.onPrimary,
                      ),
                    ),
                  )
                : LooktaImage.network(
                    profile.avatarUrl!,
                    semanticLabel: profile.displayName,
                    borderRadius: BorderRadius.circular(99),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                LooktaBadge(
                  label: _roleLabel(context, profile.role),
                  background: scheme.tertiaryContainer,
                  foreground: scheme.onTertiaryContainer,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            children: [
              IconButton(
                tooltip: context.l10n.accountSettings,
                onPressed: () => context.push('/account'),
                icon: const Icon(Icons.manage_accounts_outlined),
              ),
              IconButton(
                tooltip: context.l10n.signOut,
                onPressed: onSignOut,
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccountTools extends ConsumerWidget {
  const _AccountTools();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread =
        ref.watch(unreadNotificationCountProvider).asData?.value ?? 0;
    // One grouped list rather than three separately outlined tiles in a Wrap,
    // which left a ragged row at most widths and read as three cards.
    return LooktaRowGroup(
      label: context.l10n.accountTools,
      children: [
        LooktaRow(
          icon: Icons.notifications_none_rounded,
          title: context.l10n.notifications,
          trailing: unread == 0 ? null : LooktaBadge(label: '$unread'),
          onTap: () => context.push('/notifications'),
        ),
        LooktaRow(
          icon: Icons.saved_search,
          title: context.l10n.savedSearches,
          onTap: () => context.push('/saved-searches'),
        ),
        LooktaRow(
          icon: Icons.visibility_outlined,
          title: context.l10n.watchlists,
          onTap: () => context.push('/watchlists'),
        ),
        const _DeviceNotificationsSwitch(),
      ],
    );
  }
}

/// Opt-in for device delivery, reported only once a token actually exists.
class _DeviceNotificationsSwitch extends ConsumerWidget {
  const _DeviceNotificationsSwitch();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(deviceNotificationsProvider);
    Future<void> toggle({required bool value}) async {
      final enabled = await ref
          .read(deviceNotificationsProvider.notifier)
          .setEnabled(enabled: value);
      if (value && !enabled && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.deviceNotificationsDenied)),
        );
      }
    }

    // A row of the same group, with the switch as its trailing control, so the
    // opt-in sits with the notification destinations it governs.
    return LooktaRow(
      icon: Icons.phone_iphone_rounded,
      title: context.l10n.deviceNotifications,
      subtitle: context.l10n.deviceNotificationsBody,
      trailing: Switch.adaptive(
        value: state.asData?.value ?? false,
        onChanged: state.isLoading
            ? null
            : (value) => unawaited(toggle(value: value)),
      ),
    );
  }
}

class _RoleDestinations extends StatelessWidget {
  const _RoleDestinations({required this.profile});

  final AccountProfile profile;

  @override
  Widget build(BuildContext context) {
    return LooktaRowGroup(
      label: context.l10n.workspaces,
      children: [
        if (profile.canCurate)
          LooktaRow(
            icon: Icons.auto_awesome_mosaic_outlined,
            title: context.l10n.curatorStudio,
            onTap: () => context.push('/curator'),
          ),
        if (profile.canAdminister)
          LooktaRow(
            icon: Icons.admin_panel_settings_outlined,
            title: context.l10n.adminConsole,
            onTap: () => context.push('/admin'),
          ),
      ],
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard({required this.onSignIn, required this.onRegister});

  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: context.elevation.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            foregroundColor: const Color(0xFF1D2410),
            child: const Icon(Icons.person_outline_rounded, size: 30),
          ),
          const SizedBox(height: 22),
          Text(
            context.l10n.profileGuestTitle,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.profileGuestBody,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton(
                onPressed: onSignIn,
                child: Text(context.l10n.signIn),
              ),
              OutlinedButton(
                onPressed: onRegister,
                child: Text(context.l10n.createAccount),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileSavedProducts extends ConsumerWidget {
  const _ProfileSavedProducts({required this.signedIn});

  final bool signedIn;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likes = ref.watch(guestLikesProvider);
    final savedCatalog = ref.watch(savedCatalogProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.savedProducts,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          signedIn
              ? context.l10n.accountLikesBody
              : context.l10n.guestLikesBody,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        switch ((likes, savedCatalog)) {
          (AsyncData(value: final likedIds), AsyncData(value: final products))
              when likedIds.isNotEmpty && products.isNotEmpty =>
            ProductGrid(products: products, placement: 'profile_saved'),
          (AsyncData(value: final likedIds), AsyncData())
              when likedIds.isNotEmpty =>
            LooktaEmptyState(
              icon: Icons.inventory_2_outlined,
              title: context.l10n.savedProductsUnavailableTitle,
              body: context.l10n.savedProductsUnavailableBody,
            ),
          (AsyncError(), _) || (_, AsyncError()) => LooktaInlineError(
            message: context.l10n.likesLoadFailed,
            onRetry: () {
              ref
                ..invalidate(guestLikesProvider)
                ..invalidate(savedCatalogProvider);
            },
          ),
          (AsyncLoading(), _) ||
          (_, AsyncLoading()) => const ProductGridSkeleton(),
          _ => LooktaEmptyState(
            icon: Icons.bookmark_border_rounded,
            title: context.l10n.noLikesTitle,
            body: context.l10n.noLikesBody,
          ),
        },
      ],
    );
  }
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
