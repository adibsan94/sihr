import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:sihr/source/env/env.dart';
import 'package:sihr/source/env/formatTime.dart';
import 'package:sihr/source/model/ModelDataAbsensi/modelDataAbsensi.dart';
import 'package:sihr/source/router/string.dart';
import 'package:sihr/source/service/Absensi/cubit/get_absensi_cubit.dart';
import 'package:sihr/source/service/Absensi/cubit/get_sisa_absen_cubit.dart';
import 'package:sihr/source/service/CheckPermission/cubit/check_permission_cubit.dart';
import 'package:sihr/source/service/pegawai/cubit/get_pegawai_cubit.dart';
import 'package:sihr/source/widget/customDialog.dart';
import 'package:sihr/source/widget/skeleton.dart';

class WidgetCardHome extends StatelessWidget {
  const WidgetCardHome({super.key});

  String _safeFormatTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return "-";
    final trimmed = raw.trim();
    try {
      return formatTime(trimmed);
    } catch (_) {
      return trimmed.length >= 5 ? trimmed.substring(0, 5) : trimmed;
    }
  }

  double _computeShiftProgress(String? startRaw, String? endRaw) {
    if (startRaw == null || endRaw == null || startRaw.isEmpty || endRaw.isEmpty) {
      return 0.0;
    }
    try {
      final now = DateTime.now();
      final sParts = startRaw.split(':');
      final eParts = endRaw.split(':');
      if (sParts.length < 2 || eParts.length < 2) return 0.0;

      final start = DateTime(now.year, now.month, now.day, int.parse(sParts[0]), int.parse(sParts[1]));
      var end = DateTime(now.year, now.month, now.day, int.parse(eParts[0]), int.parse(eParts[1]));
      if (end.isBefore(start)) {
        end = end.add(const Duration(days: 1));
      }
      final total = end.difference(start).inMinutes;
      if (total <= 0) return 0.0;
      final elapsed = now.difference(start).inMinutes;
      return (elapsed / total).clamp(0.0, 1.0);
    } catch (_) {
      return 0.0;
    }
  }

  Future<void> _openAbsensi(BuildContext context) async {
    final granted = await BlocProvider.of<CheckPermissionCubit>(context).checkPermissionGranted(context);
    if (!context.mounted || !granted) return;
    final isLocationEnabled = await Geolocator.isLocationServiceEnabled();
    if (!context.mounted) return;
    if (!isLocationEnabled) {
      MyDialog.dialogInfo(
        context,
        "Lokasi (GPS) tidak aktif. Aktifkan lokasi terlebih dahulu?",
        () {},
        () async {
          await Geolocator.openLocationSettings();
        },
      );
      return;
    }
    Navigator.pushNamed(context, absensiScreen);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetPegawaiCubit, GetPegawaiState>(
      builder: (context, state) {
        if (state is GetPegawaiLoading) {
          return Skeleton.skeleton1(height: 220);
        }
        if (state is GetPegawaiFailed || state is GetPegawaiLoaded == false) {
          return const SizedBox.shrink();
        }
        final pegawai = (state as GetPegawaiLoaded).model;
        final hasJadwal = pegawai?.jadwal != null && pegawai!.jadwal!.isNotEmpty;
        final shift = hasJadwal ? pegawai.jadwal![0].shift : null;
        final jadwalMasuk = _safeFormatTime(shift?.jamMulai);
        final jadwalPulang = _safeFormatTime(shift?.jamSelesai);
        final shiftName = (shift?.namaShift ?? '').trim();
        final shiftProgress = _computeShiftProgress(shift?.jamMulai, shift?.jamSelesai);
        final shiftPercent = (shiftProgress * 100).round();
        final todayFormatted = DateFormat('dd MMM yyyy').format(DateTime.now());

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BlocBuilder<GetAbsensiCubit, GetAbsensiState>(
              builder: (context, absensiState) {
                Datauser? todayRecord;
                if (absensiState is GetAbsensiLoaded) {
                  final list = absensiState.model?.data ?? [];
                  final idPegawai = absensiState.idPegawai;
                  final filtered = list.where((e) => e.idPegawai == idPegawai).toList();
                  if (filtered.isNotEmpty) {
                    todayRecord = filtered.last;
                  }
                }

                final hasClockedIn = todayRecord != null && (todayRecord.waktuMasuk ?? '').trim().isNotEmpty;
                final hasClockedOut = todayRecord != null && (todayRecord.waktuKeluar ?? '').trim().isNotEmpty;
                final jamMasukHariIni = hasClockedIn ? _safeFormatTime(todayRecord.waktuMasuk) : "-";
                final jamKeluarHariIni = hasClockedOut
                    ? _safeFormatTime(todayRecord.waktuKeluar)
                    : (hasClockedIn ? "Belum" : "-");

                late final Color statusDotColor;
                late final String statusLabel;
                if (hasClockedIn && !hasClockedOut) {
                  statusDotColor = synergyEmerald;
                  statusLabel = "SUDAH MASUK";
                } else if (hasClockedIn && hasClockedOut) {
                  statusDotColor = synergyPurple;
                  statusLabel = "SELESAI";
                } else {
                  statusDotColor = synergyAmber;
                  statusLabel = "BELUM ABSEN";
                }

                late final String absenStatusText;
                late final Color absenStatusColor;
                if (!hasClockedIn) {
                  absenStatusText = "Menunggu";
                  absenStatusColor = synergyTextMuted;
                } else if ((todayRecord.terlambat ?? 0) != 0) {
                  absenStatusText = "Terlambat";
                  absenStatusColor = synergyRed;
                } else {
                  absenStatusText = "Tepat Waktu";
                  absenStatusColor = synergyEmerald;
                }

                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [synergyPurpleLight, synergyPurpleLight2],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFC5E6D2)),
                    boxShadow: [
                      BoxShadow(
                        color: synergyPurple.withOpacity(0.10),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: statusDotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  statusLabel,
                                  style: const TextStyle(
                                    fontFamily: 'JakartaSansBold',
                                    fontSize: 10,
                                    letterSpacing: 0.6,
                                    color: synergyTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Flexible(
                            child: Text(
                              hasJadwal
                                  ? "${shiftName.isNotEmpty ? '$shiftName · ' : 'Shift '}$jadwalMasuk–$jadwalPulang"
                                  : "Jadwal Kosong",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'JakartaSansMedium',
                                fontSize: 12,
                                color: synergyTextMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "ABSENSI HARI INI",
                                  style: TextStyle(
                                    fontFamily: 'JakartaSansSemiBold',
                                    fontSize: 10,
                                    letterSpacing: 0.8,
                                    color: synergyTextMuted,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                AutoSizeText(
                                  hasJadwal ? "$jadwalMasuk – $jadwalPulang" : "-",
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontFamily: 'JakartaSansBold',
                                    fontSize: 24,
                                    color: synergyTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          InkWell(
                            onTap: () => _openAbsensi(context),
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(999),
                                boxShadow: [
                                  BoxShadow(
                                    color: synergyPurple.withOpacity(0.12),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: const BoxDecoration(
                                      color: synergyPurple,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.fingerprint, size: 14, color: Colors.white),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    hasClockedIn && !hasClockedOut ? "Check Out" : "Absen",
                                    style: const TextStyle(
                                      fontFamily: 'JakartaSansBold',
                                      fontSize: 12,
                                      color: synergyTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: shiftProgress,
                          minHeight: 6,
                          backgroundColor: const Color(0xFFC5E6D2),
                          valueColor: const AlwaysStoppedAnimation<Color>(synergyPurple),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            hasJadwal ? "$shiftPercent% waktu shift" : "Belum ada jadwal",
                            style: const TextStyle(
                              fontFamily: 'JakartaSansMedium',
                              fontSize: 11,
                              color: synergyTextMuted,
                            ),
                          ),
                          Text(
                            todayFormatted,
                            style: const TextStyle(
                              fontFamily: 'JakartaSansMedium',
                              fontSize: 11,
                              color: synergyTextMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.65),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _HeroMetricItem(
                                label: "JAM MASUK",
                                value: jamMasukHariIni,
                                valueColor: synergyTextPrimary,
                                assetIcon: "assets/images/checkin.png",
                              ),
                            ),
                            Container(width: 1, height: 28, color: const Color(0xFFC5E6D2)),
                            Expanded(
                              child: _HeroMetricItem(
                                label: "JAM KELUAR",
                                value: jamKeluarHariIni,
                                valueColor: synergyTextPrimary,
                                assetIcon: "assets/images/checkout.png",
                              ),
                            ),
                            Container(width: 1, height: 28, color: const Color(0xFFC5E6D2)),
                            Expanded(
                              child: _HeroMetricItem(
                                label: "STATUS",
                                value: absenStatusText,
                                valueColor: absenStatusColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            BlocBuilder<GetSisaAbsenCubit, GetSisaAbsenState>(
              builder: (context, sisaState) {
                if (sisaState is GetSisaAbsenLoading) {
                  return Row(
                    children: [
                      Expanded(child: Skeleton.skeleton1(height: 92)),
                      const SizedBox(width: 10),
                      Expanded(child: Skeleton.skeleton1(height: 92)),
                      const SizedBox(width: 10),
                      Expanded(child: Skeleton.skeleton1(height: 92)),
                    ],
                  );
                }
                if (sisaState is GetSisaAbsenFailed || sisaState is GetSisaAbsenLoaded == false) {
                  return const SizedBox.shrink();
                }
                final sisaData = (sisaState as GetSisaAbsenLoaded).model!.data!;
                final izinCount = sisaData.izin ?? 0;
                final sisaCutiCount = sisaData.sisaCuti ?? 0;
                final kehadiranCount = sisaData.kehadiran ?? 0;
                final totalHari = izinCount + kehadiranCount;
                final attendanceRatio = totalHari > 0 ? (kehadiranCount / totalHari).clamp(0.0, 1.0) : 0.0;
                final attendancePercent = totalHari > 0 ? (attendanceRatio * 100).round() : 0;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.event_note_rounded,
                            iconBg: synergyBlueBg,
                            iconColor: synergyBlue,
                            value: "$izinCount",
                            unit: "Hari",
                            label: "Izin",
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.beach_access_rounded,
                            iconBg: synergyAmberBg,
                            iconColor: synergyAmber,
                            value: "$sisaCutiCount",
                            unit: "Hari",
                            label: "Sisa Cuti",
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _KpiCard(
                            icon: Icons.check_circle_outline_rounded,
                            iconBg: synergyEmeraldBg,
                            iconColor: synergyEmerald,
                            value: "$kehadiranCount",
                            unit: "Hari",
                            label: "Kehadiran",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: synergyBorder),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF111126).withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Tingkat Kehadiran",
                                style: TextStyle(
                                  fontFamily: 'JakartaSansSemiBold',
                                  fontSize: 14,
                                  color: synergyTextPrimary,
                                ),
                              ),
                              Text(
                                "$attendancePercent%",
                                style: const TextStyle(
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 14,
                                  color: synergyPurple,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: attendanceRatio,
                              minHeight: 7,
                              backgroundColor: synergyPurpleLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(synergyPurple),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "$kehadiranCount hadir · $izinCount izin",
                                style: const TextStyle(
                                  fontFamily: 'JakartaSansMedium',
                                  fontSize: 11,
                                  color: synergyTextMuted,
                                ),
                              ),
                              Text(
                                "Sisa cuti $sisaCutiCount hari",
                                style: const TextStyle(
                                  fontFamily: 'JakartaSansMedium',
                                  fontSize: 11,
                                  color: synergyTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _HeroMetricItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final String? assetIcon;

  const _HeroMetricItem({
    required this.label,
    required this.value,
    required this.valueColor,
    this.assetIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (assetIcon != null) ...[
                Image.asset(assetIcon!, height: 13, width: 13, fit: BoxFit.contain),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'JakartaSansSemiBold',
                    fontSize: 9,
                    letterSpacing: 0.6,
                    color: synergyTextMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          AutoSizeText(
            value,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 13,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String unit;
  final String label;

  const _KpiCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.unit,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: synergyBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111126).withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              AutoSizeText(
                value,
                maxLines: 1,
                style: const TextStyle(
                  fontFamily: 'JakartaSansBold',
                  fontSize: 20,
                  color: synergyTextPrimary,
                ),
              ),
              const SizedBox(width: 3),
              Text(
                unit,
                style: const TextStyle(
                  fontFamily: 'JakartaSansMedium',
                  fontSize: 11,
                  color: synergyTextMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          AutoSizeText(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: 'JakartaSansMedium',
              fontSize: 12,
              color: synergyTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}
