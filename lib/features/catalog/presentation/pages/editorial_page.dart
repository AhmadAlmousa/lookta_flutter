import 'package:flutter/material.dart';

import '../../../../app/theme/lookta_tokens.dart';
import '../../../../shared/widgets/lookta_image.dart';
import '../../../../shared/widgets/lookta_page.dart';

/// Shared destination for public editorial entities being backend-integrated.
class EditorialPage extends StatelessWidget {
  /// Creates a public editorial destination.
  const EditorialPage({
    required this.kind,
    required this.identifier,
    super.key,
  });

  /// Localized entity type label.
  final String kind;

  /// Canonical slug or identifier.
  final String identifier;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: LooktaPage(
          maxWidth: 820,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kind,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: context.lookta.coral),
              ),
              const SizedBox(height: 14),
              Text(
                identifier.replaceAll('-', ' '),
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 24),
              Container(
                height: 360,
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: context.lookta.deepShadow,
                ),
                child: LooktaImage.asset(
                  'assets/images/lookta_folio_hero.png',
                  semanticLabel: identifier.replaceAll('-', ' '),
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
