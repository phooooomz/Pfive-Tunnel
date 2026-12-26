import 'package:dartx/dartx.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/app_info/app_info_provider.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/router/bottom_sheets/bottom_sheets_notifier.dart';
import 'package:hiddify/core/router/go_router/helper/active_breakpoint_notifier.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/home/widget/connection_button.dart';
import 'package:hiddify/features/home/widget/forwarding_card.dart';
import 'package:hiddify/features/home/widget/local_proxy_hint.dart';
import 'package:hiddify/features/home/widget/switch_profile_hint.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/profile/widget/profile_tile.dart';
import 'package:hiddify/features/proxy/active/active_proxy_card.dart';
import 'package:hiddify/features/proxy/active/active_proxy_delay_indicator.dart';
import 'package:hiddify/gen/assets.gen.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final t = ref.watch(translationsProvider).requireValue;
    final activeProfile = ref.watch(activeProfileProvider);

    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        titleSpacing: 16,
        title: const HomeTitle(),
        actions: [
          if (ref.watch(serviceRunningProvider) && (ref.watch(isMobileBreakpointProvider) ?? true))
            _HeaderIconButton(
              tooltip: t.pages.connections.title,
              icon: Icons.swap_vert_rounded,
              onPressed: () => context.goNamed('connections'),
            ),
          const Gap(4),
          _HeaderIconButton(
            tooltip: t.pages.leakTest.title,
            icon: Icons.water_drop_outlined,
            onPressed: () => context.goNamed('leakTest'),
          ),
          const Gap(4),
          Semantics(
            key: const ValueKey("profile_add_button"),
            label: t.pages.profiles.add,
            child: _HeaderIconButton(
              tooltip: t.pages.profiles.add,
              icon: Icons.add_rounded,
              accent: true,
              onPressed: () => ref.read(bottomSheetsNotifierProvider.notifier).showAddProfile(),
            ),
          ),
          const Gap(12),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: isDark
                    ? RadialGradient(
                        center: const Alignment(0, -0.18),
                        radius: 0.92,
                        colors: [
                          theme.colorScheme.primary.withValues(alpha: 0.14),
                          const Color(0xFF0B1426).withValues(alpha: 0.55),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.48, 1],
                      )
                    : RadialGradient(
                        center: const Alignment(0, -0.18),
                        radius: 1.05,
                        colors: [
                          theme.colorScheme.primary.withValues(alpha: 0.12),
                          Colors.white.withValues(alpha: 0.4),
                          Colors.transparent,
                        ],
                        stops: const [0, 0.5, 1],
                      ),
                image: DecorationImage(
                  image: const AssetImage('assets/images/world_map.png'),
                  fit: BoxFit.cover,
                  opacity: isDark ? 0.08 : 0.06,
                  colorFilter: isDark
                      ? ColorFilter.mode(theme.colorScheme.primary.withValues(alpha: 0.35), BlendMode.srcIn)
                      : ColorFilter.mode(Colors.blueGrey.withValues(alpha: 0.8), BlendMode.srcATop),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
                      child: CustomScrollView(
                        physics: const ClampingScrollPhysics(),
                        slivers: [
                          MultiSliver(
                            children: [
                              switch (activeProfile) {
                                AsyncData(value: final profile?) => Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: ProfileTile(
                                    profile: profile,
                                    isMain: true,
                                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  ),
                                ),
                                _ => const SizedBox(height: 8),
                              },
                              const SliverToBoxAdapter(child: SwitchProfileHint()),
                              const SliverToBoxAdapter(child: ForwardingCard()),
                              const SliverFillRemaining(
                                hasScrollBody: false,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          ConnectionButton(),
                                          Gap(8),
                                          ActiveProxyDelayIndicator(),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 16),
                                      child: ActiveProxyFooter(),
                                    ),
                                    Gap(48),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (ref.watch(hasAnyProfileProvider).value ?? false)
                  Positioned(
                    right: 0,
                    left: 0,
                    bottom: 8,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Flexible(child: LocalProxyHint()),
                        Material(
                          color: isDark
                              ? theme.colorScheme.surfaceContainer.withValues(alpha: 0.94)
                              : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => ref.read(bottomSheetsNotifierProvider.notifier).showQuickSettings(),
                            child: Container(
                              height: 36,
                              padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.35 : 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.tune_rounded, size: 15, color: theme.colorScheme.primary),
                                  const Gap(6),
                                  Text(
                                    t.pages.home.quickSettings,
                                    style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const Gap(2),
                                  Icon(Icons.keyboard_arrow_up_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.accent = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bg = accent
        ? theme.colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.14)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.45 : 0.7);
    final borderColor = accent
        ? theme.colorScheme.primary.withValues(alpha: 0.45)
        : theme.colorScheme.outlineVariant.withValues(alpha: 0.5);

    return Material(
      color: bg,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Tooltip(
          message: tooltip ?? '',
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: borderColor),
            ),
            child: Icon(
              icon,
              size: 20,
              color: accent ? theme.colorScheme.primary : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// The pfive brand mark, app name, and version pill at the top of the home page.
class HomeTitle extends ConsumerWidget {
  const HomeTitle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final t = ref.watch(translationsProvider).requireValue;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.28),
                const Color(0xFF10B981).withValues(alpha: 0.18),
              ],
            ),
            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.4)),
          ),
          child: Assets.images.logo.svg(width: 20, height: 20),
        ),
        const Gap(10),
        Text(
          t.common.appTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
          ),
        ),
        const Gap(8),
        const AppVersionLabel(),
      ],
    );
  }
}

class AppVersionLabel extends HookConsumerWidget {
  const AppVersionLabel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider).requireValue;
    final theme = Theme.of(context);

    final version = ref.watch(appInfoProvider).requireValue.presentVersion;
    if (version.isBlank) return const SizedBox();

    return Semantics(
      label: t.common.version,
      button: false,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.28)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          version,
          textDirection: TextDirection.ltr,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
