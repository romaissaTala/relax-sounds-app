// lib/features/settings/presentation/pages/settings_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../../../../core/di/injection_container.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SettingsBloc>()..add(const LoadSettingsEvent()),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: SafeArea(
          child: BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              if (state is SettingsLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is! SettingsLoaded) {
                return const SizedBox.shrink();
              }

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // ── Header ────────────────────────────────
                  Text(
                    'Settings',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Volume ────────────────────────────────
                  _SectionCard(
                    title: '🔊  Default Volume',
                    child: Slider(
                      value: state.volume,
                      onChanged: (v) => context
                          .read<SettingsBloc>()
                          .add(UpdateVolumeEvent(v)),
                      activeColor: AppColors.primary,
                      inactiveColor: AppColors.glassBorder,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Auto-stop ────────────────────────────
                  _SectionCard(
                    title: '⏱  Auto-stop Timer',
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Enable auto-stop',
                              style: GoogleFonts.outfit(
                                  color: AppColors.textSecondary),
                            ),
                            Switch(
                              value: state.autoStopEnabled,
                              onChanged: (v) => context
                                  .read<SettingsBloc>()
                                  .add(ToggleAutoStopEvent(v)),
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                        if (state.autoStopEnabled) ...[
                          const SizedBox(height: 8),
                          // Duration chips
                          Wrap(
                            spacing: 8,
                            children: [15, 30, 45, 60, 90].map((mins) {
                              final selected =
                                  state.autoStopDuration.inMinutes == mins;
                              return GestureDetector(
                                onTap: () => context.read<SettingsBloc>().add(
                                    SetAutoStopDurationEvent(
                                        Duration(minutes: mins))),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 7),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.glass,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.primary
                                          : AppColors.glassBorder,
                                    ),
                                  ),
                                  child: Text(
                                    '$mins min',
                                    style: GoogleFonts.outfit(
                                      fontSize: 13,
                                      color: selected
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Alarm ────────────────────────────────
                  _SectionCard(
                    title: '⏰  Wake-up Alarm',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          state.alarmTime != null
                              ? state.alarmTime!.format(context)
                              : 'Not set',
                          style: GoogleFonts.outfit(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: state.alarmTime ??
                                  const TimeOfDay(hour: 7, minute: 0),
                              builder: (ctx, child) => Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: AppColors.primary,
                                  ),
                                ),
                                child: child!,
                              ),
                            );
                            if (picked != null && context.mounted) {
                              context
                                  .read<SettingsBloc>()
                                  .add(SetAlarmTimeEvent(picked));
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            'Set Time',
                            style: GoogleFonts.outfit(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Repeat Days ───────────────────────────
                  _SectionCard(
                    title: '📅  Repeat Days',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: List.generate(7, (i) {
                        const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                        final isOn = state.repeatDays.contains(i);
                        return GestureDetector(
                          onTap: () {
                            final updated = List<int>.from(state.repeatDays);
                            isOn ? updated.remove(i) : updated.add(i);
                            context.read<SettingsBloc>().add(
                                  ToggleAutoStopEvent(state.autoStopEnabled),
                                );
                            // TODO: add a dedicated ToggleRepeatDayEvent
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isOn ? AppColors.primary : AppColors.glass,
                              border: Border.all(
                                color: isOn
                                    ? AppColors.primary
                                    : AppColors.glassBorder,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                labels[i],
                                style: GoogleFonts.outfit(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isOn
                                      ? Colors.white
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Notifications ─────────────────────────
                  _SectionCard(
                    title: '🔔  Notifications',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sleep reminders',
                          style: GoogleFonts.outfit(
                              color: AppColors.textSecondary),
                        ),
                        Switch(
                          value: state.notificationsEnabled,
                          onChanged: (v) => context
                              .read<SettingsBloc>()
                              .add(ToggleNotificationsEvent(v)),
                          activeColor: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // ── Recording ────────────────────────────
                  _SectionCard(
                    title: '🎙  Sleep Recording',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Record while sleeping',
                              style: GoogleFonts.outfit(
                                  color: AppColors.textSecondary),
                            ),
                            Switch(
                              value: state.recordingEnabled,
                              onChanged: (v) => context
                                  .read<SettingsBloc>()
                                  .add(ToggleRecordingEvent(v)),
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                        if (state.recordingEnabled)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'Microphone will be used to detect snoring and sleep sounds.',
                              style: GoogleFonts.outfit(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

// ── Reusable section card ────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
