import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../app/theme/theme_controller.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/lookta_page.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/domain/app_user.dart';

/// Guest profile and device preference surface.
class ProfilePage extends ConsumerWidget {
  /// Creates the profile page.
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeModeControllerProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.asData?.value;
    final segmentDirection = MediaQuery.textScalerOf(context).scale(1) >= 1.35
        ? Axis.vertical
        : Axis.horizontal;
    return SingleChildScrollView(
      child: LooktaPage(
        maxWidth: 760,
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
                    onSignOut: () =>
                        ref.read(authControllerProvider.notifier).signOut(),
                  ),
            const SizedBox(height: 30),
            Text(
              context.l10n.language,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 30),
            Text(
              context.l10n.theme,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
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
            const SizedBox(height: 36),
            const Divider(),
            const SizedBox(height: 20),
            _WorkspaceLink(
              icon: Icons.auto_awesome_mosaic_outlined,
              title: context.l10n.curatorStudio,
              onTap: () => context.push('/curator'),
            ),
            const SizedBox(height: 12),
            _WorkspaceLink(
              icon: Icons.admin_panel_settings_outlined,
              title: context.l10n.adminConsole,
              onTap: () => context.push('/admin'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.user, required this.onSignOut});

  final AppUser user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: context.lookta.deepShadow,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: context.lookta.lime,
            foregroundColor: const Color(0xFF1D2410),
            child: const Icon(Icons.verified_user_outlined),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.profileSignedInTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.lookta.mutedInk,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: context.l10n.signOut,
            onPressed: onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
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
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: context.lookta.deepShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: context.lookta.lime,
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
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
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

class _WorkspaceLink extends StatelessWidget {
  const _WorkspaceLink({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: Icon(icon, color: context.lookta.coral),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
      onTap: onTap,
    );
  }
}
