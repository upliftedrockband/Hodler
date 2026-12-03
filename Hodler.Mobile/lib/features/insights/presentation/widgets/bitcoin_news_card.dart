import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/bitcoin_news.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// The newest headlines from the Bitcoin feeds the instance follows.
///
/// Hodler does not write or summarize the news: the API merges the feeds and
/// serves plain-text headlines, and each row opens the article on the
/// publisher's site. The card keeps the list short on purpose — it is context
/// for the price, not a reader.
class BitcoinNewsCard extends StatelessWidget {
  /// How many headlines the card shows; the API caches many more.
  static const int maxVisible = 6;

  /// Inner width at which the list splits into two columns so a headline and
  /// its summary keep a readable measure instead of stretching across the card.
  static const double twoColumnMinWidth = 700;

  final List<BitcoinNewsArticle> articles;

  /// True while the list is being fetched, so the card shows a skeleton rather
  /// than claiming there is no news.
  final bool loading;

  const BitcoinNewsCard({
    super.key,
    this.articles = const [],
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final visible = articles.take(maxVisible).toList(growable: false);

    return InsightsCard(
      icon: Icons.newspaper_rounded,
      title: l10n.insightsNewsTitle,
      description: l10n.insightsNewsIntro,
      child: loading
          ? const _NewsSkeleton()
          : visible.isEmpty
          ? _NewsEmpty(message: l10n.insightsNewsEmpty)
          : LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < twoColumnMinWidth ||
                    visible.length <= 3) {
                  return _NewsList(articles: visible);
                }

                final split = (visible.length + 1) ~/ 2;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _NewsList(articles: visible.sublist(0, split)),
                    ),
                    SizedBox(width: context.spacing.xl),
                    Expanded(
                      child: _NewsList(articles: visible.sublist(split)),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// The headlines of one column, separated by hairlines rather than nested
/// boxes.
class _NewsList extends StatelessWidget {
  final List<BitcoinNewsArticle> articles;

  const _NewsList({required this.articles});

  @override
  Widget build(BuildContext context) {
    final cs = context.theme.colorScheme;

    return Column(
      children: [
        for (var index = 0; index < articles.length; index++) ...[
          if (index > 0)
            Divider(height: 1, thickness: 1, color: cs.outline),
          _NewsRow(article: articles[index]),
        ],
      ],
    );
  }
}

class _NewsRow extends StatelessWidget {
  final BitcoinNewsArticle article;

  const _NewsRow({required this.article});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Semantics(
      link: true,
      child: InkWell(
        onTap: () => openExternalLink(context, article.url),
        borderRadius: BorderRadius.circular(context.radii.sm),
        splashColor: AppThemes.primary.withValues(alpha: 0.08),
        highlightColor: AppThemes.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Meta(article: article),
                    const SizedBox(height: 6),
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    if (article.summary case final summary?) ...[
                      const SizedBox(height: 6),
                      Text(
                        summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12.5,
                          height: 1.5,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.north_east_rounded,
                  size: 15,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The publication and the day it published, in the reader's locale.
class _Meta extends StatelessWidget {
  final BitcoinNewsArticle article;

  const _Meta({required this.article});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final publishedAt = article.publishedAt;
    final date = publishedAt == null
        ? null
        : DateFormat.MMMd(
            Localizations.localeOf(context).toLanguageTag(),
          ).format(publishedAt);

    return Row(
      children: [
        if (article.source.isNotEmpty)
          Flexible(
            child: Text(
              article.source.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppThemes.mono(
                10,
                AppThemes.primaryTextColor(context),
                letterSpacing: 1.1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        if (article.source.isNotEmpty && date != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Text(
              '\u00b7',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        if (date != null)
          Text(
            date,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

class _NewsEmpty extends StatelessWidget {
  final String message;

  const _NewsEmpty({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.cloud_off_rounded, size: 18, color: cs.onSurfaceVariant),
        SizedBox(width: context.spacing.sm),
        Expanded(
          child: Text(
            message,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12.5,
              height: 1.5,
              color: cs.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

class _NewsSkeleton extends StatelessWidget {
  const _NewsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < 3; index++) ...[
          if (index > 0) SizedBox(height: context.spacing.lg),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerLoading(width: 120, height: 10, borderRadius: 4),
              const SizedBox(height: 8),
              const ShimmerLoading(height: 16, borderRadius: 4),
              const SizedBox(height: 6),
              const ShimmerLoading(
                width: double.infinity,
                height: 12,
                borderRadius: 4,
              ),
            ],
          ),
        ],
      ],
    );
  }
}
