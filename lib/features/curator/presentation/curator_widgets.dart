import 'package:flutter/material.dart';

import '../../../app/theme/lookta_tokens.dart';
import '../../../core/domain/app_failure.dart';
import '../../../core/foundation/latin_digits.dart';
import '../../../l10n/l10n.dart';
import '../domain/campaign_models.dart';
import '../domain/curator_models.dart';

/// Localized name of a workflow status.
String statusLabel(BuildContext context, ProductWorkflowStatus status) =>
    switch (status) {
      ProductWorkflowStatus.draft => context.l10n.statusDraft,
      ProductWorkflowStatus.pending => context.l10n.statusPending,
      ProductWorkflowStatus.approved => context.l10n.statusApproved,
      ProductWorkflowStatus.rejected => context.l10n.statusRejected,
      ProductWorkflowStatus.unpublished => context.l10n.statusUnpublished,
      ProductWorkflowStatus.unknown => context.l10n.statusUnknown,
    };

/// Accent that separates a status without relying on colour alone.
///
/// Every use of this pairs the colour with [statusLabel], so the status is
/// still readable to anyone who cannot distinguish the hues.
Color statusAccent(BuildContext context, ProductWorkflowStatus status) =>
    switch (status) {
      ProductWorkflowStatus.draft => context.lookta.mutedInk,
      ProductWorkflowStatus.pending => context.lookta.warning,
      ProductWorkflowStatus.approved => context.lookta.success,
      ProductWorkflowStatus.rejected => context.lookta.danger,
      ProductWorkflowStatus.unpublished ||
      ProductWorkflowStatus.unknown => context.lookta.mutedInk,
    };

/// Localized explanation of a workflow failure.
///
/// The server's own message is deliberately not shown here: it is English-only
/// operational text. Surfaces that can use it show it separately as detail.
String curatorFailureMessage(BuildContext context, Object error) {
  final code = error is AppFailure ? error.code : AppFailureCode.unavailable;
  return switch (code) {
    AppFailureCode.conflict => context.l10n.curatorConflict,
    AppFailureCode.forbidden ||
    AppFailureCode.unauthorized => context.l10n.curatorForbidden,
    AppFailureCode.validation => context.l10n.curatorValidation,
    AppFailureCode.duplicate => context.l10n.curatorDuplicate,
    AppFailureCode.inUse => context.l10n.curatorInUse,
    AppFailureCode.notFound => context.l10n.curatorNotFound,
    _ => context.l10n.curatorUnavailable,
  };
}

/// Localized name of a campaign status.
String campaignStatusLabel(BuildContext context, CampaignStatus status) =>
    switch (status) {
      CampaignStatus.draft => context.l10n.campaignStatusDraft,
      CampaignStatus.scheduled => context.l10n.campaignStatusScheduled,
      CampaignStatus.published => context.l10n.campaignStatusPublished,
      CampaignStatus.archived => context.l10n.campaignStatusArchived,
      CampaignStatus.unknown => context.l10n.statusUnknown,
    };

/// Accent that separates a campaign status without relying on colour alone.
Color campaignStatusAccent(BuildContext context, CampaignStatus status) =>
    switch (status) {
      CampaignStatus.draft => context.lookta.mutedInk,
      CampaignStatus.scheduled => context.lookta.warning,
      CampaignStatus.published => context.lookta.success,
      CampaignStatus.archived ||
      CampaignStatus.unknown => context.lookta.mutedInk,
    };

/// Compact, non-colour-only campaign status marker.
class CampaignStatusPill extends StatelessWidget {
  /// Creates a campaign status pill.
  const CampaignStatusPill({required this.status, super.key});

  /// Status to describe.
  final CampaignStatus status;

  @override
  Widget build(BuildContext context) {
    final accent = campaignStatusAccent(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Text(
        campaignStatusLabel(context, status),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Localized reason a draft cannot be submitted yet.
/// Explains one quality warning in the curator's own language.
String submissionWarningMessage(BuildContext context, SubmissionWarning why) =>
    switch (why) {
      SubmissionWarning.noTags => context.l10n.warningNoTags,
      SubmissionWarning.singleImage => context.l10n.warningSingleImage,
      SubmissionWarning.noTranslation => context.l10n.warningNoTranslation,
      SubmissionWarning.generatedImage => context.l10n.warningGeneratedImage,
    };

String submissionBlockerMessage(BuildContext context, SubmissionBlocker why) =>
    switch (why) {
      SubmissionBlocker.description => context.l10n.blockerDescription,
      SubmissionBlocker.editorialReason => context.l10n.blockerEditorialReason,
      SubmissionBlocker.specifications => context.l10n.blockerSpecifications,
      SubmissionBlocker.heroImage => context.l10n.blockerHeroImage,
    };

/// Compact, non-colour-only status marker.
class StatusPill extends StatelessWidget {
  /// Creates a status pill.
  const StatusPill({required this.status, super.key});

  /// Status to describe.
  final ProductWorkflowStatus status;

  @override
  Widget build(BuildContext context) {
    final accent = statusAccent(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Text(
        statusLabel(context, status),
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Formats a conversion rate, or names why there is not one yet.
///
/// A null rate means nothing was clicked, which is not the same as a rate of
/// zero: one is an absence of traffic, the other a failure to convert it.
String conversionRateLabel(BuildContext context, double? rate) => rate == null
    ? context.l10n.curatorPerformancePending
    : LatinDigits.percent(
        Localizations.localeOf(context).toString(),
        rate,
        decimalDigits: 1,
      );

/// Marks a panel's figures as a trailing-window model rather than a total.
class PerformanceWindowChip extends StatelessWidget {
  /// Creates the window chip.
  const PerformanceWindowChip({super.key});

  @override
  Widget build(BuildContext context) {
    final accent = context.lookta.mutedInk;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Text(
        context.l10n.curatorPerformanceWindow,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// One money total per currency, or a line saying why there is none yet.
///
/// Orders settle in the buyer's currency, so two currencies stay two
/// figures on the card: adding them together would produce a number that
/// measures nothing. The amount is rendered from the server's own decimal
/// text, never from a parsed `double`.
class CuratorMoneyCard extends StatelessWidget {
  /// Creates a money card labelled [label].
  const CuratorMoneyCard({
    required this.label,
    required this.figures,
    required this.accent,
    super.key,
  });

  /// What the figures measure.
  final String label;

  /// One total per currency, empty until the first order settles.
  final List<CuratorMoney> figures;

  /// Accent stripe colour, always paired with [label].
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 260,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(26),
        boxShadow: context.lookta.deepShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 5,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(height: 20),
          if (figures.isEmpty)
            Text(
              context.l10n.curatorPerformancePending,
              style: theme.textTheme.titleMedium?.copyWith(
                color: context.lookta.mutedInk,
              ),
            )
          else
            for (final money in figures)
              Text(
                '${money.currencyCode} ${money.amount}',
                style: theme.textTheme.headlineSmall,
              ),
          const SizedBox(height: 6),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
