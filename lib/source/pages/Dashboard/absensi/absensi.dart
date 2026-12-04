part of '../../index.dart';

class AbsensiScreen extends StatefulWidget {
  const AbsensiScreen({super.key});

  @override
  State<AbsensiScreen> createState() => _AbsensiScreenState();
}

class _AbsensiScreenState extends State<AbsensiScreen> {
  TextEditingController controllerNote = TextEditingController(text: "-");
  late final MapController mapController;
  // String tipeScan = "Visit";
  int tipeScan = 1;

  // void changeTipe(value) {
  //   setState(() {
  //     if (value == 1) {
  //       tipeScan = "Masuk";
  //     } else if (value == 2) {
  //       tipeScan = "Pulang";
  //     } else if (value == 3) {
  //       tipeScan = "Lembur Masuk";
  //     } else if (value == 4) {
  //       tipeScan = "Lembur Pulang";
  //     } else if (value == 5) {
  //       tipeScan = "Visit";
  //     }
  //   });
  // }

  XFile? gambar;
  void pickImage() async {
    selectPhoto(source: ImageSource.camera).then((value) {
      if (value == null || !mounted) return;
      setState(() {
        gambar = value;
      });
    });
  }

  void proses(lat, long) {
    if (gambar == null) {
      MyDialog.dialogAlert(context, "Maaf, anda belum upload foto");
    } else {
      BlocProvider.of<PostAbsensiCubit>(context).postAbsensi(gambar, lat, long, controllerNote.text, tipeScan, context);
    }
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<MarkerLocationCubit>(context).getCurrentLocation();
    final jenisCubit = BlocProvider.of<JenisAbsenCubit>(context);
    if (jenisCubit.state is! JenisAbsenLoaded) {
      jenisCubit.getJenisAbsensi(context);
    }
    mapController = MapController();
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
          "Absensi",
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
                BlocProvider.of<MarkerLocationCubit>(context).getCurrentLocation();
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: synergyPurpleLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.my_location_rounded, size: 20, color: synergyPurple),
              ),
            ),
          ),
        ],
      ),
      body: BlocListener<PostAbsensiCubit, PostAbsensiState>(
        listener: (context, state) {
          if (state is PostAbsensiLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is PostAbsensiFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert(context, "This user does not have access.");
            } else if (statusCode == 400) {
              MyDialog.dialogAlert(context, data['message'] ?? "Terjadi kesalahan.");
            } else {
              final msg = (data is Map ? (data['message'] ?? data['errors']) : null) ?? "Terjadi kesalahan (kode $statusCode).";
              MyDialog.dialogAlert(context, msg);
            }
          }
          if (state is PostAbsensiLoaded) {
            Navigator.of(context).pop();
            var data = state.json;
            MyDialog.dialogSuccess(context, data['message'], onPressedOk: () {
              Navigator.pushNamedAndRemoveUntil(context, dashboardScreen, (Route<dynamic> route) => false);
              setState(() {
                selectedIndex = 1;
              });
            });
          }
        },
        child: BlocBuilder<MarkerLocationCubit, MarkerLocationState>(
          builder: (context, state) {
            if (state is MarkerLocationLoading) {
              return const Center(child: CupertinoActivityIndicator());
            }
            if (state is MarkerLocationFailed) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.location_off, size: 56, color: Colors.red),
                      const SizedBox(height: 12),
                      Text(state.message, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      if (state.isMock != true)
                        ElevatedButton(
                          onPressed: () async {
                            await Geolocator.openLocationSettings();
                          },
                          child: const Text("Aktifkan Lokasi"),
                        ),
                      TextButton(
                        onPressed: () {
                          BlocProvider.of<MarkerLocationCubit>(context).getCurrentLocation();
                        },
                        child: const Text("Coba Lagi"),
                      ),
                    ],
                  ),
                ),
              );
            }
            if (state is MarkerLocationLoaded == false) {
              return const Center(
                child: CupertinoActivityIndicator(),
              );
            }
            var latitude = (state as MarkerLocationLoaded).latitude!;
            var longitude = (state).longitude!;
            var place = (state).myPlacement![0];
            return Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(initialCenter: LatLng(latitude, longitude), initialZoom: 15),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.adib.sihr',
                    ),
                    // LOKASI HOSPITAL
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(latitudePlace, longitudePlace),
                          radius: 250,
                          useRadiusInMeter: true,
                          color: Colors.red[200]!.withValues(alpha: 0.5),
                          borderColor: Colors.red.withValues(alpha: 0.5),
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                    MarkerLayer(markers: [
                      Marker(point: LatLng(latitudePlace, longitudePlace), width: 50, height: 50, child: Image.asset("assets/images/hospital.png", height: 50)),
                    ]),
                    // LOKASI USER
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(latitude, longitude),
                          radius: 250,
                          useRadiusInMeter: true,
                          color: Colors.blue[200]!.withValues(alpha: 0.5),
                          borderColor: Colors.blue.withValues(alpha: 0.5),
                          borderStrokeWidth: 2,
                        ),
                      ],
                    ),
                    MarkerLayer(markers: [
                      Marker(point: LatLng(latitude, longitude), width: 50, height: 50, child: Image.asset("assets/images/pin.png", height: 50)),
                    ]),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.all(14),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: synergyBorder),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF111126).withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: synergyPurpleLight,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.location_on_rounded, size: 17, color: synergyPurple),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AutoSizeText(
                              place.street ?? "-",
                              style: const TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 13,
                                color: synergyTextPrimary,
                              ),
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: synergyBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: synergyBorder),
                            ),
                            child: const Icon(Icons.place_outlined, size: 17, color: synergyTextMuted),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: AutoSizeText(
                              place.name ?? "-",
                              style: const TextStyle(
                                fontFamily: 'JakartaSansMedium',
                                fontSize: 12,
                                color: synergyTextMuted,
                              ),
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      border: const Border(top: BorderSide(color: synergyBorder)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF111126).withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              InkWell(
                                onTap: pickImage,
                                borderRadius: BorderRadius.circular(14),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: synergyBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: synergyBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      if (gambar != null)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(10),
                                          child: Image.file(
                                            File(gambar!.path),
                                            height: 44,
                                            width: 44,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      else
                                        Container(
                                          height: 44,
                                          width: 44,
                                          decoration: BoxDecoration(
                                            color: synergyPurpleLight,
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: const Icon(Icons.camera_alt_rounded, color: synergyPurple, size: 22),
                                        ),
                                      const SizedBox(width: 10),
                                      Text(
                                        gambar != null ? "Ganti Foto" : "Ambil Foto",
                                        style: const TextStyle(
                                          fontFamily: 'JakartaSansSemiBold',
                                          fontSize: 13,
                                          color: synergyTextPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: synergyBg,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: synergyBorder),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "TIPE ABSEN",
                                        style: TextStyle(
                                          fontFamily: 'JakartaSansSemiBold',
                                          fontSize: 10,
                                          letterSpacing: 0.4,
                                          color: synergyTextMuted,
                                        ),
                                      ),
                                      BlocBuilder<JenisAbsenCubit, JenisAbsenState>(
                                        builder: (context, state) {
                                          if (state is JenisAbsenLoading) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(vertical: 8),
                                              child: CupertinoActivityIndicator(),
                                            );
                                          }
                                          if (state is JenisAbsenFailed) {
                                            return TextButton(
                                              onPressed: () {
                                                BlocProvider.of<JenisAbsenCubit>(context).getJenisAbsensi(context);
                                              },
                                              child: const Text("Muat ulang"),
                                            );
                                          }
                                          if (state is JenisAbsenLoaded == false) {
                                            return const Padding(
                                              padding: EdgeInsets.symmetric(vertical: 8),
                                              child: CupertinoActivityIndicator(),
                                            );
                                          }
                                          var items = (state as JenisAbsenLoaded).model?.data ?? [];
                                          if (items.isEmpty) {
                                            return const Text("Data kosong");
                                          }
                                          final validValue = items.any((e) => e.id == tipeScan) ? tipeScan : items.first.id!;
                                          return DropdownButtonHideUnderline(
                                            child: DropdownButton<int>(
                                              isExpanded: true,
                                              isDense: true,
                                              value: validValue,
                                              style: const TextStyle(
                                                fontFamily: 'JakartaSansBold',
                                                fontSize: 13,
                                                color: synergyTextPrimary,
                                              ),
                                              items: items.map((e) {
                                                return DropdownMenuItem<int>(value: e.id!, child: Text(e.namaAbsen!));
                                              }).toList(),
                                              onChanged: (value) {
                                                if (value == null) return;
                                                setState(() {
                                                  tipeScan = value;
                                                });
                                              },
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: controllerNote,
                            style: const TextStyle(
                              fontFamily: 'JakartaSansMedium',
                              fontSize: 14,
                              color: synergyTextPrimary,
                            ),
                            decoration: InputDecoration(
                              hintText: "Tambahkan catatan (opsional)",
                              hintStyle: const TextStyle(
                                fontFamily: 'JakartaSansMedium',
                                fontSize: 13,
                                color: synergyTextMuted,
                              ),
                              filled: true,
                              fillColor: synergyBg,
                              prefixIcon: const Icon(Icons.notes_rounded, size: 18, color: synergyTextMuted),
                              contentPadding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: synergyBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: synergyBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: hijau, width: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: BlocBuilder<PostAbsensiCubit, PostAbsensiState>(
                              builder: (context, postState) {
                                final isLoading = postState is PostAbsensiLoading;
                                return ElevatedButton.icon(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          proses(latitude, longitude);
                                        },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: hijau,
                                    disabledBackgroundColor: hijau.withValues(alpha: 0.6),
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  ),
                                  icon: isLoading
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                        )
                                      : const Icon(Icons.fingerprint_rounded, size: 20),
                                  label: const Text(
                                    "PROSES ABSENSI",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontFamily: 'JakartaSansBold',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
