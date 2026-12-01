import 'package:flutter/material.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/responsive_page.dart';

/// A tappable link rendered below a document section body.
@immutable
class InfoDocumentLink {
  final String label;
  final String url;

  const InfoDocumentLink({required this.label, required this.url});
}

/// A single section of an informational document (help center, privacy
/// policy, ...).
@immutable
class InfoDocumentSection {
  final IconData icon;
  final String title;
  final String body;
  final List<InfoDocumentLink> links;

  const InfoDocumentSection({
    required this.icon,
    required this.title,
    required this.body,
    this.links = const [],
  });
}

/// Shared, unified layout for long-form informational pages.
///
/// On large screens the content is capped to a readable line length and is
/// explicitly aligned to the start. Text is never centered horizontally, and
/// it is always left-aligned even inside expandable sections.
class InfoDocumentPage extends StatelessWidget {
  final String title;
  final IconData headerIcon;
  final String? eyebrow;
  final String intro;
  final List<InfoDocumentSection> sections;

  const InfoDocumentPage({
    super.key,
    required this.title,
    required this.headerIcon,
    this.eyebrow,
    required this.intro,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        centerTitle: false,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: ResponsivePageBody(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final header = _DocumentHeader(
                  icon: headerIcon,
                  eyebrow: eyebrow,
                  intro: intro,
                );
                final sectionsColumn = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < sections.length; i++) ...[
                      _DocumentSectionCard(
                        section: sections[i],
                        initiallyExpanded: i == 0,
                      ),
                      SizedBox(height: spacing.md),
                    ],
                  ],
                );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: spacing.lg),
                    header,
                    SizedBox(height: spacing.lg),
                    sectionsColumn,
                    SizedBox(height: spacing.xl),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DocumentHeader extends StatelessWidget {
  final IconData icon;
  final String? eyebrow;
  final String intro;

  const _DocumentHeader({
    required this.icon,
    this.eyebrow,
    required this.intro,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppThemes.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(context.radii.md),
            ),
            child: Icon(icon, color: AppThemes.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow!,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppThemes.primary,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                ],
                Text(
                  intro,
                  textAlign: TextAlign.start,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentSectionCard extends StatelessWidget {
  final InfoDocumentSection section;
  final bool initiallyExpanded;

  const _DocumentSectionCard({
    required this.section,
    required this.initiallyExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Container(
      decoration: context.glassCard,
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: Theme(
          data: theme.copyWith(
            dividerColor: Colors.transparent,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
          ),
          child: ExpansionTile(
            initiallyExpanded: initiallyExpanded,
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            // ExpansionTile defaults to centering its children. Force start
            // alignment so body text stays left-aligned on wide screens.
            expandedAlignment: AlignmentDirectional.centerStart
                .resolve(Directionality.of(context)),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            iconColor: AppThemes.primary,
            collapsedIconColor: theme.colorScheme.onSurfaceVariant,
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppThemes.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(context.radii.sm),
              ),
              child: Icon(section.icon, color: AppThemes.primary, size: 20),
            ),
            title: Text(
              section.title,
              textAlign: TextAlign.start,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _buildBody(context, section.body),
              ),
              if (section.links.isNotEmpty) ...[
                const SizedBox(height: 12),
                for (final link in section.links)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: OutlinedButton.icon(
                        onPressed: () => openExternalLink(context, link.url),
                        icon: const Icon(Icons.open_in_new, size: 18),
                        label: Text(link.label, textAlign: TextAlign.start),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppThemes.primary,
                          side: BorderSide(
                            color: AppThemes.primary.withValues(alpha: 0.35),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(context.radii.sm),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildBody(BuildContext context, String body) {
    final style = context.theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      height: 1.65,
    );
    final blocks = <Widget>[];

    for (final rawLine in body.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      final numbered = RegExp(r'^(\d+)[.)]\s+(.*)$').firstMatch(line);
      final bullet = RegExp(r'^[-•*]\s+(.*)$').firstMatch(line);
      final keyValue = RegExp(r'^([^:–—]{2,48}):\s+(.+)$').firstMatch(line);
      final dashedKeyValue =
          RegExp(r'^([^:–—]{2,48})\s+[-–—]\s+(.+)$').firstMatch(line);

      if (numbered != null) {
        blocks.add(_StepRow(
          number: numbered.group(1)!,
          text: numbered.group(2)!,
          textStyle: style,
        ));
      } else if (bullet != null) {
        blocks.add(_BulletRow(text: bullet.group(1)!, textStyle: style));
      } else if (line.startsWith('http://') || line.startsWith('https://')) {
        blocks.add(_InlineLink(url: line));
      } else if (keyValue != null) {
        blocks.add(_KeyValueLine(
          label: keyValue.group(1)!,
          value: keyValue.group(2)!,
          textStyle: style,
        ));
      } else if (dashedKeyValue != null) {
        blocks.add(_KeyValueLine(
          label: dashedKeyValue.group(1)!,
          value: dashedKeyValue.group(2)!,
          textStyle: style,
        ));
      } else {
        blocks.add(Text(
          line,
          textAlign: TextAlign.start,
          style: style,
        ));
      }
    }

    final spaced = <Widget>[];
    for (var i = 0; i < blocks.length; i++) {
      spaced.add(blocks[i]);
      if (i != blocks.length - 1) spaced.add(const SizedBox(height: 8));
    }
    return spaced;
  }
}

class _StepRow extends StatelessWidget {
  final String number;
  final String text;
  final TextStyle? textStyle;

  const _StepRow({
    required this.number,
    required this.text,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            color: AppThemes.primary.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: textStyle?.copyWith(
                color: AppThemes.primary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                height: 1,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, textAlign: TextAlign.start, style: textStyle),
        ),
      ],
    );
  }
}

class _BulletRow extends StatelessWidget {
  final String text;
  final TextStyle? textStyle;

  const _BulletRow({required this.text, this.textStyle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 8),
          decoration: const BoxDecoration(
            color: AppThemes.primary,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, textAlign: TextAlign.start, style: textStyle),
        ),
      ],
    );
  }
}

class _KeyValueLine extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? textStyle;

  const _KeyValueLine({
    required this.label,
    required this.value,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: textStyle?.copyWith(fontWeight: FontWeight.w600),
          ),
          TextSpan(text: value),
        ],
      ),
      textAlign: TextAlign.start,
      style: textStyle,
    );
  }
}

class _InlineLink extends StatelessWidget {
  final String url;

  const _InlineLink({required this.url});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: () => openExternalLink(context, url),
        borderRadius: BorderRadius.circular(UiConstants.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Text(
            url,
            textAlign: TextAlign.start,
            style: context.theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 1.65,
              color: AppThemes.primary,
              decoration: TextDecoration.underline,
              decorationColor: AppThemes.primary,
            ),
          ),
        ),
      ),
    );
  }
}
