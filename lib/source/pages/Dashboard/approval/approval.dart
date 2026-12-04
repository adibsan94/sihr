part of '../../index.dart';

class ApprovalScreen extends StatefulWidget {
  const ApprovalScreen({super.key});

  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetCutiCubit>(context).getCutiKepalaBagian(context);
    BlocProvider.of<GetIzinCubit>(context).getizinKepalaBagian(context);
    BlocProvider.of<GetLemburCubit>(context).getLemburKepalaBagian(context);
  }

  Future<void> _refreshCuti() async {
    BlocProvider.of<GetCutiCubit>(context).getCutiKepalaBagian(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _refreshLembur() async {
    BlocProvider.of<GetLemburCubit>(context).getLemburKepalaBagian(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _refreshIzin() async {
    BlocProvider.of<GetIzinCubit>(context).getizinKepalaBagian(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Widget _buildStatusPill(int status) {
    final Color badgeBg;
    final Color badgeFg;
    final String badgeText;

    if (status == 0) {
      badgeBg = synergyAmberBg;
      badgeFg = synergyAmber;
      badgeText = "Pending";
    } else if (status == 1) {
      badgeBg = synergyEmeraldBg;
      badgeFg = synergyEmerald;
      badgeText = "ACC Kepala";
    } else if (status == 2) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeFg = synergyRed;
      badgeText = "Rejected";
    } else {
      badgeBg = synergyBlueBg;
      badgeFg = synergyBlue;
      badgeText = "ACC HRD";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3.5, backgroundColor: badgeFg),
          const SizedBox(width: 6),
          Text(
            badgeText,
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 11,
              color: badgeFg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int total,
    required int pending,
    required int approved,
    required int rejected,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: synergyPurpleLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: synergyPurpleLight2),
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
                    const CircleAvatar(radius: 4, backgroundColor: synergyEmerald),
                    const SizedBox(width: 6),
                    Text(
                      title,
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
              Text(
                "$total Pengajuan",
                style: const TextStyle(
                  fontFamily: 'JakartaSansSemiBold',
                  fontSize: 12,
                  color: synergyPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ApprovalSummaryItem(label: "PENDING", value: "$pending", color: synergyAmber),
              Container(width: 1, height: 30, color: synergyPurpleLight2),
              _ApprovalSummaryItem(label: "DISETUJUI", value: "$approved", color: synergyEmerald),
              Container(width: 1, height: 30, color: synergyPurpleLight2),
              _ApprovalSummaryItem(label: "DITOLAK", value: "$rejected", color: synergyRed),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String title, IconData icon) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: synergyBorder),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: synergyPurpleLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 28, color: synergyPurple),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'JakartaSansBold',
                  fontSize: 15,
                  color: synergyTextPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Pengajuan yang perlu persetujuan akan tampil di sini",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'JakartaSansMedium',
                  fontSize: 12,
                  color: synergyTextMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState(String msg, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline_rounded, size: 30, color: synergyRed),
            ),
            const SizedBox(height: 12),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'JakartaSansMedium',
                fontSize: 14,
                color: synergyTextMuted,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Coba Lagi", style: TextStyle(fontFamily: 'JakartaSansSemiBold')),
            ),
          ],
        ),
      ),
    );
  }

  Widget cutiView(BuildContext context) {
    return BlocBuilder<GetCutiCubit, GetCutiState>(
      builder: (context, state) {
        if (state is GetCutiLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => SizedBox(height: 140, child: Skeleton.skeleton1()),
          );
        }
        if (state is GetCutiFailed) {
          var data = state.json;
          var statusCode = state.statusCode;
          String msg = statusCode == 403
              ? "This user does not have access."
              : statusCode == 404
                  ? "Data tidak ditemukan"
                  : data['message'].toString();
          return _buildErrorState(msg, _refreshCuti);
        }
        if (state is GetCutiLoaded == false) {
          return const SizedBox.shrink();
        }
        var data = (state as GetCutiLoaded).model;
        final list = data!.data!.where((e) => e.status == 0 || e.status == 1 || e.status == 2 || e.status == 3).toList();
        if (list.isEmpty) {
          return _buildEmptyState("Belum ada approval cuti", Icons.event_available_rounded);
        }

        final pending = list.where((e) => e.status == 0).length;
        final approved = list.where((e) => e.status == 1 || e.status == 3).length;
        final rejected = list.where((e) => e.status == 2).length;

        return RefreshIndicator(
          color: synergyPurple,
          onRefresh: _refreshCuti,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              _buildSummaryCard(
                title: "APPROVAL CUTI",
                total: list.length,
                pending: pending,
                approved: approved,
                rejected: rejected,
              ),
              const SizedBox(height: 16),
              ...list.map((a) {
                final String tglMulai = a.tglMulai != null ? formatDate(a.tglMulai!) : "-";
                final String tglSelesai = a.tglSelesai != null ? formatDate(a.tglSelesai!) : "-";
                final String tglAcc = a.tglAcc != null ? formatDate(a.tglAcc!) : "-";
                final String jenisCuti = a.jenisCuti?.namaCuti ?? "-";
                final String keterangan =
                    (a.keterangan != null && a.keterangan.toString().isNotEmpty && a.keterangan.toString() != "null") ? "${a.keterangan}" : "-";
                final String feedback =
                    (a.feedback != null && a.feedback.toString().isNotEmpty && a.feedback.toString() != "null") ? "${a.feedback}" : "-";

                return _ApprovalCard(
                  icon: Icons.event_available_rounded,
                  title: a.pegawai?.nama ?? "-",
                  subtitle: jenisCuti,
                  statusPill: _buildStatusPill(a.status ?? 0),
                  leftMetricLabel: "TGL MULAI CUTI",
                  leftMetricValue: tglMulai,
                  rightMetricLabel: "TGL SELESAI CUTI",
                  rightMetricValue: tglSelesai,
                  infoLabel: "Keterangan",
                  infoValue: keterangan,
                  tglAcc: tglAcc,
                  feedback: feedback,
                  showDetailButton: a.status == 0,
                  onDetailTap: () {
                    setState(() {
                      idApproval = a.id;
                      namaApproval = a.pegawai!.nama!;
                      tanggalApproval = "$tglMulai - $tglSelesai";
                      keteranganApproval = a.keterangan!;
                      menuApproval = "cuti";
                    });
                    Navigator.pushNamed(context, approvalDetailScreen);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget lemburView(BuildContext context) {
    return BlocBuilder<GetLemburCubit, GetLemburState>(
      builder: (context, state) {
        if (state is GetLemburLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => SizedBox(height: 140, child: Skeleton.skeleton1()),
          );
        }
        if (state is GetLemburFailed) {
          var data = state.json;
          var statusCode = state.statusCode;
          String msg = statusCode == 403
              ? "This user does not have access."
              : statusCode == 404
                  ? "Data tidak ditemukan"
                  : data['message'].toString();
          return _buildErrorState(msg, _refreshLembur);
        }
        if (state is GetLemburLoaded == false) {
          return const SizedBox.shrink();
        }
        var data = (state as GetLemburLoaded).model;
        final list = data!.data!.where((e) => e.status == 0 || e.status == 1 || e.status == 2 || e.status == 3).toList();
        if (list.isEmpty) {
          return _buildEmptyState("Belum ada approval lembur", Icons.access_time_filled_rounded);
        }

        final pending = list.where((e) => e.status == 0).length;
        final approved = list.where((e) => e.status == 1 || e.status == 3).length;
        final rejected = list.where((e) => e.status == 2).length;

        return RefreshIndicator(
          color: synergyPurple,
          onRefresh: _refreshLembur,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              _buildSummaryCard(
                title: "APPROVAL LEMBUR",
                total: list.length,
                pending: pending,
                approved: approved,
                rejected: rejected,
              ),
              const SizedBox(height: 16),
              ...list.map((a) {
                final String tglPengajuan = a.tanggal != null ? formatDate(a.tanggal!) : "-";
                final String tglAcc = a.tglAcc != null ? formatDate(a.tglAcc!) : "-";
                final String jam = "${a.jamMulai ?? '-'} - ${a.jamSelesai ?? '-'}";
                final String totalJam = a.jumlahJam != null ? "${a.jumlahJam} jam" : "-";
                final String keterangan =
                    (a.keterangan != null && a.keterangan.toString().isNotEmpty && a.keterangan.toString() != "null") ? "${a.keterangan}" : "-";
                final String feedback =
                    (a.feedback != null && a.feedback.toString().isNotEmpty && a.feedback.toString() != "null") ? "${a.feedback}" : "-";

                return _ApprovalCard(
                  icon: Icons.access_time_filled_rounded,
                  title: a.pegawai?.nama ?? "-",
                  subtitle: tglPengajuan,
                  statusPill: _buildStatusPill(a.status ?? 0),
                  leftMetricLabel: "JAM LEMBUR",
                  leftMetricValue: jam,
                  rightMetricLabel: "TOTAL JAM",
                  rightMetricValue: totalJam,
                  infoLabel: "Keterangan",
                  infoValue: keterangan,
                  tglAcc: tglAcc,
                  feedback: feedback,
                  showDetailButton: a.status == 0,
                  onDetailTap: () {
                    setState(() {
                      idApproval = a.id;
                      namaApproval = a.pegawai!.nama!;
                      tanggalApproval = tglPengajuan;
                      keteranganApproval = a.keterangan!;
                      menuApproval = "lembur";
                    });
                    Navigator.pushNamed(context, approvalDetailScreen);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget izinView(BuildContext context) {
    return BlocBuilder<GetIzinCubit, GetIzinState>(
      builder: (context, state) {
        if (state is GetIzinLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => SizedBox(height: 140, child: Skeleton.skeleton1()),
          );
        }
        if (state is GetIzinFailed) {
          var data = state.json;
          var statusCode = state.statusCode;
          String msg = statusCode == 403
              ? "This user does not have access."
              : statusCode == 404
                  ? "Data tidak ditemukan"
                  : data['message'].toString();
          return _buildErrorState(msg, _refreshIzin);
        }
        if (state is GetIzinLoaded == false) {
          return const SizedBox.shrink();
        }
        var data = (state as GetIzinLoaded).model!;
        final list = data.data!.where((e) => e.status == 0 || e.status == 1 || e.status == 2 || e.status == 3).toList();
        if (list.isEmpty) {
          return _buildEmptyState("Belum ada approval izin", Icons.event_note_rounded);
        }

        final pending = list.where((e) => e.status == 0).length;
        final approved = list.where((e) => e.status == 1 || e.status == 3).length;
        final rejected = list.where((e) => e.status == 2).length;

        return RefreshIndicator(
          color: synergyPurple,
          onRefresh: _refreshIzin,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              _buildSummaryCard(
                title: "APPROVAL IZIN",
                total: list.length,
                pending: pending,
                approved: approved,
                rejected: rejected,
              ),
              const SizedBox(height: 16),
              ...list.map((a) {
                final String tglPengajuan = a.tanggal != null ? formatDate(a.tanggal!) : "-";
                final String tglAcc = a.tglAcc != null ? formatDate(a.tglAcc!) : "-";
                final String alasan = (a.alasan != null && a.alasan.toString().isNotEmpty && a.alasan.toString() != "null") ? "${a.alasan}" : "-";
                final String keterangan =
                    (a.keterangan != null && a.keterangan.toString().isNotEmpty && a.keterangan.toString() != "null") ? "${a.keterangan}" : "-";
                final String feedback =
                    (a.feedback != null && a.feedback.toString().isNotEmpty && a.feedback.toString() != "null") ? "${a.feedback}" : "-";

                return _ApprovalCard(
                  icon: Icons.event_note_rounded,
                  title: a.pegawai?.nama ?? "-",
                  subtitle: tglPengajuan,
                  statusPill: _buildStatusPill(a.status ?? 0),
                  leftMetricLabel: "TGL PENGAJUAN",
                  leftMetricValue: tglPengajuan,
                  rightMetricLabel: "ALASAN",
                  rightMetricValue: alasan,
                  infoLabel: "Keterangan",
                  infoValue: keterangan,
                  tglAcc: tglAcc,
                  feedback: feedback,
                  showDetailButton: a.status == 0,
                  onDetailTap: () {
                    setState(() {
                      idApproval = a.id;
                      namaApproval = a.pegawai!.nama!;
                      tanggalApproval = tglPengajuan;
                      keteranganApproval = a.keterangan!;
                      menuApproval = "izin";
                    });
                    Navigator.pushNamed(context, approvalDetailScreen);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: synergyBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Approval',
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 18,
              color: synergyTextPrimary,
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                onTap: () {
                  _refreshCuti();
                  _refreshLembur();
                  _refreshIzin();
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: synergyPurpleLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.refresh_rounded, size: 20, color: synergyPurple),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: hijau,
            indicatorWeight: 2.5,
            indicatorSize: TabBarIndicatorSize.tab,
            labelColor: hijau,
            unselectedLabelColor: synergyTextMuted,
            labelStyle: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
            unselectedLabelStyle: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13),
            tabs: [
              Tab(text: "CUTI"),
              Tab(text: "LEMBUR"),
              Tab(text: "IZIN"),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(children: [
            cutiView(context),
            lemburView(context),
            izinView(context),
          ]),
        ),
      ),
    );
  }
}

class _ApprovalSummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ApprovalSummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 20, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 10, letterSpacing: 0.5, color: synergyTextMuted)),
        ],
      ),
    );
  }
}

class _ApprovalCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget statusPill;
  final String leftMetricLabel;
  final String leftMetricValue;
  final String rightMetricLabel;
  final String rightMetricValue;
  final String infoLabel;
  final String infoValue;
  final String tglAcc;
  final String feedback;
  final bool showDetailButton;
  final VoidCallback onDetailTap;

  const _ApprovalCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.statusPill,
    required this.leftMetricLabel,
    required this.leftMetricValue,
    required this.rightMetricLabel,
    required this.rightMetricValue,
    required this.infoLabel,
    required this.infoValue,
    required this.tglAcc,
    required this.feedback,
    required this.showDetailButton,
    required this.onDetailTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: synergyBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111126).withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: synergyPurpleLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 20, color: synergyPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansBold',
                        fontSize: 15,
                        color: synergyTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 12,
                        color: synergyTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              statusPill,
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: synergyBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: synergyBorder),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        leftMetricLabel,
                        style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 10, letterSpacing: 0.4, color: synergyTextMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        leftMetricValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'JakartaSansBold', fontSize: 12, color: synergyTextPrimary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rightMetricLabel,
                        style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 10, letterSpacing: 0.4, color: synergyTextMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        rightMetricValue,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontFamily: 'JakartaSansBold', fontSize: 12, color: synergyPurple),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 86,
                child: Text(
                  infoLabel,
                  style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 12, color: synergyTextMuted),
                ),
              ),
              Expanded(
                child: Text(
                  infoValue,
                  style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: synergyBorder),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TGL ACC",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 10, letterSpacing: 0.5, color: synergyTextMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tglAcc,
                      style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 12, color: synergyTextPrimary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "FEEDBACK",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 10, letterSpacing: 0.5, color: synergyTextMuted),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      feedback,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 12, color: synergyTextPrimary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showDetailButton) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                onPressed: onDetailTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: hijau,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: const Text(
                  "Proses Approval",
                  style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
