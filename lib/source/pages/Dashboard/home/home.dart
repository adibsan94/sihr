part of '../../index.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> key = GlobalKey();
  bool _hasUnreadNotif = true;

  Future handleCheck() async {
    BlocProvider.of<CheckPermissionCubit>(context).checkPermissionGranted(context);
  }

  @override
  void initState() {
    super.initState();
    BlocProvider.of<AuthCubit>(context).session(context);

    // BlocProvider.of<GetPegawaiCubit>(context).getPegawai(context);
    // BlocProvider.of<GetSisaAbsenCubit>(context).getSisaAbsensi(context);
    // BlocProvider.of<JenisAbsenCubit>(context).getJenisAbsensi(context);
    // BlocProvider.of<GetShiftCubit>(context).getShift(context);
    WidgetsBinding.instance.addPostFrameCallback((context) {
      handleCheck();
    });
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 11) return "Selamat pagi 👋";
    if (hour < 15) return "Selamat siang 👋";
    if (hour < 18) return "Selamat sore 👋";
    return "Selamat malam 👋";
  }

  void _fetchHomeData(BuildContext context) {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    BlocProvider.of<GetPegawaiCubit>(context).getPegawai(context);
    BlocProvider.of<GetSisaAbsenCubit>(context).getSisaAbsensi(context);
    BlocProvider.of<JenisAbsenCubit>(context).getJenisAbsensi(context);
    BlocProvider.of<GetAbsensiCubit>(context).getAbsensi(context, today, today);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: key,
      backgroundColor: synergyBg,
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthLoaded) {
            _fetchHomeData(context);
          }
        },
        builder: (context, state) {
          if (state is AuthLoading) {
            return const Center(
              child: CircularProgressIndicator(color: synergyPurple),
            );
          }
          if (state is AuthLoaded == false) {
            return const Center(
              child: Text("Raga"),
            );
          }
          var load = (state as AuthLoaded).json;
          return SafeArea(
            child: RefreshIndicator(
              color: synergyPurple,
              onRefresh: () async {
                await Future.delayed(const Duration(seconds: 1));
                if (!context.mounted) return;
                _fetchHomeData(context);
              },
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.pushNamed(context, profileScreen),
                          child: Row(
                            children: [
                              BlocBuilder<GetPegawaiCubit, GetPegawaiState>(
                                builder: (context, pegawaiState) {
                                  String? fotoUrl;
                                  if (pegawaiState is GetPegawaiLoaded) {
                                    fotoUrl = pegawaiState.model?.data?.foto;
                                  }
                                  return Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: synergyPurpleLight,
                                      border: Border.all(color: synergyBorder, width: 1.5),
                                    ),
                                    child: ClipOval(
                                      child: (fotoUrl != null && fotoUrl.isNotEmpty)
                                          ? Image.network(
                                              fotoUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) => Image.asset("assets/images/avatar.png", fit: BoxFit.cover),
                                            )
                                          : Image.asset("assets/images/avatar.png", fit: BoxFit.cover),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _greetingText(),
                                      style: const TextStyle(
                                        fontFamily: 'JakartaSansMedium',
                                        fontSize: 12,
                                        color: synergyTextMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    AutoSizeText(
                                      load['username'] ?? '',
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontFamily: 'JakartaSansBold',
                                        color: synergyTextPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        children: [
                          _HeaderIconButton(
                            icon: Icons.person_outline_rounded,
                            onTap: () => Navigator.pushNamed(context, profileScreen),
                          ),
                          const SizedBox(width: 8),
                          _HeaderIconButton(
                            icon: Icons.notifications_none_rounded,
                            showBadge: _hasUnreadNotif,
                            onTap: () {
                              setState(() {
                                _hasUnreadNotif = false;
                              });
                              Navigator.pushNamed(context, newsScreen);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const WidgetCardHome(),
                  const SizedBox(height: 20),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AutoSizeText(
                        'Menu Utama',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'JakartaSansBold',
                          color: synergyTextPrimary,
                        ),
                        maxLines: 1,
                      ),
                      Text(
                        'Pusat Navigasi',
                        style: TextStyle(
                          fontSize: 12,
                          fontFamily: 'JakartaSansMedium',
                          color: synergyTextMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const WidgetMenuUtama(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool showBadge;

  const _HeaderIconButton({
    required this.icon,
    required this.onTap,
    this.showBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: synergyBorder),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF111126).withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20, color: synergyTextPrimary),
            if (showBadge)
              Positioned(
                top: 9,
                right: 9,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: synergyRed,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
