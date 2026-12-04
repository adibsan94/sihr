part of '../../index.dart';

class LemburScreen extends StatefulWidget {
  const LemburScreen({super.key});

  @override
  State<LemburScreen> createState() => _LemburScreenState();
}

class _LemburScreenState extends State<LemburScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedFilter = -1; // -1: Semua, 0: Pending, 1: Disetujui, 2: Ditolak
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetLemburCubit>(context).getLembur(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
                    return SynergyErrorState(message: msg, onRetry: _refresh);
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

                  final q = _searchQuery.trim().toLowerCase();
                  final filteredList = allLembur.where((e) {
                    if (_selectedFilter == 0 && e.status != 0) return false;
                    if (_selectedFilter == 1 && e.status != 1 && e.status != 3) return false;
                    if (_selectedFilter == 2 && e.status != 2) return false;
                    if (!synergyIsWithinDateRange(e.tanggal, _selectedDateRange)) return false;
                    if (q.isNotEmpty) {
                      final kat = (e.kategori ?? '').toLowerCase();
                      final jenis = (e.jenis ?? '').toLowerCase();
                      final ket = (e.keterangan ?? '').toLowerCase();
                      final fb = (e.feedback ?? '').toLowerCase();
                      return kat.contains(q) || jenis.contains(q) || ket.contains(q) || fb.contains(q);
                    }
                    return true;
                  }).toList();

                  return RefreshIndicator(
                    color: synergyPurple,
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        SynergySummaryCard(
                          title: "RINGKASAN LEMBUR",
                          trailingText: "${allLembur.length} Pengajuan",
                          metrics: [
                            SynergySummaryMetric(label: "PENDING", value: "$pendingCount", color: synergyAmber),
                            SynergySummaryMetric(label: "DISETUJUI", value: "$approvedCount", color: synergyEmerald),
                            SynergySummaryMetric(label: "DITOLAK", value: "$rejectedCount", color: synergyRed),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SynergySearchField(
                                controller: _searchController,
                                hintText: "Cari kategori, jenis, atau keterangan...",
                                onChanged: (val) => setState(() => _searchQuery = val),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SynergyDateRangePill(
                              selectedRange: _selectedDateRange,
                              onChanged: (range) => setState(() => _selectedDateRange = range),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              SynergyFilterPill(
                                label: "Semua (${allLembur.length})",
                                selected: _selectedFilter == -1,
                                onTap: () => setState(() => _selectedFilter = -1),
                              ),
                              const SizedBox(width: 8),
                              SynergyFilterPill(
                                label: "Pending ($pendingCount)",
                                selected: _selectedFilter == 0,
                                onTap: () => setState(() => _selectedFilter = 0),
                              ),
                              const SizedBox(width: 8),
                              SynergyFilterPill(
                                label: "Disetujui ($approvedCount)",
                                selected: _selectedFilter == 1,
                                onTap: () => setState(() => _selectedFilter = 1),
                              ),
                              const SizedBox(width: 8),
                              SynergyFilterPill(
                                label: "Ditolak ($rejectedCount)",
                                selected: _selectedFilter == 2,
                                onTap: () => setState(() => _selectedFilter = 2),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (filteredList.isEmpty)
                          const SynergyEmptyState(
                            icon: Icons.more_time_rounded,
                            title: "Belum ada data lembur",
                            subtitle: "Tap tombol di bawah untuk membuat pengajuan lembur baru",
                          )
                        else
                          ...filteredList.map((a) => _LemburCard(item: a)),
                      ],
                    ),
                  );
                },
              ),
            ),
            SynergyBottomActionBar(
              label: "Ajukan Lembur",
              icon: Icons.add_rounded,
              onPressed: () => Navigator.pushNamed(context, createLemburScreen),
            ),
          ],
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
            color: const Color(0xFF111126).withValues(alpha: 0.04),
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
              SynergyStatusPill.fromApprovalStatus(status),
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
          SynergyInfoRow(label: "Keterangan", value: keterangan),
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
