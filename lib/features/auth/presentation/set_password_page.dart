import 'package:flutter/material.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../shared/widgets/lookta_page.dart';

/// Password recovery destination reached from a validated recovery session.
class SetPasswordPage extends StatelessWidget {
  /// Creates the recovery form.
  const SetPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: LooktaPage(
        maxWidth: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a new password',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 10),
            Text(
              'The form becomes active after Supabase restores a valid recovery session.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: context.lookta.mutedInk),
            ),
            const SizedBox(height: 24),
            const TextField(
              enabled: false,
              obscureText: true,
              decoration: InputDecoration(labelText: 'New password'),
            ),
            const SizedBox(height: 14),
            const TextField(
              enabled: false,
              obscureText: true,
              decoration: InputDecoration(labelText: 'Confirm password'),
            ),
            const SizedBox(height: 18),
            const FilledButton(onPressed: null, child: Text('Update password')),
          ],
        ),
      ),
    );
  }
}
