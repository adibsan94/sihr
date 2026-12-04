part of '../../index.dart';

class LemburScreen extends StatefulWidget {
  const LemburScreen({super.key});

  @override
  State<LemburScreen> createState() => _LemburScreenState();
}

class _LemburScreenState extends State<LemburScreen> {
  int _selectedFilter = -1; // -1: Semua, 0: Pending, 1: Disetujui, 2: Ditolak

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetLemburCubit>(context).getLembur(context);
  }

  Future<void> _refresh() async {
    BlocProvider.of<GetLemburCubit>(context).getLembur(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: synergyBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          "Data Lembur",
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
              onTap: _refresh,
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
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: BlocBuilder<GetLemburCubit, GetLemburState>(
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
                              onPressed: _refresh,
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
                  if (state is GetLemburLoaded == false) {
                    return const SizedBox.shrink();
                  }

                  var data = (state as GetLemburLoaded).model;
                  var idPegawai = (state).idPegawai;
                  final allLembur = data!.data!
                      .where((e) => e.idPegawai == idPegawai && (e.status == 0 || e.status == 1 || e.status == 2 || e.status == 3))
                      .toList();

                  final pendingCount = allLembur.where((e) => e.status == 0).length;
                  final approvedCount = allLembur.where((e) => e.status == 1 || e.status == 3).length;
                  final rejectedCount = allLembur.where((e) => e.status == 2).length;

                  final filteredList = allLembur.where((e) {
                    if (_selectedFilter == 0) return e.status == 0;
                    if (_selectedFilter == 1) return e.status == 1 || e.status == 3;
                    if (_selectedFilter == 2) return e.status == 2;
                    return true;
                  }).toList();

                  return RefreshIndicator(
                    color: synergyPurple,
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        Container(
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
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(radius: 4, backgroundColor: synergyEmerald),
                                        SizedBox(width: 6),
                                        Text(
                                          "RINGKASAN LEMBUR",
                                          style: TextStyle(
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
                                    "${allLembur.length} Pengajuan",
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
                                  _LemburSummaryItem(
                                    label: "PENDING",
                                    value: "$pendingCount",
                                    color: synergyAmber,
                                  ),
                                  Container(width: 1, height: 30, color: synergyPurpleLight2),
                                  _LemburSummaryItem(
                                    label: "DISETUJUI",
                                    value: "$approvedCount",
                                    color: synergyEmerald,
                                  ),
                                  Container(width: 1, height: 30, color: synergyPurpleLight2),
                                  _LemburSummaryItem(
                                    label: "DITOLAK",
                                    value: "$rejectedCount",
                                    color: synergyRed,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _LemburFilterPill(
                                label: "Semua (${allLembur.length})",
                                selected: _selectedFilter == -1,
                                onTap: () => setState(() => _selectedFilter = -1),
                              ),
                              const SizedBox(width: 8),
                              _LemburFilterPill(
                                label: "Pending ($pendingCount)",
                                selected: _selectedFilter == 0,
                                onTap: () => setState(() => _selectedFilter = 0),
                              ),
                              const SizedBox(width: 8),
                              _LemburFilterPill(
                                label: "Disetujui ($approvedCount)",
                                selected: _selectedFilter == 1,
                                onTap: () => setState(() => _selectedFilter = 1),
                              ),
                              const SizedBox(width: 8),
                              _LemburFilterPill(
                                label: "Ditolak ($rejectedCount)",
                                selected: _selectedFilter == 2,
                                onTap: () => setState(() => _selectedFilter = 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (filteredList.isEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: synergyBorder),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: const BoxDecoration(
                                    color: synergyPurpleLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.more_time_rounded, size: 28, color: synergyPurple),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  "Belum ada data lembur",
                                  style: TextStyle(
                                    fontFamily: 'JakartaSansBold',
                                    fontSize: 15,
                                    color: synergyTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Tap tombol di bawah untuk membuat pengajuan lembur baru",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: 'JakartaSansMedium',
                                    fontSize: 12,
                                    color: synergyTextMuted,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...filteredList.map((a) => _LemburCard(item: a)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: synergyBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, createLemburScreen),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hijau,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 22),
                  label: const Text(
                    "Ajukan Lembur",
                    style: TextStyle(
                      fontFamily: 'JakartaSansBold',
                      fontSize: 15,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LemburSummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _LemburSummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'JakartaSansBold',
              fontSize: 20,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'JakartaSansSemiBold',
              fontSize: 10,
              letterSpacing: 0.5,
              color: synergyTextMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _LemburFilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LemburFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? hijau : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? hijau : synergyBorder),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: selected ? 'JakartaSansBold' : 'JakartaSansMedium',
            fontSize: 12,
            color: selected ? Colors.white : synergyTextMuted,
          ),
        ),
      ),
    );
  }
}

class _LemburCard extends StatelessWidget {
  final dynamic item;

  const _LemburCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final int status = item.status ?? 0;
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

    final String tglPengajuan = item.tanggal != null ? formatDate(item.tanggal!) : "-";
    final String tglAcc = item.tglAcc != null ? formatDate(item.tglAcc!) : "-";
    final String kategori = item.kategori ?? "-";
    final String jenis = item.jenis ?? "-";
    final String jamMulai = item.jamMulai ?? "-";
    final String jamSelesai = item.jamSelesai ?? "-";
    final String totalJam = item.jumlahJam != null ? "${item.jumlahJam} jam" : "-";
    final String jamAcc = item.jumlahJamAcc != null ? "${item.jumlahJamAcc}" : "-";
    final String keterangan =
        (item.keterangan != null && item.keterangan.toString().isNotEmpty && item.keterangan.toString() != "null") ? "${item.keterangan}" : "-";
    final String feedback =
        (item.feedback != null && item.feedback.toString().isNotEmpty && item.feedback.toString() != "null") ? "${item.feedback}" : "-";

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
                child: const Icon(Icons.access_time_filled_rounded, size: 20, color: synergyPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "$kategori • $jenis",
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
                      tglPengajuan,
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
              Container(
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
              ),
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
                      const Text(
                        "JAM LEMBUR",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "$jamMulai - $jamSelesai",
                        style: const TextStyle(
                          fontFamily: 'JakartaSansBold',
                          fontSize: 12,
                          color: synergyTextPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TOTAL JAM",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        totalJam,
                        style: const TextStyle(
                          fontFamily: 'JakartaSansBold',
                          fontSize: 12,
                          color: synergyPurple,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "JAM ACC",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        jamAcc,
                        style: const TextStyle(
                          fontFamily: 'JakartaSansBold',
                          fontSize: 12,
                          color: synergyEmerald,
                        ),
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
              const SizedBox(
                width: 86,
                child: Text(
                  "Keterangan",
                  style: TextStyle(
                    fontFamily: 'JakartaSansMedium',
                    fontSize: 12,
                    color: synergyTextMuted,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  keterangan,
                  style: const TextStyle(
                    fontFamily: 'JakartaSansSemiBold',
                    fontSize: 13,
                    color: synergyTextPrimary,
                  ),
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
                      style: TextStyle(
                        fontFamily: 'JakartaSansSemiBold',
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: synergyTextMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tglAcc,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansSemiBold',
                        fontSize: 12,
                        color: synergyTextPrimary,
                      ),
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
                      style: TextStyle(
                        fontFamily: 'JakartaSansSemiBold',
                        fontSize: 10,
                        letterSpacing: 0.5,
                        color: synergyTextMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      feedback,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 12,
                        color: synergyTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
