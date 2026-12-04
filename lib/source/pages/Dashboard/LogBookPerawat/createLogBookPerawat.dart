part of '../../index.dart';

class CreateLogBookPerawatScreen extends StatefulWidget {
  const CreateLogBookPerawatScreen({super.key});

  @override
  State<CreateLogBookPerawatScreen> createState() => _CreateLogBookPerawatScreenState();
}

class _CreateLogBookPerawatScreenState extends State<CreateLogBookPerawatScreen> {
  final TextEditingController controllerTanggal = TextEditingController();
  final TextEditingController controllerJumlah = TextEditingController();
  final TextEditingController controllerKeterangan = TextEditingController();
  var valueMasterlogBook;
  var valuejenis;
  List jenislogbook = [
    {"value": "mandiri", "name": "Mandiri"},
    {"value": "supervisi", "name": "Supervisi"},
  ];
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

  void submit() {
    FocusScope.of(context).unfocus();
    if (formkey.currentState!.validate()) {
      BlocProvider.of<CreateLogBookPerawatCubit>(context)
          .createlogbook(context, controllerTanggal.text, controllerJumlah.text, valueMasterlogBook, controllerKeterangan.text, valuejenislogbook);
    }
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<MasterLogBookCubit>(context).getMasterLogBook(context);
  }

  @override
  void dispose() {
    controllerTanggal.dispose();
    controllerJumlah.dispose();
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
          "Buat Log Book",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: synergyTextPrimary,
          ),
        ),
      ),
      body: BlocListener<CreateLogBookPerawatCubit, CreateLogBookPerawatState>(
        listener: (context, state) {
          if (state is CreateLogBookPerawatLoading) {
            MyDialog.dialogLoading(context);
          }
          if (state is CreateLogBookPerawatFailed) {
            Navigator.of(context).pop();
            var data = state.json;
            var statusCode = state.statusCode;
            if (statusCode == 403) {
              MyDialog.dialogAlert2(context, "This user does not have access.", onPressedOk: () {
                Navigator.of(context).pop();
                BlocProvider.of<GetLogBookCubit>(context).getLogBook(context);
              });
            } else {
              MyDialog.dialogAlert(context, data['message'].toString());
            }
          }
          if (state is CreateLogBookPerawatLoaded) {
            Navigator.of(context).pop();
            var data = state.json;
            valuejenislogbook = null;
            MyDialog.dialogSuccess(context, data['message'].toString(), onPressedOk: () {
              Navigator.of(context).pop();
              BlocProvider.of<GetLogBookPerawatCubit>(context).getLogBookPerawat(context);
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
                          child: const Icon(Icons.menu_book_rounded, size: 20, color: synergyPurple),
                        ),
                        const SizedBox(width: 12),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Detail Log Book",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 16,
                                color: synergyTextPrimary,
                              ),
                            ),
                            Text(
                              "Lengkapi catatan kegiatan perawat",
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
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Kolom tidak boleh kosong";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      "Kategori",
                      style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                    ),
                    const SizedBox(height: 8),
                    BlocBuilder<MasterLogBookCubit, MasterLogBookState>(
                      builder: (context, state) {
                        if (state is MasterLogBookLoading || state is MasterLogBookLoaded == false) {
                          return TextFormField(
                            readOnly: true,
                            decoration: _inputDecoration(hintText: "Memuat kategori..."),
                          );
                        }
                        var data = (state as MasterLogBookLoaded).model;
                        return DropdownSearch(
                          popupProps: const PopupProps.menu(showSearchBox: true, fit: FlexFit.loose),
                          items: data!.dataMaster!.map((e) => e.namaLog).toList(),
                          dropdownDecoratorProps: DropDownDecoratorProps(
                            dropdownSearchDecoration: _inputDecoration(hintText: "Pilih Kategori"),
                          ),
                          onChanged: (value) {
                            setState(() {
                              data.dataMaster!.where((e) => e.namaLog == value).forEach((a) {
                                valueMasterlogBook = a.id;
                              });
                            });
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
                                "Jumlah",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: controllerJumlah,
                                textInputAction: TextInputAction.next,
                                style: const TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 14, color: synergyTextPrimary),
                                decoration: _inputDecoration(hintText: "Contoh: 1"),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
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
                                "Jenis",
                                style: TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 13, color: synergyTextPrimary),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField(
                                hint: const Text(
                                  "Pilih Jenis",
                                  style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 13, color: synergyTextMuted),
                                ),
                                borderRadius: BorderRadius.circular(14),
                                isExpanded: true,
                                decoration: _inputDecoration(),
                                value: valuejenis,
                                items: jenislogbook.map((e) {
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
                                    valuejenislogbook = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null || value.toString().isEmpty) {
                                    return 'Wajib dipilih';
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
                          "Simpan Log Book",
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
