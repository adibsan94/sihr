part of '../../index.dart';

class CreateLemburScreen extends StatefulWidget {
  const CreateLemburScreen({super.key});

  @override
  State<CreateLemburScreen> createState() => _CreateLemburScreenState();
}

class _CreateLemburScreenState extends State<CreateLemburScreen> {
  TextEditingController controllerTanggal = TextEditingController();
  final TextEditingController controllerJamMulai = TextEditingController();
  final TextEditingController controllerJamSelesai = TextEditingController();
  final TextEditingController controllerKeterangan = TextEditingController();
  final formkey = GlobalKey<FormState>();

  var valueKategori, valuejenis;

  List kategoriLembur = [
    {"value": "on call", "name": "On Call"},
    {"value": "lembur", "name": "Lembur"},
  ];
  List jenisLembur = [
    {"value": "operasi", "name": "Operasi"},
    {"value": "reguler", "name": "Reguler"},
  ];

  void pilihJamMulai() {
    selectTime(context).then((value) {
      if (value != null) {
        TimeOfDay result = value;
        setState(() {
          controllerJamMulai.text = formatTimes(result);
        });
      }
    });
  }

  void pilihJamSelesai() {
    selectTime(context).then((value) {
      if (value != null) {
        TimeOfDay result = value;
        setState(() {
          controllerJamSelesai.text = formatTimes(result);
        });
      }
    });
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<CreateLemburCubit>(context)
          .createLembur(controllerTanggal.text, controllerJamMulai.text, controllerJamSelesai.text, controllerKeterangan.text, valuejenis, valueKategori, context);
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
  }

  @override
  void dispose() {
    controllerTanggal.dispose();
    controllerJamMulai.dispose();
    controllerJamSelesai.dispose();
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
          "Surat Izin Lembur",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<CreateLemburCubit, CreateLemburState>(
        listener: (context, state) {
          if (state is CreateLemburLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is CreateLemburFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert(context, "This user does not have access.");
            } else {
              MyDialog.dialogAlert2(context, data['errors'].toString(), onPressedOk: () {
                Navigator.of(context).pop();
                BlocProvider.of<GetLemburCubit>(context).getLembur(context);
              });
            }
          }
          if (state is CreateLemburLoaded) {
            Navigator.of(context).pop();
            MyDialog.dialogSuccess(context, 'Successfully', onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetLemburCubit>(context).getLembur(context);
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
                          child: const Icon(Icons.more_time_rounded, size: 20, color: synergyPurple),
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
                              "Lengkapi jadwal dan kategori lembur",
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
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Jam Mulai",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                readOnly: true,
                                onTap: pilihJamMulai,
                                controller: controllerJamMulai,
                                style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14, color: synergyTextPrimary),
                                decoration: _inputDecoration(
                                  hintText: "00:00",
                                  suffixIcon: const Icon(Icons.access_time_rounded, size: 18, color: synergyPurple),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Wajib diisi";
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Jam Selesai",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                readOnly: true,
                                onTap: pilihJamSelesai,
                                controller: controllerJamSelesai,
                                style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14, color: synergyTextPrimary),
                                decoration: _inputDecoration(
                                  hintText: "00:00",
                                  suffixIcon: const Icon(Icons.access_time_rounded, size: 18, color: synergyPurple),
                                ),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Wajib diisi";
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Jenis Lembur",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField(
                      hint: const Text(
                        "Pilih Jenis Lembur",
                        style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      value: valuejenis,
                      items: jenisLembur.map((e) {
                        return DropdownMenuItem(
                          value: e['value'],
                          child: Text(
                            e['name'],
                            style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          valuejenis = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.toString().isEmpty) {
                          return 'Jenis lembur wajib dipilih';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Kategori Lembur",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField(
                      hint: const Text(
                        "Pilih Kategori Lembur",
                        style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      value: valueKategori,
                      items: kategoriLembur.map((e) {
                        return DropdownMenuItem(
                          value: e['value'],
                          child: Text(
                            e['name'],
                            style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          valueKategori = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.toString().isEmpty) {
                          return 'Kategori lembur wajib dipilih';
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
                      decoration: _inputDecoration(hintText: "Tambahkan keterangan lembur"),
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
