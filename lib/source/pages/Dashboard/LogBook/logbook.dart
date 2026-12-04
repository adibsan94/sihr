part of '../../index.dart';

class LogBookScreen extends StatefulWidget {
  const LogBookScreen({super.key});

  @override
  State<LogBookScreen> createState() => _LogBookScreenState();
}

class _LogBookScreenState extends State<LogBookScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;

  void showUpload(link) async {
    if (!await launchUrl(Uri.parse("$link"))) {
      throw Exception('Could not launch $link');
    }
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetLogBookCubit>(context).getLogBook(context);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    BlocProvider.of<GetLogBookCubit>(context).getLogBook(context);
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
          "Log Book",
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
              child: BlocBuilder<GetLogBookCubit, GetLogBookState>(
                builder: (context, state) {
                  if (state is GetLogBookLoading) {
                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: 3,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, __) => SizedBox(height: 140, child: Skeleton.skeleton1()),
                    );
                  }
                  if (state is GetLogBookFailed) {
                    var data = state.json;
                    var statusCode = state.statusCode;
                    String msg = statusCode == 403 ? "This user does not have access." : data['message'].toString();
                    return SynergyErrorState(message: msg, onRetry: _refresh);
                  }
                  if (state is GetLogBookLoaded == false) {
                    return const SizedBox.shrink();
                  }

                  var data = (state as GetLogBookLoaded).model;
                  var idPegawai = (state).idPegawai;
                  final allList = data!.dataLogBook!.where((e) => e.idPegawai == idPegawai).toList();
                  final q = _searchQuery.trim().toLowerCase();
                  final list = allList.where((e) {
                    if (!synergyIsWithinDateRange(e.tanggal, _selectedDateRange)) return false;
                    if (q.isNotEmpty) {
                      final nama = (e.namaLog ?? '').toLowerCase();
                      final ket = (e.keterangan ?? '').toLowerCase();
                      return nama.contains(q) || ket.contains(q);
                    }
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
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                          "RINGKASAN LOG BOOK",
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
                                  const SizedBox(height: 10),
                                  Text(
                                    "${allList.length} Catatan",
                                    style: const TextStyle(
                                      fontFamily: 'JakartaSansBold',
                                      fontSize: 22,
                                      color: synergyTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.menu_book_rounded, size: 24, color: synergyPurple),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: SynergySearchField(
                                controller: _searchController,
                                hintText: "Cari nama log book atau keterangan...",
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
                        if (list.isEmpty)
                          const SynergyEmptyState(
                            icon: Icons.menu_book_rounded,
                            title: "Belum ada data log book",
                            subtitle: "Tap tombol di bawah untuk menambahkan catatan log book",
                          )
                        else
                          ...list.map((a) => _LogBookCard(
                                item: a,
                                onViewUpload: () => showUpload(a.upload),
                                onEdit: () {
                                  setState(() {
                                    idlogbook = a.id;
                                    namalog = a.namaLog;
                                    tanggalLogbook = a.tanggal.toString().split(' ')[0];
                                    keteranganlog = a.keterangan;
                                  });
                                  Navigator.pushNamed(context, updatelogbookScreen);
                                },
                              )),
                      ],
                    ),
                  );
                },
              ),
            ),
            SynergyBottomActionBar(
              label: "Tambah Log Book",
              icon: Icons.add_rounded,
              onPressed: () => Navigator.pushNamed(context, createlogbookScreen),
            ),
          ],
        ),
      ),
    );
  }
}

class _LogBookCard extends StatelessWidget {
  final dynamic item;
  final VoidCallback onViewUpload;
  final VoidCallback onEdit;

  const _LogBookCard({
    required this.item,
    required this.onViewUpload,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final String namaLog = item.namaLog ?? "-";
    final String tgl = item.tanggal != null ? formatDate(item.tanggal!) : "-";
    final String karyawan = item.pegawai?.nama ?? "-";
    final String keterangan =
        (item.keterangan != null && item.keterangan.toString().isNotEmpty && item.keterangan.toString() != "null") ? "${item.keterangan}" : "-";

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
                child: const Icon(Icons.menu_book_rounded, size: 20, color: synergyPurple),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      namaLog,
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
                      tgl,
                      style: const TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 12,
                        color: synergyTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SynergyInfoRow(label: "Karyawan", value: karyawan),
          const SizedBox(height: 6),
          SynergyInfoRow(label: "Keterangan", value: keterangan),
          const SizedBox(height: 14),
          const Divider(height: 1, color: synergyBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onViewUpload,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: synergyBlueBg,
                    foregroundColor: synergyBlue,
                    side: BorderSide(color: synergyBlue.withValues(alpha: 0.25)),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.insert_drive_file_outlined, size: 18),
                  label: const Text(
                    "Lihat Upload",
                    style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: synergyPurpleLight,
                    foregroundColor: synergyPurple,
                    side: const BorderSide(color: synergyPurpleLight2),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text(
                    "Edit LogBook",
                    style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
