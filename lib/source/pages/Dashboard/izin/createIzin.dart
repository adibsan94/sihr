part of '../../index.dart';

class CreateIzinScreen extends StatefulWidget {
  const CreateIzinScreen({super.key});

  @override
  State<CreateIzinScreen> createState() => _CreateIzinScreenState();
}

class _CreateIzinScreenState extends State<CreateIzinScreen> {
  TextEditingController controllerTanggal = TextEditingController();
  TextEditingController controllerAlasan = TextEditingController();
  TextEditingController controllerKeterangan = TextEditingController();
  final formkey = GlobalKey<FormState>();
  var valueIzin;

  void submit() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<CreateIzinCubit>(context).createIzin(controllerTanggal.text, controllerAlasan.text, controllerKeterangan.text, valueIzin, context);
    }
  }

  void pickdate() {
    pickDate(context).then((value) {
      if (value != null) {
        var date = DateFormat('yyyy-MM-dd').format(value);
        setState(() {
          controllerTanggal.text = date;
        });
      }
    });
  }

  @override
  void initState() {
    super.initState();
    controllerTanggal = TextEditingController(text: tanggal);
    BlocProvider.of<JenisIzinCubit>(context).getjenisIzin(context);
  }

  @override
  void dispose() {
    controllerTanggal.dispose();
    controllerAlasan.dispose();
    controllerKeterangan.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    String? hintText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(
        fontFamily: 'JakartaSansMedium',
        fontSize: 14,
        color: synergyTextMuted,
      ),
      filled: true,
      fillColor: synergyBg,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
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
    );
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
          "Buat Pengajuan Izin",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<CreateIzinCubit, CreateIzinState>(
        listener: (context, state) {
          if (state is CreateIzinLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is CreateIzinFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert2(context, "This user does not have access.", onPressedOk: () {
                Navigator.of(context).pop();
                BlocProvider.of<GetIzinCubit>(context).getizin(context);
              });
            } else {
              MyDialog.dialogAlert(context, data['errors'].toString());
            }
          }
          if (state is CreateIzinLoaded) {
            Navigator.of(context).pop();
            MyDialog.dialogSuccess(context, 'Successfully', onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetIzinCubit>(context).getizin(context);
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
                    color: const Color(0xFF111126).withOpacity(0.04),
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
                          child: const Icon(Icons.edit_calendar_rounded, size: 20, color: synergyPurple),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Detail Pengajuan",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 16,
                                color: synergyTextPrimary,
                              ),
                            ),
                            Text(
                              "Lengkapi data izin di bawah ini",
                              style: TextStyle(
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
                    const Text(
                      "Tanggal Pembuatan",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      readOnly: true,
                      controller: controllerTanggal,
                      onTap: pickdate,
                      style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(
                        hintText: "Pilih tanggal",
                        suffixIcon: const Icon(Icons.calendar_today_rounded, size: 18, color: synergyPurple),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Kategori Izin",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    BlocBuilder<JenisIzinCubit, JenisIzinState>(
                      builder: (context, state) {
                        if (state is JenisIzinLoading || state is JenisIzinLoaded == false) {
                          return TextFormField(
                            readOnly: true,
                            decoration: _inputDecoration(hintText: "Memuat kategori izin..."),
                          );
                        }
                        var data = (state as JenisIzinLoaded).model;
                        return DropdownButtonFormField(
                          hint: const Text(
                            "Pilih Kategori Izin",
                            style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          isExpanded: true,
                          decoration: _inputDecoration(),
                          value: valueIzin,
                          items: data!.data!.map((e) {
                            return DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                e.namaIzin!,
                                style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              valueIzin = value!;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.toString().isEmpty) {
                              return 'Kategori izin wajib dipilih';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Alasan",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controllerAlasan,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(hintText: "Contoh: Keperluan keluarga"),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Kolom tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Keterangan",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controllerKeterangan,
                      maxLines: 3,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(hintText: "Tambahkan keterangan singkat"),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "Kolom tidak boleh kosong";
                        }
                        return null;
                      },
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
                          "Kirim Pengajuan",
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
