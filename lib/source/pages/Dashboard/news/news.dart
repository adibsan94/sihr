part of '../../index.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _selectedDateRange;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  Future<void> _refreshUmum() async {
    BlocProvider.of<GetPengumumanCubit>(context).getPengumuman(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _refreshKhusus() async {
    BlocProvider.of<GetPengumumanPesertaCubit>(context).getPengumumanPeserta(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Widget _buildEmptyState(String title, String subtitle, IconData icon) {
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
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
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

  Widget tipeUmum(BuildContext context) {
    return BlocBuilder<GetPengumumanCubit, GetPengumumanState>(
      builder: (context, state) {
        if (state is GetPengumumanLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => SizedBox(height: 120, child: Skeleton.skeleton1()),
          );
        }
        if (state is GetPengumumanFailed) {
          var data = state.json;
          var statusCode = state.statusCode;
          String msg = statusCode == 403 ? "This user does not have access." : data['message'].toString();
          return _buildErrorState(msg, _refreshUmum);
        }
        if (state is GetPengumumanLoaded == false) {
          return const SizedBox.shrink();
        }
        var data = (state as GetPengumumanLoaded).model;
        List datafilter = data!.dataPengumuman!.where((e) => e.jenis!.status == 1 && e.tipe == "Umum").toList();
        if (datafilter.isEmpty) {
          return _buildEmptyState(
            "Belum ada berita umum",
            "Pengumuman umum terbaru akan tampil di sini",
            Icons.campaign_rounded,
          );
        }
        final q = _searchQuery.trim().toLowerCase();
        final filtered = datafilter.where((e) {
          if (!synergyIsWithinDateRange(e.tanggal, _selectedDateRange)) return false;
          if (q.isNotEmpty) {
            final judul = (e.namaPengumuman ?? '').toLowerCase();
            final isi = (e.isi ?? '').toLowerCase();
            return judul.contains(q) || isi.contains(q);
          }
          return true;
        }).toList();

        return RefreshIndicator(
          color: synergyPurple,
          onRefresh: _refreshUmum,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SynergySearchField(
                      controller: _searchController,
                      hintText: "Cari judul atau isi berita...",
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
              if (filtered.isEmpty)
                const SynergyEmptyState(
                  icon: Icons.search_off_rounded,
                  title: "Berita tidak ditemukan",
                  subtitle: "Coba gunakan kata kunci pencarian yang lain",
                )
              else
                ...filtered.map((a) {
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
                              child: const Icon(Icons.campaign_rounded, size: 20, color: synergyPurple),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    a.namaPengumuman ?? "-",
                                    style: const TextStyle(
                                      fontFamily: 'JakartaSansBold',
                                      fontSize: 15,
                                      color: synergyTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatDate(a.tanggal),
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
                        const SizedBox(height: 12),
                        const Divider(height: 1, color: synergyBorder),
                        const SizedBox(height: 10),
                        Text(
                          a.isi ?? "-",
                          style: const TextStyle(
                            fontFamily: 'JakartaSansMedium',
                            fontSize: 13,
                            height: 1.45,
                            color: synergyTextPrimary,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  void showImage(gambar) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            "Check In Preview",
            style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 17, color: synergyTextPrimary),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                '$gambar',
                height: 360,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: hijau,
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                            : null,
                      ),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return const SizedBox(
                    height: 180,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline_rounded, color: synergyRed, size: 44),
                          SizedBox(height: 10),
                          Text(
                            "Gambar gagal dimuat",
                            style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyRed),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                "Tutup",
                style: TextStyle(fontFamily: 'JakartaSansBold', color: hijau),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget tipeHistory(BuildContext context) {
    return BlocBuilder<GetPengumumanPesertaCubit, GetPengumumanPesertaState>(
      builder: (context, state) {
        if (state is GetPengumumanPesertaLoading) {
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, __) => SizedBox(height: 150, child: Skeleton.skeleton1()),
          );
        }
        if (state is GetPengumumanPesertaFailed) {
          var data = state.json;
          var statusCode = state.statusCode;
          String msg = statusCode == 403
              ? "This user does not have access."
              : statusCode == 404
                  ? "Data tidak ditemukan"
                  : data['message'].toString();
          return _buildErrorState(msg, _refreshKhusus);
        }
        if (state is GetPengumumanPesertaLoaded == false) {
          return const SizedBox.shrink();
        }
        var data = (state as GetPengumumanPesertaLoaded).model;
        final list = data?.data ?? [];
        if (list.isEmpty) {
          return _buildEmptyState(
            "Belum ada agenda khusus",
            "Daftar undangan atau berita khusus Anda akan tampil di sini",
            Icons.event_note_rounded,
          );
        }

        final q = _searchQuery.trim().toLowerCase();
        final filtered = list.where((e) {
          if (!synergyIsWithinDateRange(e.pengumuman?.tanggal, _selectedDateRange)) return false;
          if (q.isNotEmpty) {
            final judul = (e.pengumuman?.namaPengumuman ?? '').toLowerCase();
            final isi = (e.pengumuman?.isi ?? '').toLowerCase();
            return judul.contains(q) || isi.contains(q);
          }
          return true;
        }).toList();

        return RefreshIndicator(
          color: synergyPurple,
          onRefresh: _refreshKhusus,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SynergySearchField(
                      controller: _searchController,
                      hintText: "Cari judul atau isi agenda khusus...",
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
              if (filtered.isEmpty)
                const SynergyEmptyState(
                  icon: Icons.search_off_rounded,
                  title: "Agenda tidak ditemukan",
                  subtitle: "Coba gunakan kata kunci pencarian yang lain",
                )
              else
                ...filtered.map((a) {
                  final bool hasCheckedIn = (a.cekin ?? "").isNotEmpty;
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
                          child: const Icon(Icons.event_note_rounded, size: 20, color: synergyPurple),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                a.pengumuman?.namaPengumuman ?? "-",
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
                                a.pengumuman?.tanggal != null ? formatDate(a.pengumuman!.tanggal!) : "-",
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
                            color: hasCheckedIn ? synergyEmeraldBg : synergyAmberBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3.5,
                                backgroundColor: hasCheckedIn ? synergyEmerald : synergyAmber,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                hasCheckedIn ? "Checked In" : "Belum Check In",
                                style: TextStyle(
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 11,
                                  color: hasCheckedIn ? synergyEmerald : synergyAmber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      a.pengumuman?.isi ?? "-",
                      style: const TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 13,
                        height: 1.45,
                        color: synergyTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: synergyBorder),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (hasCheckedIn)
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => showImage(a.cekin!),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: synergyBlueBg,
                                foregroundColor: synergyBlue,
                                side: BorderSide(color: synergyBlue.withValues(alpha: 0.25)),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.photo_outlined, size: 18),
                              label: const Text(
                                "Lihat Foto",
                                style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                              ),
                            ),
                          )
                        else
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  idNews = a.id;
                                  statusAbsenNews = "CheckIn";
                                });
                                Navigator.pushNamed(context, newsCheckinScreen);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hijau,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              icon: const Icon(Icons.camera_alt_outlined, size: 18),
                              label: const Text(
                                "Check In",
                                style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 13),
                              ),
                            ),
                          ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                idNews = a.id;
                                statusAbsenNews = "Resume";
                                valueResume = a.resume ?? "";
                              });
                              Navigator.pushNamed(context, newsCheckinScreen);
                            },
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
                    ),
                  ],
                ),
              );
            }),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetPengumumanCubit>(context).getPengumuman(context);
    BlocProvider.of<GetPengumumanPesertaCubit>(context).getPengumumanPeserta(context);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: synergyBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Berita',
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
                  _refreshUmum();
                  _refreshKhusus();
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
              Tab(text: "UMUM"),
              Tab(text: "KHUSUS"),
            ],
          ),
        ),
        body: SafeArea(
          top: false,
          child: TabBarView(
            children: [
              tipeUmum(context),
              tipeHistory(context),
            ],
          ),
        ),
      ),
    );
  }
}
