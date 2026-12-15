import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/crew_models.dart';
import '../services/device_services.dart';
import '../state/crew_state.dart';
import '../theme/sbd_theme.dart';
import '../screens/modals.dart';

class AppChromeScaffold extends StatelessWidget {
  final Widget body;

  const AppChromeScaffold({super.key, required this.body});

  @override
  Widget build(BuildContext context) {
    final st = CrewStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeStop = st.currentStopOrNull;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _CompactTopBar(state: st, isDark: isDark),
            _HorizontalRouteStrip(state: st, isDark: isDark),
            if (st.errorBanner != null)
              _BannerBar(
                bg: SbdColors.crimsonSoft,
                fg: SbdColors.crimsonDark,
                icon: Icons.error_outline_rounded,
                text: st.errorBanner!,
                actionLabel: 'Dismiss',
                onAction: st.clearError,
              ),
            if (st.viewingTomorrow)
              _BannerBar(
                bg: SbdColors.cobaltSoft,
                fg: SbdColors.cobaltDark,
                icon: Icons.lock_outline_rounded,
                text: 'Viewing Tomorrow\'s Run — Read-Only',
                actionLabel: 'Back to Today',
                onAction: st.toggleTomorrow,
              ),
            if (st.offlineMode || st.pendingSync.isNotEmpty)
              _BannerBar(
                bg: SbdColors.obsidian,
                fg: Colors.white,
                icon: Icons.cloud_off_rounded,
                text: st.pendingSync.isNotEmpty
                    ? '${st.pendingSync.length} update${st.pendingSync.length == 1 ? '' : 's'} queued on phone'
                    : 'Offline mode — updates will sync when back online',
                actionLabel: st.isSyncing
                    ? 'Syncing...'
                    : (st.pendingSync.isNotEmpty ? 'Sync Now' : 'Go Online'),
                onAction: () {
                  if (st.pendingSync.isNotEmpty) {
                    st.flushPendingSync();
                  } else {
                    st.toggleOffline();
                  }
                },
              ),
            if (st.screen == CrewScreen.stopFlow &&
                activeStop != null &&
                activeStop.shouldShowCallOwnerBanner)
              Container(
                width: double.infinity,
                color: SbdColors.goldSoft,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.phone_in_talk_rounded,
                        size: 16, color: SbdColors.goldDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Call Owner — ${(activeStop.placementProgress * 100).round()}% placed',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: SbdColors.goldDark,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        st.recordOwnerCallStatus('Could not reach');
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                'Logged "Couldn\'t reach owner" — Stylist alerted.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: SbdColors.crimsonDark,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'No Answer',
                        style: TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        await DeviceServices.dialPhone(
                            context, activeStop.clientPhone);
                        st.recordOwnerCallStatus('Called');
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: SbdColors.goldDark,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Call',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(child: body),
            _StickyBottomBar(state: st, isDark: isDark),
          ],
        ),
      ),
    );
  }
}

class _CompactTopBar extends StatelessWidget {
  final CrewState state;
  final bool isDark;

  const _CompactTopBar({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? SbdColors.surfaceDark : SbdColors.surfaceLight,
        border: Border(
          bottom: BorderSide(
            color: isDark ? SbdColors.borderDark : SbdColors.borderLight,
          ),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: SbdColors.obsidian,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              state.initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    state.firstName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (state.isTruckLeader) ...[
                  const SizedBox(width: 6),
                  const SbdBadge(
                    text: 'Leader',
                    bg: SbdColors.goldSoft,
                    fg: SbdColors.goldDark,
                    icon: Icons.verified_rounded,
                  ),
                ],
              ],
            ),
          ),
          _TopIconBtn(
            icon: Icons.calendar_today_rounded,
            tooltip: 'Day Overview',
            highlight: state.screen == CrewScreen.dayOverview,
            onTap: () => state.go(CrewScreen.dayOverview),
          ),
          const SizedBox(width: 6),
          _TopIconBtn(
            icon: Icons.assignment_outlined,
            tooltip: 'Job Sheet (U17)',
            highlight: state.screen == CrewScreen.jobSheet,
            onTap: () => state.go(CrewScreen.jobSheet),
          ),
          const SizedBox(width: 6),
          _TopIconBtn(
            icon: Icons.home_rounded,
            tooltip: 'Home',
            highlight: state.screen == CrewScreen.home,
            onTap: () => state.go(CrewScreen.home),
          ),
          const SizedBox(width: 6),
          _TopIconBtn(
            icon: Icons.menu_rounded,
            tooltip: 'More Options',
            onTap: () => showMoreOptionsSheet(context),
          ),
        ],
      ),
    );
  }
}

class _TopIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool highlight;
  final VoidCallback onTap;

  const _TopIconBtn({
    required this.icon,
    required this.tooltip,
    this.highlight = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: highlight
                ? SbdColors.cobaltSoft
                : (isDark ? SbdColors.canvasDark : SbdColors.canvasLight),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: highlight
                  ? SbdColors.cobalt.withOpacity(0.4)
                  : (isDark ? SbdColors.borderDark : SbdColors.borderLight),
            ),
          ),
          child: Icon(
            icon,
            size: 19,
            color: highlight
                ? SbdColors.cobalt
                : (isDark ? Colors.white : SbdColors.obsidian),
          ),
        ),
      ),
    );
  }
}

class _HorizontalRouteStrip extends StatelessWidget {
  final CrewState state;
  final bool isDark;

  const _HorizontalRouteStrip({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final chips = <_RouteChipData>[
      _RouteChipData(
        label: 'Warehouse',
        done: state.leftWarehouse,
        current: state.screen == CrewScreen.loadTruck ||
            state.screen == CrewScreen.checklist1,
        onTap: () => state.go(
          state.allWarehouseLoaded ? CrewScreen.checklist1 : CrewScreen.loadTruck,
        ),
      ),
      if (state.hasPickups)
        _RouteChipData(
          label: state.pickups.length > 1
              ? 'Pickups (${state.pickups.length})'
              : 'Pickup',
          done: state.allPickupsDone,
          current: state.screen == CrewScreen.pickupFlow,
          onTap: () => state.go(CrewScreen.pickupFlow),
        ),
      ...List.generate(state.stops.length, (i) {
        final s = state.stops[i];
        return _RouteChipData(
          label: s.suburb,
          done: s.status == 'Departed',
          current: state.screen == CrewScreen.stopFlow && state.activeStopIndex == i,
          onTap: () {
            state.activeStopIndex = i;
            state.go(CrewScreen.stopFlow);
          },
        );
      }),
      _RouteChipData(
        label: 'Return',
        done: state.shiftEnd != null,
        current: state.screen == CrewScreen.endOfDay,
        onTap: () => state.go(CrewScreen.endOfDay),
      ),
    ];

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: isDark ? SbdColors.surfaceDark : SbdColors.surfaceLight,
        border: Border(
          bottom: BorderSide(
            color: isDark ? SbdColors.borderDark : SbdColors.borderLight,
          ),
        ),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        itemCount: chips.length,
        separatorBuilder: (_, __) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Icon(
            Icons.chevron_right_rounded,
            size: 16,
            color: isDark ? SbdColors.mutedDark : const Color(0xFF94A3B8),
          ),
        ),
        itemBuilder: (context, i) {
          final c = chips[i];
          final bg = c.current
              ? SbdColors.cobalt
              : (c.done
                  ? (isDark
                      ? SbdColors.emeraldDark.withOpacity(0.3)
                      : SbdColors.emeraldSoft)
                  : (isDark ? SbdColors.canvasDark : SbdColors.canvasLight));
          final fg = c.current
              ? Colors.white
              : (c.done
                  ? SbdColors.emerald
                  : (isDark ? SbdColors.mutedDark : SbdColors.mutedLight));

          return InkWell(
            onTap: c.onTap,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: c.current
                      ? SbdColors.cobalt
                      : (c.done
                          ? SbdColors.emerald.withOpacity(0.4)
                          : (isDark
                              ? SbdColors.borderDark
                              : SbdColors.borderLight)),
                ),
              ),
              child: Row(
                children: [
                  if (c.done && !c.current) ...[
                    const Icon(Icons.check_rounded,
                        size: 13, color: SbdColors.emerald),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    c.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: c.current ? FontWeight.w800 : FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RouteChipData {
  final String label;
  final bool done;
  final bool current;
  final VoidCallback onTap;

  _RouteChipData({
    required this.label,
    required this.done,
    required this.current,
    required this.onTap,
  });
}

class _BannerBar extends StatelessWidget {
  final Color bg;
  final Color fg;
  final IconData icon;
  final String text;
  final String actionLabel;
  final VoidCallback onAction;

  const _BannerBar({
    required this.bg,
    required this.fg,
    required this.icon,
    required this.text,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: fg,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              actionLabel,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyBottomBar extends StatelessWidget {
  final CrewState state;
  final bool isDark;

  const _StickyBottomBar({required this.state, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: EdgeInsets.fromLTRB(
            14,
            10,
            14,
            10 + MediaQuery.of(context).padding.bottom,
          ),
          decoration: BoxDecoration(
            color: (isDark ? SbdColors.surfaceDark : SbdColors.surfaceLight)
                .withOpacity(0.92),
            border: Border(
              top: BorderSide(
                color: isDark ? SbdColors.borderDark : SbdColors.borderLight,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      DeviceServices.dialPhone(context, state.officePhone);
                    },
                    icon: const Icon(Icons.phone_outlined, size: 18),
                    label: const Text('Call Office'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: isDark ? Colors.white : SbdColors.obsidian,
                      side: BorderSide(
                        color:
                            isDark ? SbdColors.borderDark : SbdColors.borderLight,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      showReportProblemSheet(context);
                    },
                    icon: const Icon(Icons.warning_amber_rounded, size: 18),
                    label: const Text('Report Issue'),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isDark
                          ? SbdColors.crimsonDark.withOpacity(0.2)
                          : SbdColors.crimsonSoft,
                      foregroundColor: SbdColors.crimson,
                      side: BorderSide(
                        color: SbdColors.crimson.withOpacity(0.4),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
