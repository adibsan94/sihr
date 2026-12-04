part of '../../index.dart';

class CheckInNewsScreen extends StatefulWidget {
  const CheckInNewsScreen({super.key});

  @override
  State<CheckInNewsScreen> createState() => _CheckInNewsScreenState();
}

class _CheckInNewsScreenState extends State<CheckInNewsScreen> {
  final TextEditingController controllerResume = TextEditingController();
  final formkey = GlobalKey<FormState>();

  void submit() {
    FocusScope.of(context).unfocus();
    if (statusAbsenNews == "Resume") {
      if (formkey.currentState!.validate()) {
        BlocProvider.of<UpdatePengumumanPesertaCubit>(context).updateResumePengumumanPeserta(context, idNews, controllerResume.text);
      }
    } else {
      BlocProvider.of<UpdatePengumumanPesertaCubit>(context).updateCheckInPengumumanPeserta(context, idNews, gambar);
    }
  }

  XFile? gambar;
  void pickImage() async {
    selectPhoto(source: ImageSource.camera).then((value) {
      if (value == null || !mounted) return;
      setState(() {
        gambar = value;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    if (valueResume != null && valueResume.toString().isNotEmpty) {
      controllerResume.text = valueResume.toString();
    }
  }

  @override
  void dispose() {
    controllerResume.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCheckIn = statusAbsenNews == "CheckIn";
    return Scaffold(
      backgroundColor: synergyBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          isCheckIn ? "Check In Berita" : "Resume Berita",
          style: const TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<UpdatePengumumanPesertaCubit, UpdatePengumumanPesertaState>(
        listener: (context, state) {
          if (state is UpdatePengumumanPesertaLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is UpdatePengumumanPesertaFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert(context, "This user does not have access.");
            } else {
              MyDialog.dialogAlert(context, data['errors'].toString());
            }
          }
          if (state is UpdatePengumumanPesertaLoaded) {
            Navigator.of(context).pop();
            var data = state.json;
            MyDialog.dialogSuccess(context, data['message'], onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetPengumumanPesertaCubit>(context).getPengumumanPeserta(context);
            });
          }
        },
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: synergyBorder),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF111126).withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Form(
                key: formkey,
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
                          child: Icon(
                            isCheckIn ? Icons.camera_alt_outlined : Icons.edit_note_rounded,
                            size: 20,
                            color: synergyPurple,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isCheckIn ? "Foto Check In" : "Tulis Resume",
                              style: const TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 16,
                                color: synergyTextPrimary,
                              ),
                            ),
                            Text(
                              isCheckIn ? "Ambil foto kehadiran kegiatan" : "Ringkas isi kegiatan atau pengumuman",
                              style: const TextStyle(
                                fontFamily: 'JakartaSansMedium',
                                fontSize: 12,
                                color: synergyTextMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (isCheckIn)
                      InkWell(
                        onTap: pickImage,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          height: 360,
                          decoration: BoxDecoration(
                            color: synergyBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: synergyBorder),
                          ),
                          child: gambar == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: const BoxDecoration(
                                        color: synergyPurpleLight,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.camera_alt_rounded, size: 26, color: synergyPurple),
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      "Tap untuk mengambil foto",
                                      style: TextStyle(
                                        fontFamily: 'JakartaSansSemiBold',
                                        fontSize: 14,
                                        color: synergyTextPrimary,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.file(File(gambar!.path), fit: BoxFit.cover, width: double.infinity),
                                ),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Resume",
                            style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: controllerResume,
                            maxLines: 6,
                            style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                            decoration: InputDecoration(
                              hintText: "Tulis resume kegiatan di sini",
                              hintStyle: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                              filled: true,
                              fillColor: synergyBg,
                              contentPadding: const EdgeInsets.all(14),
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
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: synergyRed),
                              ),
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(color: synergyRed, width: 1.5),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return "Kolom harus diisi";
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hijau,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: const Text(
                          "Simpan",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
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
        ),
      ),
    );
  }
}
