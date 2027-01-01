import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/app_update_info.dart';
import '../widgets/manual_update_check.dart';
import '../providers/app_update_provider.dart';
import '../providers/developer_options_provider.dart';
import '../providers/package_info_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_toast.dart';

/// 德语版自有仓库与反馈渠道。
///
/// 上游把 FAQ / 反馈 / 条款都指向 echo-loop.top 与飞书文档，德语版用户点进去
/// 会看到原版英语产品的资料，故这里改指向本仓库：FAQ 用 README，反馈用 Issues。
/// 服务条款沿用上游站点（同一产品家族）；隐私政策改为应用内说明德语版处理方式，
/// 并保留进入上游隐私政策的入口。
const _repoUrl = 'https://github.com/jidori0527/Echo-Loop';
const _faqUrl = 'https://github.com/jidori0527/Echo-Loop#readme';
const _feedbackUrl = 'https://github.com/jidori0527/Echo-Loop/issues';

/// Echo Loop 的帮助、版本和应用信息页面。
class AboutEchoLoopScreen extends ConsumerStatefulWidget {
  const AboutEchoLoopScreen({super.key});

  @override
  ConsumerState<AboutEchoLoopScreen> createState() =>
      _AboutEchoLoopScreenState();
}

class _AboutEchoLoopScreenState extends ConsumerState<AboutEchoLoopScreen> {
  int _devTapCount = 0;
  DateTime? _lastDevTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final updateState = ref.watch(appUpdateProvider);
    final isChecking = updateState is AppUpdateChecking;
    final packageInfo = ref.watch(packageInfoProvider);
    final buildNumber = packageInfo.buildNumber;
    final version = int.tryParse(buildNumber) == null
        ? packageInfo.version
        : '${packageInfo.version}+$buildNumber';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutEchoLoop)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
            child: Column(
              children: [
                SvgPicture.asset(
                  'assets/icon/app-icon.svg',
                  width: 96,
                  height: 96,
                ),
                const SizedBox(height: AppSpacing.m),
                Text(
                  'Echo Loop',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ),
          _buildSection(context, l10n.helpAndSupport, [
            ListTile(
              leading: _svgIcon(context, 'assets/icon/help.svg'),
              title: const Text('FAQ'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => launchUrl(
                Uri.parse(_faqUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
            ListTile(
              leading: _svgIcon(context, 'assets/icon/feedback.svg'),
              title: Text(l10n.feedback),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => launchUrl(
                Uri.parse(_feedbackUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
            ListTile(
              leading: _svgIcon(context, 'assets/icon/refresh.svg'),
              title: Text(l10n.checkForUpdate),
              trailing: isChecking
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.chevron_right),
              onTap: isChecking ? null : () => checkForAppUpdate(context, ref),
            ),
          ]),
          const SizedBox(height: AppSpacing.m),
          _buildSection(context, l10n.appInformation, [
            ListTile(
              leading: _svgIcon(
                context,
                'assets/icon/documents.svg',
                preserveColors: true,
              ),
              title: Text(l10n.termsOfService),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  launchUrl(Uri.parse('https://www.echo-loop.top/terms')),
            ),
            ListTile(
              leading: _svgIcon(context, 'assets/icon/lock.svg'),
              title: Text(l10n.privacyPolicy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPrivacyNote(l10n),
            ),
            ListTile(
              leading: const SizedBox(
                width: 32,
                height: 32,
                child: Center(child: FaIcon(FontAwesomeIcons.github, size: 20)),
              ),
              title: Text(l10n.viewSourceCode),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => launchUrl(
                Uri.parse(_repoUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ]),
          const SizedBox(height: AppSpacing.m),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _handleVersionTap(context, l10n),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  kReleaseMode
                      ? 'Version $version'
                      : 'Version $version (Debug)',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.m,
            AppSpacing.s,
            AppSpacing.m,
            AppSpacing.s,
          ),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Card(child: Column(children: _intersperseDividers(children))),
      ],
    );
  }

  List<Widget> _intersperseDividers(List<Widget> children) => [
    for (var i = 0; i < children.length; i++) ...[
      if (i > 0) const Divider(height: 1, indent: 72),
      children[i],
    ],
  ];

  Widget _svgIcon(
    BuildContext context,
    String asset, {
    bool preserveColors = false,
  }) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: 26,
          height: 26,
          colorFilter: preserveColors
              ? null
              : ColorFilter.mode(
                  Theme.of(context).colorScheme.onSurfaceVariant,
                  BlendMode.srcIn,
                ),
        ),
      ),
    );
  }

  void _handleVersionTap(BuildContext context, AppLocalizations l10n) {
    if (ref.read(showDeveloperOptionsProvider)) return;
    final now = DateTime.now();
    if (_lastDevTap != null &&
        now.difference(_lastDevTap!) > const Duration(seconds: 1)) {
      _devTapCount = 0;
    }
    _lastDevTap = now;
    _devTapCount++;
    if (_devTapCount >= 7) {
      _devTapCount = 0;
      ref.read(showDeveloperOptionsProvider.notifier).setEnabled(true);
      showMessageToast(context, l10n.developerOptionsEnabled);
    }
  }

  /// 应用内隐私说明：德语版本地优先的数据处理方式 + 上游隐私政策入口。
  void _showPrivacyNote(AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.privacyPolicy),
        content: SingleChildScrollView(child: Text(l10n.privacyPolicyLocalNote)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.ok),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              launchUrl(
                Uri.parse('https://www.echo-loop.top/privacy'),
                mode: LaunchMode.externalApplication,
              );
            },
            child: Text(l10n.privacyPolicyUpstreamAction),
          ),
        ],
      ),
    );
  }
}
