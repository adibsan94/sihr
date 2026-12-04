part of '../../index.dart';

class PelatihanScreen extends StatefulWidget {
  const PelatihanScreen({super.key});

  @override
  State<PelatihanScreen> createState() => _PelatihanScreenState();
}

class _PelatihanScreenState extends State<PelatihanScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;

  @override
  void initState() {
    super.initState();
    BlocProvider.of<PelatihanCubit>(context).getPelatihan(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    BlocProvider.of<PelatihanCubit>(context).getPelatihan(context);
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
          "Pelatihan",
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
        child: BlocBuilder<PelatihanCubit, PelatihanState>(
          builder: (context, state) {
            if (state is PelatihanLoading) {
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: 3,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, __) => SizedBox(height: 160, child: Skeleton.skeleton1()),
              );
            }
            if (state is PelatihanFailed) {
              return SynergyErrorState(
                message: "This user does not have access.",
                onRetry: _refresh,
              );
            }
            if (state is PelatihanLoaded == false) {
              return const SizedBox.shrink();
            }

            var data = (state as PelatihanLoaded).modelPelatihan;
            var idPegawai = (state).idPegawai;
            final list = data!.dataPelatihan!.where((e) => e.idPegawai == idPegawai && e.pelatihan != null).toList();

            if (list.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: SynergyEmptyState(
                    icon: Icons.school_rounded,
                    title: "Belum ada data pelatihan",
                    subtitle: "Daftar pelatihan yang Anda ikuti akan tampil di sini",
                  ),
                ),
              );
            }

            final mengikutiCount = list.where((e) => e.status == "Mengikuti").length;
            final lainnyaCount = list.length - mengikutiCount;
            final q = _searchQuery.trim().toLowerCase();
            final filteredList = list.where((e) {
              if (!synergyIsWithinDateRange(e.pelatihan?.tanggalMulai, _selectedDateRange)) return false;
              if (q.isNotEmpty) {
                final nama = (e.pelatihan?.namaPelatihan ?? '').toLowerCase();
                final penyelenggara = (e.pelatihan?.penyelenggara ?? '').toLowerCase();
                final tempat = (e.pelatihan?.tempat ?? '').toLowerCase();
                return nama.contains(q) || penyelenggara.contains(q) || tempat.contains(q);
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
                    title: "RINGKASAN PELATIHAN",
                    trailingText: "${list.length} Pelatihan",
                    metrics: [
                      SynergySummaryMetric(label: "TOTAL", value: "${list.length}", color: synergyPurple),
                      SynergySummaryMetric(label: "MENGIKUTI", value: "$mengikutiCount", color: synergyEmerald),
                      SynergySummaryMetric(label: "LAINNYA", value: "$lainnyaCount", color: synergyBlue),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SynergySearchField(
                          controller: _searchController,
                          hintText: "Cari nama, tempat, atau penyelenggara...",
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
                  const SizedBox(height: 16),
                  if (filteredList.isEmpty)
                    const SynergyEmptyState(
                      icon: Icons.search_off_rounded,
                      title: "Pelatihan tidak ditemukan",
                      subtitle: "Coba gunakan kata kunci pencarian yang lain",
                    )
                  else
                    ...filteredList.map(
                    (a) => _PelatihanCard(
                      item: a,
                      onCheckIn: () {
                        setState(() {
                          id_pelatihan = a.idPelatihan;
                          id_partisipasi = a.id;
                        });
                        Navigator.pushNamed(context, addPartisipasiScreen);
                      },
                      onResume: () {
                        setState(() {
                          id_pelatihan = a.idPelatihan;
                          id_partisipasi = a.id;
                          valueResume = a.resume ?? "";
                        });
                        Navigator.pushNamed(context, addResumePelatihanScreen);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _PelatihanCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onCheckIn;
  final VoidCallback onResume;

  const _PelatihanCard({
    required this.item,
    required this.onCheckIn,
    required this.onResume,
  });

  @override
  Widget build(BuildContext context) {
    final p = item.pelatihan!;
    final String status = item.status ?? "-";
    final bool isMengikuti = status == "Mengikuti";
    final bool isInternal = (p.tipe ?? "").toLowerCase().contains('internal');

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
                child: const Icon(Icons.school_rounded, size: 20, color: synergyPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.namaPelatihan ?? "-",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansBold',
                        fontSize: 15,
                        color: synergyTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.jenispelatihan?.namaJenis ?? "-",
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
                  color: isMengikuti ? synergyEmeraldBg : synergyBlueBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 3.5,
                      backgroundColor: isMengikuti ? synergyEmerald : synergyBlue,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      status,
                      style: TextStyle(
                        fontFamily: 'JakartaSansBold',
                        fontSize: 11,
                        color: isMengikuti ? synergyEmerald : synergyBlue,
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
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "JADWAL",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${formatDate2(p.tanggalMulai!)} - ${formatDate2(p.tanggalSelesai!)}",
                        style: const TextStyle(
                          fontFamily: 'JakartaSansBold',
                          fontSize: 11.5,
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
                        "JAM",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${p.jumlahJam ?? '-'}",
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
                        "SKP",
                        style: TextStyle(
                          fontFamily: 'JakartaSansSemiBold',
                          fontSize: 10,
                          letterSpacing: 0.4,
                          color: synergyTextMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "${p.jumlahSkp ?? '-'}",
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
          SynergyInfoRow(label: "Peserta", value: item.pegawai?.nama ?? "-", labelWidth: 96),
          const SizedBox(height: 6),
          SynergyInfoRow(label: "Tempat", value: p.tempat ?? "-", labelWidth: 96),
          const SizedBox(height: 6),
          SynergyInfoRow(label: "Penyelenggara", value: p.penyelenggara ?? "-", labelWidth: 96),
          const SizedBox(height: 6),
          Row(
            children: [
              const SizedBox(
                width: 96,
                child: Text(
                  "Tipe",
                  style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 12, color: synergyTextMuted),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: isInternal ? synergyEmeraldBg : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  p.tipe ?? "-",
                  style: TextStyle(
                    fontFamily: 'JakartaSansBold',
                    fontSize: 11,
                    color: isInternal ? synergyEmerald : synergyRed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SynergyInfoRow(label: "Deskripsi", value: p.deskripsi ?? "-", labelWidth: 96),
          const SizedBox(height: 14),
          const Divider(height: 1, color: synergyBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onCheckIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: hijau,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.location_on_outlined, size: 18),
                  label: const Text(
                    "Check In",
                    style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                  ),
                ),
              ),
              if (isMengikuti) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onResume,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: synergyPurpleLight,
                      foregroundColor: synergyPurple,
                      side: const BorderSide(color: synergyPurpleLight2),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.edit_note_rounded, size: 19),
                    label: const Text(
                      "Resume",
                      style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
