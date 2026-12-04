part of '../index.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  void logout() {
    MyDialog.dialogInfo(context, "Apakah anda ingin keluar ?", () {}, () {
      BlocProvider.of<AuthCubit>(context).logout(context);
    });
  }

  void cekcv(id) async {
    if (!await launchUrl(Uri.parse("https://hris.rsuumc.com/pegawai/$id"))) {
      throw Exception('Could not launch "https://hris.rsuumc.com/pegawai/$id"');
    }
  }

  Future<void> _refresh() async {
    BlocProvider.of<GetPegawaiCubit>(context).getPegawai(context);
    await Future.delayed(const Duration(milliseconds: 600));
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<GetPegawaiCubit>(context).getPegawai(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: synergyBg,
      appBar: AppBar(
        backgroundColor: hijau,
        surfaceTintColor: hijau,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Profile",
          style: TextStyle(
            fontFamily: 'JakartaSansBold',
            fontSize: 18,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: _refresh,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.refresh_rounded, size: 20, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<GetPegawaiCubit, GetPegawaiState>(
          builder: (context, state) {
            if (state is GetPegawaiLoading) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(child: Skeleton.skeleton2(width: 110, height: 110)),
                  const SizedBox(height: 20),
                  SizedBox(height: 220, child: Skeleton.skeleton1()),
                  const SizedBox(height: 16),
                  SizedBox(height: 56, child: Skeleton.skeleton1()),
                ],
              );
            }
            if (state is GetPegawaiLoaded == false) {
              return const SizedBox.shrink();
            }

            var data = (state as GetPegawaiLoaded).model;
            final pegawai = data?.data;
            final String foto = pegawai?.foto ?? "";
            final String nama = pegawai?.nama ?? "-";
            final String email = pegawai?.users?.email ?? "-";
            final String hp = pegawai?.hp ?? "-";
            final String jenisKelamin = pegawai?.jenisKelamin == "L" ? "Laki-laki" : "Perempuan";
            final String tglLahir = pegawai?.tglLahir ?? "-";
            final String fallbackAsset = pegawai?.jenisKelamin == "L" ? "assets/images/male.png" : "assets/images/avatar.png";

            return RefreshIndicator(
              color: synergyPurple,
              onRefresh: _refresh,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [hijau, hijauDark],
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(28),
                        bottomRight: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: synergyPurpleLight,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.15),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: foto.isNotEmpty
                                ? Image.network(
                                    foto,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Image.asset(fallbackAsset, fit: BoxFit.cover),
                                  )
                                : Image.asset(fallbackAsset, fit: BoxFit.cover),
                          ),
                        ),
                        const SizedBox(height: 14),
                        AutoSizeText(
                          nama,
                          maxLines: 1,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'JakartaSansBold',
                            fontSize: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'JakartaSansMedium',
                            fontSize: 13,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(radius: 4, backgroundColor: synergyEmerald),
                              SizedBox(width: 6),
                              Text(
                                "Pegawai Aktif",
                                style: TextStyle(
                                  fontFamily: 'JakartaSansSemiBold',
                                  fontSize: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: synergyBorder),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF111126).withValues(alpha: 0.04),
                                blurRadius: 16,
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
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: synergyPurpleLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(Icons.person_outline_rounded, size: 20, color: synergyPurple),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    "Informasi Pribadi",
                                    style: TextStyle(
                                      fontFamily: 'JakartaSansBold',
                                      fontSize: 16,
                                      color: synergyTextPrimary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _ProfileInfoTile(
                                icon: Icons.email_outlined,
                                label: "Alamat Email",
                                value: email,
                              ),
                              const Divider(height: 20, color: synergyBorder),
                              _ProfileInfoTile(
                                icon: Icons.badge_outlined,
                                label: "Nama Lengkap",
                                value: nama,
                              ),
                              const Divider(height: 20, color: synergyBorder),
                              _ProfileInfoTile(
                                icon: Icons.phone_outlined,
                                label: "Nomor Ponsel",
                                value: hp,
                              ),
                              const Divider(height: 20, color: synergyBorder),
                              _ProfileInfoTile(
                                icon: pegawai?.jenisKelamin == "L" ? Icons.male_rounded : Icons.female_rounded,
                                label: "Jenis Kelamin",
                                value: jenisKelamin,
                              ),
                              const Divider(height: 20, color: synergyBorder),
                              _ProfileInfoTile(
                                icon: Icons.cake_outlined,
                                label: "Tanggal Lahir",
                                value: tglLahir,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, changePasswordScreen, arguments: {"email": email});
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: hijau,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: const Icon(Icons.lock_reset_rounded, size: 20),
                            label: const Text(
                              "Ganti Password",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 15,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: OutlinedButton.icon(
                            onPressed: logout,
                            style: OutlinedButton.styleFrom(
                              backgroundColor: const Color(0xFFFEF2F2),
                              foregroundColor: synergyRed,
                              side: const BorderSide(color: Color(0xFFFECACA)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: const Icon(Icons.logout_rounded, size: 20),
                            label: const Text(
                              "Keluar Akun",
                              style: TextStyle(
                                fontFamily: 'JakartaSansBold',
                                fontSize: 15,
                                color: synergyRed,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: synergyBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: synergyBorder),
          ),
          child: Icon(icon, size: 18, color: synergyTextMuted),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'JakartaSansMedium',
                  fontSize: 11,
                  color: synergyTextMuted,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontFamily: 'JakartaSansSemiBold',
                  fontSize: 14,
                  color: synergyTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
