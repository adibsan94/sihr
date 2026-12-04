part of '../../index.dart';

class AddPartisipasiPelatihanScreen extends StatefulWidget {
  const AddPartisipasiPelatihanScreen({super.key});

  @override
  State<AddPartisipasiPelatihanScreen> createState() => _AddPartisipasiPelatihanScreenState();
}

class _AddPartisipasiPelatihanScreenState extends State<AddPartisipasiPelatihanScreen> {
  final formkey = GlobalKey<FormState>();
  TextEditingController controllerWaktuMulai = TextEditingController();
  TextEditingController controllerWaktuSelesai = TextEditingController();
  var valueIdPelatihan;
  String? waktuMulai, waktuSelesai;

  XFile? gambar;
  void pickImage() async {
    selectPhoto(source: ImageSource.camera).then((value) {
      setState(() {
        gambar = value;
        print("gambar: ${gambar!.path}");
      });
    });
  }

  void proses(lat, long) {
    if (gambar == null) {
      MyDialog.dialogAlert(context, "Maaf, anda belum upload foto");
    } else {
      BlocProvider.of<AbsenPelatihanCubit>(context).absenPartisipasi(context, gambar, lat, long);
    }
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<MarkerLocationCubit>(context).getCurrentLocation();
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
          "Partisipasi Pelatihan",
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
      body: BlocListener<AbsenPelatihanCubit, AbsenPelatihanState>(
        listener: (context, state) {
          if (state is AbsenPelatihanLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is AbsenPelatihanFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert(context, "This user does not have access.");
            } else {
              MyDialog.dialogAlert(context, data['errors'].toString());
            }
          }
          if (state is AbsenPelatihanLoaded) {
            Navigator.of(context).pop();
            var data = state.json;
            MyDialog.dialogSuccess(context, data['message'], onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<PelatihanCubit>(context).getPelatihan(context);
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [Text(state.message)],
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
                  options: MapOptions(initialCenter: LatLng(latitude, longitude), initialZoom: 15),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'dev.fleaflet.flutter_map.example',
                    ),
                    // LOKASI HOSPITAL
                    CircleLayer(
                      circles: [
                        CircleMarker(
                          point: LatLng(latitudePlace, longitudePlace),
                          radius: 250,
                          useRadiusInMeter: true,
                          color: Colors.red[200]!.withOpacity(0.5),
                          borderColor: Colors.red.withOpacity(0.5),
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
                          color: Colors.blue[200]!.withOpacity(0.5),
                          borderColor: Colors.blue.withOpacity(0.5),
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
                        color: const Color(0xFF111126).withOpacity(0.08),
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
                          color: const Color(0xFF111126).withOpacity(0.08),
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
                          InkWell(
                            onTap: pickImage,
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                                        height: 46,
                                        width: 46,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  else
                                    Container(
                                      height: 46,
                                      width: 46,
                                      decoration: BoxDecoration(
                                        color: synergyPurpleLight,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.camera_alt_rounded, color: synergyPurple, size: 22),
                                    ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      gambar != null ? "Foto siap diunggah (Tap untuk ganti)" : "Ambil Foto Kehadiran Pelatihan",
                                      style: const TextStyle(
                                        fontFamily: 'JakartaSansSemiBold',
                                        fontSize: 13,
                                        color: synergyTextPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                proses(latitude, longitude);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: hijau,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                              icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                              label: const Text(
                                "PROSES PARTISIPASI",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontFamily: 'JakartaSansBold',
                                ),
                              ),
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
