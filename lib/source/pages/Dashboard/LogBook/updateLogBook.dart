part of '../../index.dart';

class UpdateLogBookScreen extends StatefulWidget {
  const UpdateLogBookScreen({super.key});

  @override
  State<UpdateLogBookScreen> createState() => _UpdateLogBookScreenState();
}

class _UpdateLogBookScreenState extends State<UpdateLogBookScreen> {
  TextEditingController controllerTanggal = TextEditingController();
  TextEditingController controllerNamaLog = TextEditingController();
  TextEditingController controllerKeterangan = TextEditingController();
  final TextEditingController controllerFile = TextEditingController();
  var file;
  final formkey = GlobalKey<FormState>();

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

  void pickFile() async {
    selectPDF().then((value) {
      if (value == null || !mounted) return;
      setState(() {
        file = value;
        controllerFile.text = value.path;
      });
    });
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<UpdateLogBookCubit>(context).updateLogBook(context, controllerNamaLog.text, controllerTanggal.text, controllerKeterangan.text, file);
    }
  }

  @override
  void initState() {
    super.initState();
    controllerTanggal = TextEditingController(text: tanggalLogbook);
    controllerNamaLog = TextEditingController(text: namalog);
    controllerKeterangan = TextEditingController(text: keteranganlog);
  }

  @override
  void dispose() {
    controllerTanggal.dispose();
    controllerNamaLog.dispose();
    controllerKeterangan.dispose();
    controllerFile.dispose();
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
          "Update Log Book",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<UpdateLogBookCubit, UpdateLogBookState>(
        listener: (context, state) {
          if (state is UpdateLogBookLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is UpdateLogBookFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert2(context, "This user does not have access.", onPressedOk: () {
                Navigator.of(context).pop();
                BlocProvider.of<GetLogBookCubit>(context).getLogBook(context);
              });
            } else {
              MyDialog.dialogAlert(context, data['errors'].toString());
            }
          }
          if (state is UpdateLogBookLoaded) {
            Navigator.of(context).pop();
            var data = state.json;
            MyDialog.dialogSuccess(context, data['message'], onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetLogBookCubit>(context).getLogBook(context);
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
                          child: const Icon(Icons.edit_note_rounded, size: 22, color: synergyPurple),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Edit Log Book",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 16,
                                color: synergyTextPrimary,
                              ),
                            ),
                            Text(
                              "Perbarui catatan kegiatan Anda",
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
                      "Nama Log Book",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controllerNamaLog,
                      textInputAction: TextInputAction.next,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(
                        hintText: "Nama Log Book",
                        suffixIcon: const Icon(Icons.book_outlined, size: 18, color: synergyTextMuted),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "File Upload",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      readOnly: true,
                      controller: controllerFile,
                      onTap: pickFile,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 13, color: synergyTextPrimary),
                      decoration: _inputDecoration(
                        hintText: "Pilih file PDF (opsional)",
                        suffixIcon: const Icon(Icons.upload_file_rounded, size: 19, color: synergyPurple),
                      ),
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
                          "Perbarui Log Book",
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
