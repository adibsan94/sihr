part of '../../index.dart';

class DataAbsensiScreen extends StatefulWidget {
  const DataAbsensiScreen({super.key});

  @override
  State<DataAbsensiScreen> createState() => _DataAbsensiScreenState();
}

class _DataAbsensiScreenState extends State<DataAbsensiScreen> {
  TextEditingController controllerTanggalAwal = TextEditingController();
  TextEditingController controllerTanggalAkhir = TextEditingController();

  void pilihTanggalAwal() {
    pickDate(context).then((value) {
      if (value != null) {
        var date = DateFormat('yyyy-MM-dd').format(value);
        setState(() {
          controllerTanggalAwal.text = date;
        });
      }
    });
  }

  void pilihTanggalAkhir() {
    pickDate(context).then((value) {
      if (value != null) {
        var date = DateFormat('yyyy-MM-dd').format(value);
        setState(() {
          controllerTanggalAkhir.text = date;
        });
      }
    });
  }

  void filterTanggal() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Pilih Tanggal Absen"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Tanggal Awal", style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 16)),
              const SizedBox(height: 12),
              CustomField(
                  readOnly: true,
                  controller: controllerTanggalAwal,
                  onTap: pilihTanggalAwal,
                  suffixIcon: const Icon(FontAwesomeIcons.calendar),
                  textstyle: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14)),
              const SizedBox(height: 20),
              const Text("Tanggal Akhir", style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 16)),
              const SizedBox(height: 12),
              CustomField(
                  readOnly: true,
                  controller: controllerTanggalAkhir,
                  onTap: pilihTanggalAkhir,
                  suffixIcon: const Icon(FontAwesomeIcons.calendar),
                  textstyle: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14)),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Tutup")),
            TextButton(
                onPressed: () {
                  BlocProvider.of<GetAbsensiCubit>(context).getAbsensi(context, controllerTanggalAwal.text, controllerTanggalAkhir.text);
                  Navigator.of(context).pop();
                },
                child: const Text("Cari")),
          ],
        );
      },
    );
  }

  void showFoto(foto) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Foto Absensi"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                child: Center(
                  child: SizedBox(
                    height: 250,
                    width: 200,
                    child: Image.network(
                      foto!,
                      fit: BoxFit.cover,
                      loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) {
                          return child; // Image is fully loaded
                        }
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded / (loadingProgress.expectedTotalBytes ?? 1)
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
                        return const Center(
                          child: Icon(Icons.error, color: Colors.red, size: 50),
                        );
                      },
                    ),
                  ),
                ),
              )
            ],
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("Tutup")),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetAbsensiCubit>(context).initial();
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
          "Data Absensi",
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
              onTap: filterTanggal,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: synergyPurpleLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(FontAwesomeIcons.filter, size: 16, color: synergyPurple),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<GetAbsensiCubit, GetAbsensiState>(
        builder: (context, state) {
          if (state is GetAbsensiInitial) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: synergyPurpleLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.filter_alt_outlined, size: 30, color: synergyPurple),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      "Klik icon Filter untuk melihat Absensi",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'JakartaSansMedium',
                        fontSize: 14,
                        color: synergyTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is GetAbsensiLoading) {
            return Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12),
              child: Column(
                children: [SizedBox(height: 140, child: Skeleton.skeleton1())],
              ),
            );
          }
          if (state is GetAbsensiFailed) {
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              return const Center(child: Text("This user does not have access."));
            } else {
              return Center(child: Text(data['message'].toString()));
            }
          }
          if (state is GetAbsensiLoaded == false) {
            return Container();
          }
          var data = (state as GetAbsensiLoaded).model;
          var idPegawai = (state).idPegawai;
          List datafilter = data!.data!.where((e) => e.idPegawai == idPegawai).toList().reversed.toList();
          if (datafilter.isEmpty) {
            return const Center(
              child: Text(
                "Data Kosong",
                style: TextStyle(fontFamily: 'JakartaSansMedium', color: synergyTextMuted),
              ),
            );
          }
          return RefreshIndicator(
            color: synergyPurple,
            onRefresh: () async {
              await Future.delayed(const Duration(seconds: 1));
              if (!context.mounted) return;
              BlocProvider.of<GetAbsensiCubit>(context).getAbsensi(context, controllerTanggalAwal.text, controllerTanggalAkhir.text);
            },
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              itemCount: datafilter.length,
              itemBuilder: (BuildContext context, int index) {
                var a = datafilter[index];
                final isLate = a.terlambat != 0;
                final isOnTime = a.status == 0 && a.terlambat == 0;
                final jamMasuk = (a.waktuMasuk != null && a.waktuMasuk!.isNotEmpty) ? a.waktuMasuk! : "-";
                final jamPulang = (a.waktuKeluar != null && a.waktuKeluar!.isNotEmpty) ? a.waktuKeluar! : "Belum Pulang";

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: synergyBorder),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF111126).withValues(alpha: 0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: const BoxDecoration(
                                    color: synergyPurpleLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: ClipOval(
                                    child: Image.asset("assets/images/male.png", fit: BoxFit.cover),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        a.namaPegawai ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'JakartaSansBold',
                                          fontSize: 14,
                                          color: synergyTextPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        a.tanggal != null ? formatDate(a.tanggal!) : '-',
                                        style: const TextStyle(
                                          fontFamily: 'JakartaSansMedium',
                                          fontSize: 11.5,
                                          color: synergyTextMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isOnTime || isLate)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isLate ? synergyRed.withValues(alpha: 0.10) : synergyEmeraldBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                isLate ? "Terlambat" : "Tepat Waktu",
                                style: TextStyle(
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 11,
                                  color: isLate ? synergyRed : synergyEmerald,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: synergyBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    "JAM MASUK",
                                    style: TextStyle(
                                      fontFamily: 'JakartaSansSemiBold',
                                      fontSize: 10,
                                      letterSpacing: 0.6,
                                      color: synergyTextMuted,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  AutoSizeText(
                                    jamMasuk,
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontFamily: 'JakartaSansBold',
                                      fontSize: 14,
                                      color: synergyTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 28, color: synergyBorder),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(left: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "JAM KELUAR",
                                      style: TextStyle(
                                        fontFamily: 'JakartaSansSemiBold',
                                        fontSize: 10,
                                        letterSpacing: 0.6,
                                        color: synergyTextMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AutoSizeText(
                                      jamPulang,
                                      maxLines: 1,
                                      style: const TextStyle(
                                        fontFamily: 'JakartaSansBold',
                                        fontSize: 14,
                                        color: synergyTextPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "${a.jabatan ?? ''} · ${a.shift ?? ''}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'JakartaSansMedium',
                                fontSize: 12,
                                color: synergyTextMuted,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () => showFoto(a.fotoUrl!),
                            child: const Text(
                              "Lihat Foto",
                              style: TextStyle(
                                fontFamily: 'JakartaSansSemiBold',
                                fontSize: 12,
                                color: synergyPurple,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
