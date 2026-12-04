part of '../../index.dart';

class ApprovalDetailScreen extends StatefulWidget {
  const ApprovalDetailScreen({super.key});

  @override
  State<ApprovalDetailScreen> createState() => _ApprovalDetailScreenState();
}

class _ApprovalDetailScreenState extends State<ApprovalDetailScreen> {
  TextEditingController controllerNama = TextEditingController();
  TextEditingController controllerTanggal = TextEditingController();
  TextEditingController controllerKeterangan = TextEditingController();
  TextEditingController controllerFeedback = TextEditingController();
  var valueStatus;
  final formkey = GlobalKey<FormState>();
  List listStatus = [
    // {"value": 0, "name": "Proses"},
    {"value": 1, "name": "ACC KEPALA"},
    {"value": 2, "name": "Reject"},
    // {"value": 3, "name": "ACC HRD"},
  ];
  void submit() {
    if (formkey.currentState!.validate()) {
      print(menuApproval);
      print(idApproval);
      if (valueStatus == 2) {
        BlocProvider.of<ApprovalCubit>(context).approval(context, valueStatus, controllerFeedback.text);
      } else {
        BlocProvider.of<ApprovalCubit>(context).approval(context, valueStatus, "-");
      }
    }
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      controllerNama = TextEditingController(text: namaApproval);
      controllerTanggal = TextEditingController(text: tanggalApproval);
      controllerKeterangan = TextEditingController(text: keteranganApproval);
    });
  }

  InputDecoration _inputDecoration({
    String? hintText,
    IconData? prefixIcon,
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
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: synergyTextMuted) : null,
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
          'Detail Approval',
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<ApprovalCubit, ApprovalState>(
        listener: (context, state) {
          if (state is ApprovalLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is ApprovalFailed) {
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
          if (state is ApprovalLoaded) {
            Navigator.of(context).pop();
            MyDialog.dialogSuccess(context, "Successfully !", onPressedOk: () {
              Navigator.of(context).pop();
              if (menuApproval == "cuti") {
                BlocProvider.of<GetCutiCubit>(context).getCutiKepalaBagian(context);
              } else if (menuApproval == "izin") {
                BlocProvider.of<GetIzinCubit>(context).getizinKepalaBagian(context);
              } else if (menuApproval == "lembur") {
                BlocProvider.of<GetLemburCubit>(context).getLemburKepalaBagian(context);
              }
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
                          child: const Icon(Icons.fact_check_rounded, size: 20, color: synergyPurple),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Verifikasi Pengajuan",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 16,
                                color: synergyTextPrimary,
                              ),
                            ),
                            Text(
                              "Tinjau data dan tentukan status persetujuan",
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
                      "Nama Pegawai",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      readOnly: true,
                      controller: controllerNama,
                      style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(prefixIcon: Icons.person_outline_rounded),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Kolom tidak boleh kosong";
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Tanggal",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      readOnly: true,
                      controller: controllerTanggal,
                      style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(prefixIcon: Icons.calendar_today_rounded),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Kolom tidak boleh kosong";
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
                      readOnly: true,
                      controller: controllerKeterangan,
                      maxLines: 3,
                      style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                      decoration: _inputDecoration(),
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Kolom tidak boleh kosong";
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Status",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField(
                      hint: const Text(
                        "Pilih Kategori Status",
                        style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextMuted),
                      ),
                      borderRadius: BorderRadius.circular(14),
                      isExpanded: true,
                      decoration: _inputDecoration(),
                      value: valueStatus,
                      items: listStatus.map((e) {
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
                          valueStatus = value;
                          if (valueStatus == 1) {
                            controllerFeedback.clear();
                          }
                        });
                      },
                      validator: (value) {
                        if (value == null || value.toString().isEmpty) {
                          return 'Status wajib dipilih';
                        }
                        return null;
                      },
                    ),
                    if (valueStatus == 2) ...[
                      const SizedBox(height: 18),
                      const Text(
                        "Feedback",
                        style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: controllerFeedback,
                        maxLines: 4,
                        style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                        decoration: _inputDecoration(hintText: "Tuliskan alasan penolakan"),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Kolom tidak boleh kosong";
                          }
                          return null;
                        },
                      ),
                    ],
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
                          "Simpan Keputusan",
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
