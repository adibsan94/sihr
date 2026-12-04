part of '../../index.dart';

class SlipGajiScreen extends StatefulWidget {
  const SlipGajiScreen({super.key});

  @override
  State<SlipGajiScreen> createState() => _SlipGajiScreenState();
}

class _SlipGajiScreenState extends State<SlipGajiScreen> {
  var year, month, nameMonth;
  void selectMonth() {
    pickMonth(context).then((value) {
      if (value != null) {
        var monthFormat = DateFormat.MMMM().format(value);
        setState(() {
          month = value.toString().split(' ')[0].split('-')[1];
          year = value.toString().split(' ')[0].split('-')[0];
          nameMonth = monthFormat;
          BlocProvider.of<GetSlipGajiCubit>(context).getSlipGaji(month, year, context);
        });
      }
    });
  }

  void showSlipGaji(id) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? token = pref.getString("token");
    print("");
    print("https://hris.rsuumc.com/payroll/print-slip/$id?token=$token");
    print("");
    if (!await launchUrl(Uri.parse("https://hris.rsuumc.com/payroll/print-slip/$id?token=${token!}"))) {
      throw Exception('Could not launch URL');
    }
  }

  void downloadSlipGaji(data) async {
    final tempDir = await getTemporaryDirectory();
    final targetFileName = "SlipGaji-${data.pegawai.nama}-$nameMonth $year";

    const snackBars = SnackBar(content: Text('Loading...'));
    ScaffoldMessenger.of(context).showSnackBar(snackBars);

    String base64Logo = await assetImageToBase64('assets/images/copy.png');
    String base64LogoIcon = await assetImageToBase64('assets/images/logoapk.png');
    final generatedPdfFile = await HtmlToPdf.convertFromHtmlContent(
      htmlContent: SlipGaji.htmlSlipGaji(data, nameMonth, year, base64Logo, base64LogoIcon),
      printPdfConfiguration: PrintPdfConfiguration(
        targetDirectory: tempDir.path,
        targetName: targetFileName,
        printSize: PrintSize.A4,
        printOrientation: PrintOrientation.Portrait,
      ),
    );

    final pdfBytes = await generatedPdfFile.readAsBytes();
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: 'Simpan Slip Gaji',
      fileName: '$targetFileName.pdf',
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      bytes: pdfBytes,
    );

    if (await generatedPdfFile.exists()) {
      await generatedPdfFile.delete();
    }

    if (!mounted) return;
    if (savedPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download Slip Gaji dibatalkan')),
      );
      return;
    }

    const snackBar = SnackBar(content: Text('Success download Slip Gaji'));
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  Future<void> _refresh() async {
    if (month != null && year != null) {
      BlocProvider.of<GetSlipGajiCubit>(context).getSlipGaji(month, year, context);
      await Future.delayed(const Duration(milliseconds: 600));
    }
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
          "Slip Gaji",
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
              onTap: selectMonth,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: synergyPurpleLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_month_rounded, size: 18, color: synergyPurple),
                    SizedBox(width: 6),
                    Text(
                      "Bulan",
                      style: TextStyle(
                        fontFamily: 'JakartaSansBold',
                        fontSize: 12,
                        color: synergyPurple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<GetSlipGajiCubit, GetSlipGajiState>(
          listener: (context, state) {
            if (state is GetSlipGajiFailed) {
              var data = state.json;
              if (data == null) {
                MyDialog.dialogAlert(context, "Slip Gaji di bulan ini kosong");
              }
            }
          },
          builder: (context, state) {
            if (state is GetSlipGajiLoading) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(height: 150, child: Skeleton.skeleton1()),
                  const SizedBox(height: 12),
                  SizedBox(height: 160, child: Skeleton.skeleton1()),
                  const SizedBox(height: 12),
                  SizedBox(height: 140, child: Skeleton.skeleton1()),
                ],
              );
            }
            if (state is GetSlipGajiFailed) {
              var data = state.json;
              final String msg = data != null ? data['message'].toString() : "Slip Gaji di bulan ini kosong";
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: synergyBorder),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFEE2E2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.receipt_long_rounded, size: 30, color: synergyRed),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          msg,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 15,
                            color: synergyTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: selectMonth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hijau,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.calendar_month_rounded, size: 18),
                          label: const Text("Pilih Bulan Lain", style: TextStyle(fontFamily: 'JakartaSansBold')),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }
            if (state is GetSlipGajiLoaded == false) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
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
                          child: const Icon(Icons.receipt_long_rounded, size: 30, color: synergyPurple),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          "Pilih Periode Slip Gaji",
                          style: TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 16,
                            color: synergyTextPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "Pilih bulan dan tahun untuk melihat rincian pendapatan serta potongan gaji Anda",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'JakartaSansMedium',
                            fontSize: 13,
                            color: synergyTextMuted,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: selectMonth,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: hijau,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(Icons.calendar_month_rounded, size: 18),
                          label: const Text(
                            "Pilih Bulan",
                            style: TextStyle(fontFamily: 'JakartaSansBold', fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            var data = (state as GetSlipGajiLoaded).modelpayroll;
            final int totalPendapatan = (data!.payroll![0].pendapatan ?? 0).toInt();
            final int totalPotongan = (data.payroll![0].potongan ?? 0).toInt();
            final int totalBersih = totalPendapatan - totalPotongan;

            return Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    color: synergyPurple,
                    onRefresh: _refresh,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF132A1E), Color(0xFF00712D)],
                            ),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: [
                              BoxShadow(
                                color: hijau.withOpacity(0.22),
                                blurRadius: 18,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.16),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(radius: 4, backgroundColor: synergyEmerald),
                                        SizedBox(width: 6),
                                        Text(
                                          "SLIP GAJI",
                                          style: TextStyle(
                                            fontFamily: 'JakartaSansBold',
                                            fontSize: 10,
                                            letterSpacing: 0.6,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.16),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      "$nameMonth $year",
                                      style: const TextStyle(
                                        fontFamily: 'JakartaSansSemiBold',
                                        fontSize: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                data.pegawai.nama,
                                style: const TextStyle(
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                data.pegawai.jabatan,
                                style: TextStyle(
                                  fontFamily: 'JakartaSansMedium',
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                "TOTAL GAJI BERSIH",
                                style: TextStyle(
                                  fontFamily: 'JakartaSansSemiBold',
                                  fontSize: 10,
                                  letterSpacing: 0.6,
                                  color: Colors.white.withOpacity(0.75),
                                ),
                              ),
                              const SizedBox(height: 4),
                              AutoSizeText(
                                formatRupiah(totalBersih),
                                maxLines: 1,
                                style: const TextStyle(
                                  fontFamily: 'JakartaSansBold',
                                  fontSize: 28,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "PENDAPATAN",
                                            style: TextStyle(
                                              fontFamily: 'JakartaSansSemiBold',
                                              fontSize: 10,
                                              color: Colors.white.withOpacity(0.75),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          AutoSizeText(
                                            formatRupiah(totalPendapatan),
                                            maxLines: 1,
                                            style: const TextStyle(
                                              fontFamily: 'JakartaSansBold',
                                              fontSize: 13,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(width: 1, height: 28, color: Colors.white.withOpacity(0.2)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "POTONGAN",
                                            style: TextStyle(
                                              fontFamily: 'JakartaSansSemiBold',
                                              fontSize: 10,
                                              color: Colors.white.withOpacity(0.75),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          AutoSizeText(
                                            formatRupiah(totalPotongan),
                                            maxLines: 1,
                                            style: const TextStyle(
                                              fontFamily: 'JakartaSansBold',
                                              fontSize: 13,
                                              color: Color(0xFFFCA5A5),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SlipSectionCard(
                          title: "Pendapatan Gaji",
                          icon: Icons.trending_up_rounded,
                          iconBg: synergyEmeraldBg,
                          iconColor: synergyEmerald,
                          totalText: formatRupiah(totalPendapatan),
                          totalColor: synergyEmerald,
                          items: data.pendapatan!
                              .map((e) => MapEntry(e.komponenGaji!.namaKomponen!, formatRupiah(e.nilai!)))
                              .toList(),
                        ),
                        const SizedBox(height: 14),
                        _SlipSectionCard(
                          title: "Potongan Gaji",
                          icon: Icons.trending_down_rounded,
                          iconBg: const Color(0xFFFEE2E2),
                          iconColor: synergyRed,
                          totalText: formatRupiah(totalPotongan),
                          totalColor: synergyRed,
                          items: data.potongan!
                              .map((e) => MapEntry(e.komponenGaji!.namaKomponen!, formatRupiah(e.nilai!)))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: synergyBorder)),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => downloadSlipGaji(data),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hijau,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      icon: const Icon(Icons.download_rounded, size: 20),
                      label: const Text(
                        "Download Slip Gaji",
                        style: TextStyle(
                          fontFamily: 'JakartaSansBold',
                          fontSize: 15,
                          color: Colors.white,
                        ),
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

class _SlipSectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String totalText;
  final Color totalColor;
  final List<MapEntry<String, String>> items;

  const _SlipSectionCard({
    required this.title,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.totalText,
    required this.totalColor,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: synergyBorder),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF111126).withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'JakartaSansBold',
                    fontSize: 15,
                    color: synergyTextPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Text(
                "Tidak ada rincian",
                style: TextStyle(fontFamily: 'JakartaSansMedium', fontSize: 13, color: synergyTextMuted),
              ),
            )
          else
            ...items.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          fontFamily: 'JakartaSansMedium',
                          fontSize: 13,
                          color: synergyTextMuted,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      entry.value,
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
          const SizedBox(height: 6),
          const Divider(height: 1, color: synergyBorder),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Total",
                style: TextStyle(
                  fontFamily: 'JakartaSansBold',
                  fontSize: 14,
                  color: synergyTextPrimary,
                ),
              ),
              Text(
                totalText,
                style: TextStyle(
                  fontFamily: 'JakartaSansBold',
                  fontSize: 14,
                  color: totalColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
