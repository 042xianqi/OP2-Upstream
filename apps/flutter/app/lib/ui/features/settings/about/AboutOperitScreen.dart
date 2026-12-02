// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:operit2/l10n/generated/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common/OperitLogoMark.dart';
import '../../../theme/OperitGlassSurface.dart';
import '../../../../core/application/OperitBuildIdentity.dart';
import '../../../../core/update/AppUpdateController.dart';
import '../../../../core/update/AppUpdateModels.dart';
import '../../update/AppUpdateBadge.dart';
import '../../update/AppUpdateDialog.dart';

final Uri _projectUri = Uri.parse('https://github.com/042xianqi/OP2-Upstream');
final Uri _documentationUri = Uri.parse(
  'https://github.com/042xianqi/OP2-Upstream#readme',
);
final Uri _contactUri = Uri.parse('mailto:aaswordsman@foxmail.com');

class AboutOperitScreen extends StatelessWidget {
  const AboutOperitScreen({super.key});

  /// Builds the Operit2 project information screen.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final updates =
        AppUpdateScope.maybeOf(context) ?? AppUpdateController.instance;
    // A plain scroll view: the column is sized by its children alone, so there
    // is no reason to measure the viewport and stretch the content out to full
    // height (that left a large empty band under the brand plate).
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _AboutHeader(),
              const SizedBox(height: 24),
              if (updates.enabled) ...<Widget>[
                _AboutSection(
                  title: l10n.aboutUpdateSection,
                  child: const _AboutUpdateAction(),
                ),
                const SizedBox(height: 12),
              ],
              const _AboutSection(
                title: 'KAIYANG \u66f4\u65b0\u65e5\u5fd7',
                child: _KaiyangChangelog(),
              ),
              const SizedBox(height: 12),
              _AboutSection(
                title: operitAppDisplayName,
                child: Text(l10n.aboutAppDescription),
              ),
              const SizedBox(height: 12),
              const _ProjectLinksSection(),
              const SizedBox(height: 12),
              const _SupportSection(),
              const SizedBox(height: 24),
              const _CopyrightNotice(),
            ],
          ),
        ),
      ),
    );
  }
}
class _AboutHeader extends StatefulWidget {
  /// Creates the application identity header.
  const _AboutHeader();

  /// Creates the state that reads installed application metadata.
  @override
  State<_AboutHeader> createState() => _AboutHeaderState();
}

class _AboutHeaderState extends State<_AboutHeader> {
  late final Future<String> _appVersion;

  /// Starts one metadata read for this header instance.
  @override
  void initState() {
    super.initState();
    _appVersion = _readAppVersion();
  }

  /// Reads the version and build number from the installed application package.
  Future<String> _readAppVersion() async {
    final packageInfo = await PackageInfo.fromPlatform();
    if (packageInfo.version.trim().isEmpty ||
        packageInfo.buildNumber.trim().isEmpty) {
      throw StateError('Application package version or build number is empty.');
    }
    return '${packageInfo.version}+${packageInfo.buildNumber}';
  }

  /// Builds the application identity header.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: OperitLogoMark(size: 76, color: colorScheme.primary),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          operitAppDisplayName,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        FutureBuilder<String>(
          future: _appVersion,
          builder: (context, snapshot) {
            final style = Theme.of(context).textTheme.bodyMedium;
            if (snapshot.hasError) {
              return Text(
                l10n.aboutReadVersionFailed(snapshot.error.toString()),
                style: style?.copyWith(color: colorScheme.error),
                textAlign: TextAlign.center,
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return Text(
                l10n.aboutReadingVersion,
                style: style?.copyWith(color: colorScheme.onSurfaceVariant),
              );
            }
            return Column(
              children: <Widget>[
                Text(
                  l10n.aboutVersion(snapshot.requireData),
                  style: style?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                const _KaiyangBadge(),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Renders the KAIYANG build signature beneath the version line.
///
/// The plate is purely decorative, so it is a plain StatelessWidget: there is
/// no animation to drive and nothing to dispose.
class _KaiyangBadge extends StatelessWidget {
  /// Creates the fork attribution plate shown under the version line.
  const _KaiyangBadge();

  /// Brand wordmark shown on the plate.
  static const String _brand = 'KAIYANG';

  /// Build flavour line under the wordmark.
  static const String _tagline = 'CUSTOM BUILD';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // IntrinsicWidth keeps the plate exactly as wide as its content. Without it
    // a stretch-aligned parent would make the plate span the whole row and the
    // lettering would look off centre.
    return Center(
      child: IntrinsicWidth(
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 14, 22, 14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color.alphaBlend(
                  colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.10),
                  colorScheme.surface,
                ),
                Color.alphaBlend(
                  colorScheme.tertiary.withValues(alpha: isDark ? 0.22 : 0.10),
                  colorScheme.surface,
                ),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.35),
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colorScheme.primary.withValues(
                  alpha: isDark ? 0.22 : 0.12,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _brand,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 5.0,
                      color: colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  _hairline(colorScheme, false),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      _tagline,
                      style: textTheme.labelSmall?.copyWith(
                        letterSpacing: 3.0,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  _hairline(colorScheme, true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Thin gradient rule that fades away from the tagline text.
  Widget _hairline(ColorScheme colorScheme, bool reversed) {
    final faded = colorScheme.primary.withValues(alpha: 0.0);
    final solid = colorScheme.primary.withValues(alpha: 0.55);
    return Container(
      width: 26,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: reversed ? <Color>[solid, faded] : <Color>[faded, solid],
        ),
      ),
    );
  }
}

class _AboutUpdateAction extends StatelessWidget {
  /// Creates the About-page update entry.
  const _AboutUpdateAction();

  /// Checks explicitly when needed and opens the shared update flow.
  Future<void> _openUpdates(
    BuildContext context,
    AppUpdateController controller,
  ) async {
    if (!controller.visible) await controller.check(force: true);
    if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
    if (controller.visible) {
      await showAppUpdateDialog(context, controller: controller);
    } else if (controller.error == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.aboutUpToDate)));
    }
  }

  /// Uses the same controller and dialog as the sidebar logo.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final controller =
        AppUpdateScope.maybeOf(context) ?? AppUpdateController.instance;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final checking = controller.phase == AppUpdatePhase.checking;
        final subtitle = checking
            ? l10n.aboutCheckingUpdates
            : controller.visible
            ? controller.busy
                  ? l10n.aboutUpdatingTo(controller.release!.version)
                  : l10n.appUpdateAvailableVersion(controller.release!.version)
            : controller.error != null
            ? l10n.aboutRetryCheck
            : l10n.aboutCheckHint;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.system_update_alt, color: colors.primary),
          title: Text(l10n.extensionsCheckUpdates),
          subtitle: Text(subtitle),
          trailing: checking
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
          onTap: checking ? null : () => _openUpdates(context, controller),
        );
      },
    );
  }
}

class _ProjectLinksSection extends StatelessWidget {
  const _ProjectLinksSection();

  /// Builds the project and license actions.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _AboutSection(
      title: l10n.aboutProject,
      child: Column(
        children: <Widget>[
          _AboutActionRow(
            icon: Icons.code_outlined,
            title: l10n.aboutSource,
            subtitle: 'github.com/042xianqi/OP2-Upstream',
            onTap: () => _launchExternalUri(context, _projectUri),
          ),
          const Divider(height: 1),
          _AboutActionRow(
            icon: Icons.menu_book_outlined,
            title: l10n.aboutDocs,
            subtitle: l10n.aboutDocsSubtitle,
            onTap: () => _launchExternalUri(context, _documentationUri),
          ),
          const Divider(height: 1),
          _AboutActionRow(
            icon: Icons.description_outlined,
            title: l10n.aboutLicenses,
            subtitle: l10n.aboutLicenseSubtitle,
            onTap: () => _showOpenSourceLicenses(context),
          ),
        ],
      ),
    );
  }
}

class _SupportSection extends StatelessWidget {
  const _SupportSection();

  /// Builds the maintainer contact action.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _AboutSection(
      title: l10n.aboutContact,
      child: _AboutActionRow(
        icon: Icons.alternate_email_outlined,
        title: l10n.aboutDeveloper,
        subtitle: 'aaswordsman@foxmail.com',
        onTap: () => _launchExternalUri(context, _contactUri),
      ),
    );
  }
}

class _CopyrightNotice extends StatelessWidget {
  const _CopyrightNotice();

  /// Builds the project copyright notice.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Text(
      l10n.aboutCopyright,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.title, required this.child});

  final String title;
  final Widget child;

  /// Builds one grouped area of the about screen.
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return OperitGlassSurface(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(
        color: colorScheme.outlineVariant.withValues(alpha: 0.18),
      ),
      material: true,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _AboutActionRow extends StatelessWidget {
  const _AboutActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Future<void> Function() onTap;

  /// Builds one external about-page action.
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.open_in_new_outlined, size: 20),
      onTap: onTap,
    );
  }
}

class _OpenSourceComponent {
  const _OpenSourceComponent({
    required this.name,
    required this.license,
    required this.description,
  });

  final String name;
  final String license;
  final String description;
}

const List<_OpenSourceComponent> _openSourceComponents = <_OpenSourceComponent>[
  _OpenSourceComponent(
    name: 'Operit2',
    license: 'AGPL-3.0',
    description: 'AI workspace application and runtime.',
  ),
  _OpenSourceComponent(
    name: 'Flutter',
    license: 'BSD-3-Clause',
    description: 'Cross-platform application framework.',
  ),
  _OpenSourceComponent(
    name: 'xterm',
    license: 'MIT',
    description: 'Embedded terminal widget.',
  ),
  _OpenSourceComponent(
    name: 'flutter_math_fork',
    license: 'Apache-2.0',
    description: 'LaTeX and mathematical expression rendering.',
  ),
  _OpenSourceComponent(
    name: 'liquid_glass_widgets',
    license: 'MIT',
    description: 'Glass surface widgets used by the app theme.',
  ),
  _OpenSourceComponent(
    name: 'webview_all',
    license: 'MIT',
    description: 'Cross-platform WebView integration.',
  ),
];

/// Opens an external URI using the platform handler.
///
/// When no activity can handle the URI (for example no browser or mail app),
/// copies the address to the clipboard and notifies the user instead of
/// surfacing an unhandled platform exception.
Future<void> _launchExternalUri(BuildContext context, Uri uri) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      throw StateError('Unable to open $uri');
    }
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: uri.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.aboutLinkCopied(uri.toString()))),
      );
    }
  }
}

/// Opens the bundled component license list.
Future<void> _showOpenSourceLicenses(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(l10n.aboutLicenses),
        content: SizedBox(
          width: 520,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: _openSourceComponents.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final component = _openSourceComponents[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(component.name),
                subtitle: Text(component.description),
                trailing: Text(
                  component.license,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            },
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      );
    },
  );
}

/// Version history owned by this fork. Every entry folds open into two buckets:
/// what this fork changed, and what was inherited from the official project.
class _KaiyangChangelog extends StatefulWidget {
  const _KaiyangChangelog();

  @override
  State<_KaiyangChangelog> createState() => _KaiyangChangelogState();
}

class _KaiyangChangelogState extends State<_KaiyangChangelog> {
  /// Entries currently unfolded. The newest one starts open.
  final Set<int> _expanded = <int>{0};

  /// Newest first. One entry per shipped KAIYANG build.
  static const List<
      ({String version, String date, List<String> fork, List<String> upstream})>
      _entries = <
          ({String version, String date, List<String> fork, List<String> upstream})>[
    (
      version: '2.0.0-yang0.1.6',
      date: '2026-12-02',
      fork: <String>[
        '\u66f4\u65b0\u65e5\u5fd7\u6539\u4e3a\u53ef\u6298\u53e0\u4e8c\u7ea7\u83dc\u5355\uff1a\u6bcf\u6761\u7248\u672c\u9ed8\u8ba4\u6536\u8d77\uff0c\u70b9\u5f00\u5206\u300c\u672c fork \u6539\u52a8\u300d\u4e0e\u300c\u5b98\u65b9\u4e0a\u6e38\u300d\u4e24\u7ec4',
        '\u6298\u53e0\u6807\u9898\u663e\u793a\u4e24\u7ec4\u6761\u76ee\u6570\u91cf\uff0c\u4e00\u773c\u770b\u51fa\u8fd9\u4e00\u7248\u662f\u81ea\u7814\u4e3a\u4e3b\u8fd8\u662f\u8ddf\u968f\u5b98\u65b9',
      ],
      upstream: const <String>[],
    ),
    (
      version: '2.0.0-yang0.1.5',
      date: '2026-12-02',
      fork: <String>[
        '\u64a4\u9500\u63d2\u4ef6\u94a9\u5b50\u8d85\u65f6\u6539\u52a8\uff0c\u6062\u590d\u5b98\u65b9\u9ed8\u8ba4\u503c\uff0810 \u79d2\u8d85\u65f6\u3001\u4e0a\u9650 60 \u79d2\uff09',
      ],
      upstream: <String>[
        '\u540c\u6b65\u5b98\u65b9 main \u81f3 89a45981f\uff0c\u5171\u5e76\u5165 132 \u4e2a\u63d0\u4ea4\uff08\u4e3b\u4f53\u4e3a\u591a\u8eab\u4efd\u7f51\u5173\u91cd\u6784\uff09',
      ],
    ),
    (
      version: '2.0.0-yang0.1.4',
      date: '2026-12-02',
      fork: <String>[
        '\u4fee\u590d\u6a21\u578b\u4e0b\u8f7d\u88ab CDN \u62d2\u7edd\uff1a\u8bf7\u6c42\u7edf\u4e00\u643a\u5e26 User-Agent\uff0cmodelscope \u4e0d\u518d\u8fd4\u56de 403',
        '\u4e0b\u8f7d\u65ad\u70b9\u7eed\u4f20\uff1a\u670d\u52a1\u5668\u5ffd\u7565 Range \u8fd4\u56de\u6574\u6587\u4ef6\u65f6\u81ea\u52a8\u4ece\u5934\u91cd\u4e0b\uff0c\u4e0d\u518d\u76f4\u63a5\u62a5\u9519',
        '\u6e05\u7406\u8bef\u63d0\u4ea4\u7684 UI \u6d4b\u8bd5\u4ea7\u7269\u76ee\u5f55\uff0c\u4ed3\u5e93\u4e0d\u518d\u8ddf\u8e2a\u8fd0\u884c\u8f93\u51fa',
      ],
      upstream: const <String>[],
    ),
    (
      version: '2.0.0-yang0.1.3',
      date: '2026-12-02',
      fork: <String>[
        '\u79fb\u9664 TTS \u5f00\u7bb1\u8bed\u97f3\u5361\u7247\u4e0e\u4e00\u952e\u5b89\u88c5\u5165\u53e3\uff0c\u6062\u590d\u5b98\u65b9\u8bed\u97f3\u8bbe\u7f6e\u754c\u9762',
        '\u5df2\u914d\u7f6e\u7684 TTS \u4f9b\u5e94\u5546\u4e0e\u5f53\u524d\u9009\u4e2d\u9879\u5b8c\u6574\u4fdd\u7559',
      ],
      upstream: const <String>[],
    ),
    (
      version: '2.0.0-yang0.1.2',
      date: '2026-12-02',
      fork: <String>[
        '\u4fee\u590d summarizeMemory \u4e0e\u6d88\u606f hook \u53c2\u6570\uff0c\u5bf9\u9f50\u5b98\u65b9 per-runtime API',
        '\u4e0a\u4e0b\u6587\u538b\u7f29\u4e0e token \u7528\u91cf\u900f\u4f20\u6309\u5b98\u65b9\u5b9e\u73b0\u91cd\u5efa',
      ],
      upstream: const <String>[],
    ),
    (
      version: '2.0.0-yang0.1.1',
      date: '2026-12-02',
      fork: <String>[
        '\u4fdd\u7559 app.operit* \u5305\u540d\u6821\u9a8c\u4e0e operitApplicationId \u53c2\u6570\u5316',
        '\u7ec8\u7aef rootfs \u53ef\u5728\u914d\u7f6e\u91cc\u6307\u5b9a\u7edd\u5bf9\u8def\u5f84\uff0c\u4e0d\u518d\u88ab\u91cd\u89e3\u538b\u6e05\u6389',
      ],
      upstream: <String>[
        '\u5408\u5e76\u5b98\u65b9\u4e3b\u7ebf 6cb3333e5\uff1aPR605 \u591a\u8eab\u4efd\u9694\u79bb\u7531\u5b98\u65b9\u6b63\u5f0f\u5408\u5165',
        '\u65b0\u589e Root \u7ec8\u7aef\u5b58\u50a8\u52a9\u624b\u3001\u8bbe\u5907\u7a7a\u95f4\u56fe\u4e0e\u81ea\u52a8\u8fde\u63a5\u62d3\u6251',
      ],
    ),
    (
      version: '2.0.0-yang0.1.0',
      date: '2026-12-02',
      fork: <String>[
        '\u4fdd\u7559 app.operit* \u5305\u540d\u6821\u9a8c\u4e0e operitApplicationId \u53c2\u6570\u5316',
      ],
      upstream: <String>[
        '\u5f15\u5165 PR605\uff1a\u8fd0\u884c\u65f6\u72b6\u6001\u6309\u5b9e\u4f8b\u9694\u79bb\uff0c\u4fee\u590d\u8eab\u4efd\u4e32\u6570\u636e\u4e0e\u63d2\u4ef6 hook \u4e92\u76d6',
        '\u5b58\u50a8\u69fd\u4f4d\u6539\u4e3a first-writer-wins\uff0c\u591a\u8eab\u4efd\u4e0d\u518d\u843d\u9519\u5e93',
        '\u8f7d\u8377\u56fe\u6539\u4e3a\u6309\u8eab\u4efd\u5206\u914d\uff0c\u5207\u6362\u8eab\u4efd\u540e\u6570\u636e\u843d\u5230\u72ec\u7acb\u5b58\u50a8',
      ],
    ),
    (
      version: '2.0.0-yang0.0.6',
      date: '2026-12-01',
      fork: <String>[
        '\u4fdd\u7559 app.operit* \u5305\u540d\u524d\u7f00\u6821\u9a8c\uff0cShizuku \u5728 app.operit.yang \u4e0b\u7ee7\u7eed\u53ef\u7528',
      ],
      upstream: <String>[
        '\u8ddf\u968f\u4e0a\u6e38\u5206\u652f\u7b56\u7565\uff1aAlpine rootfs \u4e0d\u518d\u9489\u5c0f\u7248\u672c\uff0c\u81ea\u52a8\u8ddf\u968f\u5206\u652f\u6700\u65b0\u8865\u4e01',
        '\u5408\u5e76\u4e0a\u6e38 cb044f70\uff1a\u5de5\u4f5c\u533a\u8bbe\u7f6e\u540c\u6b65\u3001Windows \u89c6\u9891\u8282\u594f\u4f18\u5316\u3001Android UI \u91c7\u96c6\u7c7b\u578b\u4fee\u6b63',
      ],
    ),
    (
      version: '2.0.0-yang0.0.5',
      date: '2026-12-01',
      fork: <String>[
        '\u66f4\u65b0\u5b89\u88c5\u6539\u4e3a\u9759\u9ed8\u5b8c\u6210\uff1aroot / Shizuku \u901a\u9053\u76f4\u63a5\u88c5\uff0c\u4e0d\u518d\u8df3\u8f6c\u7cfb\u7edf\u5b89\u88c5\u5668',
        '\u9759\u9ed8\u5b89\u88c5\u540e\u81ea\u52a8\u91cd\u542f\u5e94\u7528\uff0c\u65b0\u7248\u672c\u7acb\u5373\u751f\u6548',
        '\u300c\u5b89\u88c5\u5f00\u7bb1\u8bed\u97f3\u300d\u6539\u4e3a\u5e42\u7b49\uff1a\u5df2\u6709\u79bb\u7ebf\u8bed\u97f3\u65f6\u76f4\u63a5\u590d\u7528\u5e76\u8bbe\u4e3a\u5f53\u524d\uff0c\u4e0d\u518d\u62a5 tts voice already exists',
      ],
      upstream: const <String>[],
    ),
    (
      version: '2.0.0-yang0.0.4',
      date: '2026-12-01',
      fork: <String>[
        '\u6b63\u5f0f\u542f\u7528\u4ed3\u5e93\u81ea\u52a8\u53d1\u5e03 Release\uff0c\u5e94\u7528\u5185\u5168\u91cf\u66f4\u65b0\u53ef\u7528',
      ],
      upstream: <String>[
        '\u5e76\u5165\u4e0a\u6e38 16 \u6761\u63d0\u4ea4\uff08148 \u4e2a\u6587\u4ef6\uff09',
        '\u6d4f\u89c8\u5668\u8fdc\u7a0b\u5408\u6210\u5e27\u6309\u89c2\u770b\u65b9\u4fe1\u8d37\u6d41\u5f0f\u4f20\u8f93',
        '\u89e3\u9664\u5bf9\u8bdd\u56fa\u5b9a 100 \u8f6e\u4e0a\u9650',
        '\u4fee\u590d\u8bbe\u7f6e\u9875\u9500\u6bc1\u540e STT \u4f9b\u5e94\u5546\u7f16\u8f91\u4e22\u5931',
        '\u652f\u6301\u5b8c\u6574\u7684 LaTeX \u5b57\u4f53\u4e0e\u5c3a\u5bf8\u6392\u7248',
      ],
    ),
    (
      version: '2.0.0-yang0.0.3',
      date: '2026-12-01',
      fork: <String>[
        '\u4fdd\u7559\u672c\u5730\u4fee\u590d\uff1a\u68c0\u67e5\u66f4\u65b0\u9047\u5230\u975e\u8bed\u4e49\u5316 Release \u6807\u7b7e\u65f6\u8df3\u8fc7\u800c\u4e0d\u4e2d\u65ad',
      ],
      upstream: <String>[
        '\u4e0a\u6e38\u589e\u52a0\u63d2\u4ef6 provider \u914d\u989d\u7a97\u53e3\u3001\u5305 logo \u4e0e\u7b7e\u5230\u94a9\u5b50',
        '\u4e0a\u6e38\u65b0\u589e provider \u8d26\u53f7\u6c60\u4e0e\u7edf\u4e00\u7684\u6a21\u578b\u76ee\u5f55 / ToolPkg \u8bbe\u7f6e',
        '\u7f51\u5173\u63a7\u5236\u7aef\u6309\u8eab\u4efd\u9694\u79bb\u5e76\u6821\u9a8c\u5ba2\u6237\u7aef\u8eab\u4efd',
        '\u684c\u9762\u7aef\u4e0e\u7ed1\u5b9a CLI \u5171\u4eab Core \u8fd0\u884c\u65f6\uff0c\u4fee\u590d macOS \u6253\u5305\u4e0e Apple \u89c6\u9891\u89e3\u7801',
      ],
    ),
    (
      version: '2.0.0-yang0.0.2',
      date: '2026-11-30',
      fork: <String>[
        '\u54c1\u724c\u724c\u53bb\u6389\u6d41\u5149\u52a8\u753b\uff0c\u6539\u4e3a\u9759\u6001\u6e10\u53d8\u8fb9\u6846\uff0c\u73af\u4e0b\u65b9\u7a7a\u767d\u4e00\u5e76\u6d88\u9664',
      ],
      upstream: <String>[
        '\u5e76\u5165\u4e0a\u6e38 2060\uff088 \u6761\u63d0\u4ea4\uff09',
        '\u7ec8\u7aef\u53d1\u884c\u7248\u7ba1\u7406\uff1a\u53ef\u5b89\u88c5/\u5207\u6362\u591a\u5957 Linux \u53d1\u884c\u7248',
        '\u65e0\u9700 Shizuku \u5373\u53ef\u542f\u52a8\u63d0\u6743\u7ec8\u7aef\uff0c\u5e76\u4fee\u590d\u5d4c\u5165\u5f0f shell \u6362\u884c\u7b26',
        'V8 \u6539\u7528\u4f9d\u8d56 release \u7684\u9a8c\u8bc1\u8fc7\u9884\u7f16\u8bd1\u4ea7\u7269\uff0c\u6784\u5efa\u66f4\u5feb',
      ],
    ),
    (
      version: '2.0.0-yang0.0.1',
      date: '2026-11-30',
      fork: <String>[
        '\u65b0\u589e KAIYANG \u54c1\u724c\u6807\u8bc6\u4e0e\u5173\u4e8e\u9875\u91cd\u65b0\u8bbe\u8ba1',
        'OTA \u66f4\u65b0\u6307\u5411\u81ea\u5df1\u7684\u4ed3\u5e93\uff0c\u4e0d\u518d\u63a5\u6536\u5b98\u65b9\u66f4\u65b0',
        '\u4fee\u590d\u5de5\u5177\u53c2\u6570\u9762\u677f\u663e\u793a HTML \u5b9e\u4f53\uff08quot / apos\uff09\u7684\u95ee\u9898',
        '\u7248\u672c\u540e\u7f00\u6539\u4e3a yang0.0.x\uff0c\u4e0e\u5b98\u65b9\u7248\u672c\u533a\u5206',
      ],
      upstream: <String>[
        '\u5e76\u5165\u4e0a\u6e38 26 \u6761\u63d0\u4ea4\uff08\u5de5\u4f5c\u533a\u8bbe\u5907\u754c\u9762 + \u6301\u7eed\u89c6\u9891\u6d41\uff09',
      ],
    ),
  ];

  void _toggle(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  String _summary(int forkCount, int upCount) {
    if (forkCount > 0 && upCount > 0) {
      return '本 fork $forkCount · 官方 $upCount';
    }
    if (forkCount > 0) return '本 fork $forkCount 项';
    if (upCount > 0) return '官方 $upCount 项';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var i = 0; i < _entries.length; i++)
          _buildEntry(i, colorScheme, textTheme),
      ],
    );
  }

  Widget _buildEntry(
    int index,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final entry = _entries[index];
    final open = _expanded.contains(index);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _toggle(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
              child: Row(
                children: <Widget>[
                  Icon(
                    open
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_right_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      entry.version,
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    entry.date,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _summary(entry.fork.length, entry.upstream.length),
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (open) ...<Widget>[
            if (entry.fork.isNotEmpty)
              _bucket(
                label: '\u672c fork \u6539\u52a8',
                items: entry.fork,
                tint: colorScheme.primary,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            if (entry.upstream.isNotEmpty)
              _bucket(
                label: '\u5b98\u65b9\u4e0a\u6e38',
                items: entry.upstream,
                tint: colorScheme.tertiary,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _bucket({
    required String label,
    required List<String> items,
    required Color tint,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 22, top: 2, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: tint,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tint.withValues(alpha: 0.7),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(item, style: textTheme.bodySmall),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
