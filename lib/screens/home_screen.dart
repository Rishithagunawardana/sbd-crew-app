import 'package:flutter/material.dart';
import '../models/crew_models.dart';
import '../state/crew_state.dart';
import '../theme/sbd_theme.dart';
import '../widgets/photo_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = CrewStateScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final action = st.computeNextBigAction();
    final truckLabel = st.truckRego.isNotEmpty
        ? '${st.truckName} (${st.truckRego})'
        : st.truckName;
    final pickupSummary = st.pickups.isEmpty
        ? 'No pickups'
        : '${st.pickups.length} pickup${st.pickups.length == 1 ? '' : 's'}';

    return RefreshIndicator(
      onRefresh: st.loadRunForActiveDate,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          // Shift Clocker (Always visible today — even when no truck run is scheduled)
          if (!st.viewingTomorrow && st.shiftStart == null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? SbdColors.emerald.withOpacity(0.18)
                    : SbdColors.emeraldSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: SbdColors.emerald.withOpacity(0.45),
                  width: 1.4,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.play_circle_fill_rounded,
                      color: SbdColors.emerald, size: 30),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start Day',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Tap when you arrive at 148 Sussex St, Pascoe Vale to sign in.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: st.startShift,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SbdColors.emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Start Day',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ] else if (!st.viewingTomorrow &&
              st.shiftStart != null &&
              st.shiftEnd == null) ...[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? SbdColors.cobaltDark.withOpacity(0.35)
                    : SbdColors.cobaltSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: SbdColors.cobalt.withOpacity(0.45),
                  width: 1.4,
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.access_time_filled_rounded,
                      color: SbdColors.emerald, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shift Active',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Clocked in at ${st.shiftStart}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: st.endShift,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: SbdColors.crimson,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'End Day',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Main Active Shift Hero Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    st.activeDateHeader,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                      color: isDark
                                          ? SbdColors.mutedDark
                                          : SbdColors.mutedLight,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SbdBadge(
                                  text: st.offlineMode ? 'OFFLINE' : 'LIVE CRM',
                                  bg: st.offlineMode
                                      ? SbdColors.goldSoft
                                      : SbdColors.emeraldSoft,
                                  fg: st.offlineMode
                                      ? SbdColors.goldDark
                                      : SbdColors.emeraldDark,
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.local_shipping_outlined,
                                  size: 20,
                                  color: SbdColors.cobalt,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    truckLabel,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${st.stops.length} job${st.stops.length == 1 ? '' : 's'} · $pickupSummary · ${st.crewNames}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark
                                    ? SbdColors.mutedDark
                                    : SbdColors.mutedLight,
                              ),
                            ),
                            if (st.shiftStart != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                st.shiftEnd != null
                                    ? 'Shift: ${st.shiftStart} – ${st.shiftEnd}'
                                    : 'Clocked in at ${st.shiftStart}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: SbdColors.emerald,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SbdProgressRing(
                        progress: st.progressPct,
                        size: 72,
                        color: st.shiftEnd != null
                            ? SbdColors.emerald
                            : SbdColors.cobalt,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // THE ONE BIG BUTTON
                  SbdBigButton(
                    label: st.isLoading ? 'Syncing Run...' : action.label,
                    trailingIcon: st.isLoading ? null : Icons.arrow_forward_rounded,
                    tone: action.isGold
                        ? BigButtonTone.gold
                        : (action.isCobalt
                            ? BigButtonTone.cobalt
                            : BigButtonTone.emerald),
                    onPressed: st.isLoading ? null : action.onTap,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    action.subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? SbdColors.mutedDark : SbdColors.mutedLight,
                    ),
                  ),

                  const SizedBox(height: 18),
                  Divider(
                    color: isDark ? SbdColors.borderDark : SbdColors.borderLight,
                  ),
                  const SizedBox(height: 10),

                  // Task counter + Quick links
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        st.stops.isEmpty
                            ? 'No stops assigned'
                            : (st.allStopsDone
                                ? 'All ${st.stops.length} jobs done'
                                : 'Job ${st.completedJobsCount + 1} of ${st.stops.length}'),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${st.doneTasks} of ${st.totalTasks} tasks done',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? SbdColors.mutedDark
                              : SbdColors.mutedLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _QuickLink(
                        icon: Icons.view_carousel_outlined,
                        label: 'Day Overview',
                        onTap: () => st.go(CrewScreen.dayOverview),
                      ),
                      _QuickLink(
                        icon: Icons.local_shipping_outlined,
                        label: st.activeTruckContents.isNotEmpty
                            ? 'Check Truck (${st.activeTruckContents.length})'
                            : 'Check Truck',
                        onTap: () {
                          st.loadTruckContents();
                          st.go(CrewScreen.checkTruck);
                        },
                      ),
                      _QuickLink(
                        icon: Icons.assignment_outlined,
                        label: 'Job Sheet',
                        onTap: () => st.go(CrewScreen.jobSheet),
                      ),
                      _QuickLink(
                        icon: Icons.event_outlined,
                        label: st.viewingTomorrow
                            ? 'Back to Today'
                            : 'Tomorrow\'s Run',
                        onTap: st.toggleTomorrow,
                      ),
                      _QuickLink(
                        icon: Icons.refresh_rounded,
                        label: 'Refresh',
                        onTap: st.loadRunForActiveDate,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Shift Complete Celebration Card
          if (st.shiftEnd != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark
                    ? SbdColors.emeraldDark.withOpacity(0.35)
                    : SbdColors.emeraldSoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: SbdColors.emerald, width: 1.4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.verified_rounded, color: SbdColors.emerald),
                      SizedBox(width: 8),
                      Text(
                        'Great work today!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: SbdColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Jobs completed: ${st.completedJobsCount} of ${st.stops.length}\n'
                    'Tasks completed: ${st.doneTasks} of ${st.totalTasks} (100%)\n'
                    'Shift hours: ${st.shiftStart ?? '--'} to ${st.shiftEnd}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: SbdColors.emeraldDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Reported Problems Dispatch Queue
          if (st.problems.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.sensors_rounded,
                          size: 16,
                          color: isDark
                              ? SbdColors.mutedDark
                              : SbdColors.mutedLight,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'DISPATCH ISSUE STATUS',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: isDark
                                ? SbdColors.mutedDark
                                : SbdColors.mutedLight,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...st.problems.take(4).map((p) {
                      final seen = p.status == 'Seen by Dispatch' ||
                          p.status == 'Resolved';
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            if (p.photoRef != null && p.photoRef!.isNotEmpty) ...[
                              GestureDetector(
                                onTap: () => showFullScreenPhotoViewer(
                                  context,
                                  source: p.photoRef!,
                                  title: p.type,
                                  subtitle: p.notes,
                                  headers: st.api.authImageHeaders,
                                ),
                                child: SbdSmartImage(
                                  source: p.photoRef,
                                  width: 44,
                                  height: 44,
                                  borderRadius: BorderRadius.circular(10),
                                  headers: st.api.authImageHeaders,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.type,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (p.notes.isNotEmpty)
                                    Text(
                                      p.notes,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? SbdColors.mutedDark
                                            : SbdColors.mutedLight,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            SbdBadge(
                              text: p.status,
                              bg: seen
                                  ? SbdColors.emeraldSoft
                                  : SbdColors.goldSoft,
                              fg: seen
                                  ? SbdColors.emeraldDark
                                  : SbdColors.goldDark,
                              icon: seen
                                  ? Icons.visibility_outlined
                                  : Icons.schedule_rounded,
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickLink({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: SbdColors.cobalt),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: SbdColors.cobalt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
