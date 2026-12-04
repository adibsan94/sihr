part of '../../index.dart';

class CreateCutiScreen extends StatefulWidget {
  const CreateCutiScreen({super.key});

  @override
  State<CreateCutiScreen> createState() => _CreateCutiScreenState();
}

class _CreateCutiScreenState extends State<CreateCutiScreen> {
  TextEditingController controllerTanggal = TextEditingController();
  final TextEditingController controllerTglMulai = TextEditingController();
  final TextEditingController controllerTglSelesai = TextEditingController();
  final TextEditingController controllerKeterangan = TextEditingController();
  var valueCuti;
  final formkey = GlobalKey<FormState>();

  DateTime? startDate;
  DateTime? endDate;

  final DateFormat dateFormat = DateFormat('yyyy-MM-dd');

  void pilihtglMulai() async {
    final DateTime today = DateTime.now();
    DateTime? initialDate;
    setState(() {
      if (valueCuti == 13) {
        initialDate = today;
      } else {
        initialDate = today.add(const Duration(days: 7));
      }
    });
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate!,
      firstDate: initialDate!,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        startDate = pickedDate;
        endDate = null;
        controllerTglSelesai.clear();
        controllerTglMulai.text = pickedDate.toString().split(' ')[0];
      });
    }
  }

  void pilihtglSelesai() async {
    if (startDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih tanggal awal terlebih dahulu!')),
      );
      return;
    }
    final DateTime initialDate = startDate!;
    DateTime lastAllowedDate;
    if (valueCuti != 3) {
      lastAllowedDate = startDate!.add(const Duration(days: 7));
    } else {
      lastAllowedDate = DateTime(2100, 12, 31);
    }
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: initialDate,
      lastDate: lastAllowedDate,
    );

    if (pickedDate != null) {
      setState(() {
        endDate = pickedDate;
        controllerTglSelesai.text = pickedDate.toString().split(' ')[0];
      });
    }
  }

  void submit() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<CreateCutiCubit>(context)
          .createCuti(valueCuti, controllerTglMulai.text, controllerTglSelesai.text, controllerKeterangan.text, tanggal, context);
    }
  }

  @override
  void initState() {
    super.initState();
    controllerTanggal = TextEditingController(text: tanggal);
    BlocProvider.of<JenisCutiCubit>(context).getjeniscuti(context);
  }

  @override
  void dispose() {
    controllerTanggal.dispose();
    controllerTglMulai.dispose();
    controllerTglSelesai.dispose();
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
          "Surat Pengajuan Cuti",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<CreateCutiCubit, CreateCutiState>(
        listener: (context, state) {
          if (state is CreateCutiLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is CreateCutiFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert2(context, "This user does not have access.", onPressedOk: () {
                Navigator.of(context).pop();
                BlocProvider.of<GetCutiCubit>(context).getCuti(context);
              });
            } else {
              MyDialog.dialogAlert2(context, data['errors'].toString());
            }
          }
          if (state is CreateCutiLoaded) {
            Navigator.of(context).pop();
            MyDialog.dialogSuccess(context, "Successfully !", onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetCutiCubit>(context).getCuti(context);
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
                          child: const Icon(Icons.event_available_rounded, size: 20, color: synergyPurple),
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
                              "Pilih kategori dan rentang tanggal cuti",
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
                      "Kategori Cuti",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    BlocBuilder<JenisCutiCubit, JenisCutiState>(
                      builder: (context, state) {
                        if (state is JenisCutiLoading || state is JenisCutiLoaded == false) {
                          return TextFormField(
                            readOnly: true,
                            decoration: _inputDecoration(hintText: "Memuat kategori cuti..."),
                          );
                        }
                        var data = (state as JenisCutiLoaded).model;
                        return DropdownButtonFormField(
                          hint: const Text(
                            "Pilih Kategori Cuti",
                            style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                          ),
                          borderRadius: BorderRadius.circular(14),
                          isExpanded: true,
                          decoration: _inputDecoration(),
                          value: valueCuti,
                          items: data!.data!.map((e) {
                            return DropdownMenuItem(
                              value: e.id,
                              child: Text(
                                e.namaCuti!,
                                style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              valueCuti = value;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.toString().isEmpty) {
                              return 'Kategori cuti wajib dipilih';
                            }
                            return null;
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Tanggal Mulai",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                readOnly: true,
                                onTap: pilihtglMulai,
                                controller: controllerTglMulai,
                                style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                                decoration: _inputDecoration(
                                  hintText: "Pilih tanggal",
                                  suffixIcon: const Icon(Icons.calendar_today_rounded, size: 17, color: synergyPurple),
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
                                "Tanggal Selesai",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                readOnly: true,
                                onTap: pilihtglSelesai,
                                controller: controllerTglSelesai,
                                style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                                decoration: _inputDecoration(
                                  hintText: "Pilih tanggal",
                                  suffixIcon: const Icon(Icons.calendar_today_rounded, size: 17, color: synergyPurple),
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
                      "Keterangan",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: controllerKeterangan,
                      maxLines: 3,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(hintText: "Tambahkan keterangan cuti"),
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
