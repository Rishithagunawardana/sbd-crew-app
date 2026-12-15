import 'package:flutter/material.dart';
import '../models/crew_models.dart';
import '../services/device_services.dart';
import '../state/crew_state.dart';
import '../theme/sbd_theme.dart';
import '../widgets/photo_widgets.dart';

/// SCREEN 13: MORE OPTIONS BOTTOM SHEET
void showMoreOptionsSheet(BuildContext context) {
  final st = CrewStateScope.of(context);
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'More Options',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  SbdBadge(
                    text: st.offlineMode ? 'OFFLINE' : 'LIVE API',
                    bg: st.offlineMode
                        ? SbdColors.goldSoft
                        : SbdColors.emeraldSoft,
                    fg: st.offlineMode
                        ? SbdColors.goldDark
                        : SbdColors.emeraldDark,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Server: ${st.api.baseUrl}',
                style: const TextStyle(
                  fontSize: 12,
                  color: SbdColors.mutedLight,
                ),
              ),
              const SizedBox(height: 10),
              _SheetTile(
                icon: Icons.sync_rounded,
                title: st.pendingSync.isNotEmpty
                    ? 'Sync ${st.pendingSync.length} Queued Updates'
                    : 'Refresh Runs from CRM',
                onTap: () {
                  Navigator.pop(ctx);
                  if (st.pendingSync.isNotEmpty) {
                    st.flushPendingSync();
                  } else {
                    st.loadRunForActiveDate();
                  }
                },
              ),
              _SheetTile(
                icon: Icons.local_shipping_outlined,
                title: st.activeTruckContents.isNotEmpty
                    ? 'Check the Truck (${st.activeTruckContents.length} on board)'
                    : 'Check the Truck',
                onTap: () {
                  Navigator.pop(ctx);
                  st.loadTruckContents();
                  st.go(CrewScreen.checkTruck);
                },
              ),
              _SheetTile(
                icon: Icons.assignment_outlined,
                title: 'Read-Only Job Sheet',
                onTap: () {
                  Navigator.pop(ctx);
                  st.go(CrewScreen.jobSheet);
                },
              ),
              _SheetTile(
                icon: Icons.calendar_month_outlined,
                title: st.viewingTomorrow
                    ? 'Back to Today\'s Run'
                    : 'Tomorrow\'s Run (Read-Only)',
                onTap: () {
                  Navigator.pop(ctx);
                  st.toggleTomorrow();
                },
              ),
              _SheetTile(
                icon: Icons.verified_outlined,
                title: st.isTruckLeader
                    ? 'Step Down as Truck Leader'
                    : 'Take Over as Truck Leader',
                onTap: () {
                  Navigator.pop(ctx);
                  if (st.isTruckLeader) {
                    st.toggleTruckLeader();
                  } else {
                    _showLeaderTakeoverSheet(context, st);
                  }
                },
              ),
              _SheetTile(
                icon: st.darkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                title: st.darkMode
                    ? 'Switch to Sunlight Light Mode'
                    : 'Switch to Night Dark Mode',
                onTap: () {
                  Navigator.pop(ctx);
                  st.toggleTheme();
                },
              ),
              _SheetTile(
                icon: Icons.cloud_off_outlined,
                title: st.offlineMode
                    ? 'Go Back Online & Sync'
                    : 'Work Offline (Queue Changes)',
                onTap: () {
                  Navigator.pop(ctx);
                  st.toggleOffline();
                },
              ),
              _SheetTile(
                icon: Icons.flag_outlined,
                title: 'Jump to End of Day',
                onTap: () {
                  Navigator.pop(ctx);
                  st.go(CrewScreen.endOfDay);
                },
              ),
              const Divider(),
              _SheetTile(
                icon: Icons.logout_rounded,
                title: 'Sign Out',
                color: SbdColors.crimson,
                onTap: () {
                  Navigator.pop(ctx);
                  st.signOut();
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color? color;
  final VoidCallback onTap;

  const _SheetTile({
    required this.icon,
    required this.title,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 15,
          color: color,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onTap: onTap,
    );
  }
}

/// SCREEN 14A: REPORT AN ISSUE BOTTOM SHEET (Selectable Pill Tags + Real Photo)
void showReportProblemSheet(BuildContext context) {
  final st = CrewStateScope.of(context);
  final types = [
    'Tight fit',
    "Didn't fit",
    "Can't find it",
    'Damaged',
    "Can't get in at property",
    'Vehicle Issue',
    'Injury / Near Miss',
    'Finished Early',
  ];
  String selected = types.first;
  final notesCtrl = TextEditingController();
  PickedPhoto? attachedPhoto;

  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              20 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: SbdColors.crimson),
                    SizedBox(width: 8),
                    Text(
                      'Report an Issue',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: SbdColors.crimson,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: types.map((t) {
                    final active = selected == t;
                    return ChoiceChip(
                      label: Text(t),
                      selected: active,
                      selectedColor: SbdColors.crimson,
                      labelStyle: TextStyle(
                        color: active ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                      onSelected: (_) => setModalState(() => selected = t),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    hintText: 'Add a short note for Stylist & Dispatch...',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await DeviceServices.captureOrPickPhoto(
                      ctx,
                      title: 'Attach Issue Photo',
                    );
                    if (picked != null) {
                      setModalState(() => attachedPhoto = picked);
                    }
                  },
                  icon: Icon(
                    attachedPhoto != null
                        ? Icons.check_circle_rounded
                        : Icons.add_a_photo_outlined,
                    size: 18,
                    color: attachedPhoto != null ? SbdColors.emerald : null,
                  ),
                  label: Text(
                    attachedPhoto != null
                        ? 'Photo Attached (Tap to Retake)'
                        : 'Attach Photo (Optional)',
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                if (attachedPhoto != null) ...[
                  const SizedBox(height: 10),
                  SbdSmartImage(
                    source: attachedPhoto!.localPath,
                    width: double.infinity,
                    height: 120,
                    borderRadius: BorderRadius.circular(12),
                  ),
                ],
                const SizedBox(height: 14),
                SbdBigButton(
                  label: 'Send to Dispatch',
                  icon: Icons.send_rounded,
                  tone: BigButtonTone.crimson,
                  onPressed: () {
                    st.submitProblem(
                      selected,
                      notesCtrl.text.trim(),
                      photo: attachedPhoto,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Issue sent to Dispatch.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// SCREEN 14B: PROPERTY DAMAGE LOG MODAL (Real Camera Capture + Backend Sync)
void showDamageLogModal(BuildContext context) {
  final st = CrewStateScope.of(context);
  final roomCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  String damageType = 'Pre-existing';
  PickedPhoto? capturedPhoto;

  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              0,
              20,
              20 + MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Log Property Damage',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Pre-existing'),
                      selected: damageType == 'Pre-existing',
                      selectedColor: SbdColors.cobalt,
                      labelStyle: TextStyle(
                        color:
                            damageType == 'Pre-existing' ? Colors.white : null,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) =>
                          setModalState(() => damageType = 'Pre-existing'),
                    ),
                    ChoiceChip(
                      label: const Text('Caused during our job'),
                      selected: damageType == 'Caused during our job',
                      selectedColor: SbdColors.crimson,
                      labelStyle: TextStyle(
                        color: damageType == 'Caused during our job'
                            ? Colors.white
                            : null,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) => setModalState(
                          () => damageType = 'Caused during our job'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roomCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Area / Room *',
                    hintText: 'e.g. Hallway wall near entrance',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    hintText: 'Describe the mark, scuff, or dent...',
                  ),
                ),
                const SizedBox(height: 12),
                SbdCheckRow(
                  title: 'Damage Photo (Required)',
                  subtitle: capturedPhoto != null
                      ? 'Photo captured — tap to retake'
                      : 'Tap to capture real photo',
                  checked: capturedPhoto != null,
                  leadingIcon: Icons.camera_alt_outlined,
                  trailingIcon: Icons.camera_alt_rounded,
                  onTap: () async {
                    final picked = await DeviceServices.captureOrPickPhoto(
                      ctx,
                      title: 'Capture Damage Photo',
                    );
                    if (picked != null) {
                      setModalState(() => capturedPhoto = picked);
                    }
                  },
                ),
                if (capturedPhoto != null) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SbdSmartImage(
                      source: capturedPhoto!.localPath,
                      width: double.infinity,
                      height: 140,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ],
                SbdBigButton(
                  label: 'Save Damage Log',
                  tone: damageType == 'Caused during our job'
                      ? BigButtonTone.crimson
                      : BigButtonTone.cobalt,
                  onPressed: capturedPhoto != null
                      ? () {
                          st.addDamageLog(
                            damageType: damageType,
                            room: roomCtrl.text.trim().isEmpty
                                ? 'General'
                                : roomCtrl.text.trim(),
                            desc: descCtrl.text.trim().isEmpty
                                ? 'Marked during walkthrough'
                                : descCtrl.text.trim(),
                            photo: capturedPhoto!,
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Property damage logged with photo.'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      : null,
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// U18: 1-tap Backup / Crew Takeover as Truck Leader for today
void _showLeaderTakeoverSheet(BuildContext context, CrewState st) {
  const reasons = [
    'Not here',
    'Phone not working',
    'Swapped driver / role',
    'Other',
  ];
  String selected = reasons.first;

  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Take Over as Truck Leader',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Office will be notified that you are leading this truck for today.',
                style: TextStyle(fontSize: 13, color: SbdColors.mutedLight),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: reasons.map((r) {
                  final active = selected == r;
                  return ChoiceChip(
                    label: Text(r),
                    selected: active,
                    selectedColor: SbdColors.gold,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : null,
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => setModalState(() => selected = r),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SbdBigButton(
                label: 'Confirm Truck Leader Takeover',
                icon: Icons.verified_rounded,
                tone: BigButtonTone.gold,
                onPressed: () {
                  Navigator.pop(ctx);
                  st.toggleTruckLeader(reason: selected);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('You are now Truck Leader today — Office notified'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

