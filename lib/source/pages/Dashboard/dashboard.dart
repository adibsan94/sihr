part of '../index.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  final iconList = <IconData>[
    FontAwesomeIcons.home,
    FontAwesomeIcons.receipt,
  ];
  

  var widgets = [const HomeScreen(), const DataAbsensiScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: synergyBg,
      body: widgets.elementAt(selectedIndex),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: synergyPurple.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          backgroundColor: synergyPurple,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(60)),
          onPressed: () async {
            final granted = await BlocProvider.of<CheckPermissionCubit>(context).checkPermissionGranted(context);
            if (!mounted || !granted) return;
            final isLocationEnabled = await Geolocator.isLocationServiceEnabled();
            if (!mounted) return;
            if (!isLocationEnabled) {
              MyDialog.dialogInfo(
                context,
                "Lokasi (GPS) tidak aktif. Aktifkan lokasi terlebih dahulu?",
                () {},
                () async {
                  await Geolocator.openLocationSettings();
                },
              );
              return;
            }
            Navigator.pushNamed(context, absensiScreen);
          },
          child: const Icon(FontAwesomeIcons.fingerprint, color: Colors.white),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AnimatedBottomNavigationBar.builder(
        itemCount: iconList.length,
        tabBuilder: (int index, bool isActive) {
          final color = isActive ? synergyPurple : synergyTextMuted;
          return Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(iconList[index], size: 22, color: color),
              const SizedBox(height: 4),
              if (index == 0)
                Text(
                  'Home',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontFamily: isActive ? 'JakartaSansBold' : 'JakartaSansMedium',
                  ),
                ),
              if (index == 1)
                Text(
                  'Data Absensi',
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontFamily: isActive ? 'JakartaSansBold' : 'JakartaSansMedium',
                  ),
                ),
            ],
          );
        },
        backgroundColor: Colors.white,
        activeIndex: selectedIndex,
        splashColor: synergyPurpleLight,
        notchSmoothness: NotchSmoothness.softEdge,
        gapLocation: GapLocation.center,
        shadow: BoxShadow(
          color: const Color(0xFF111126).withOpacity(0.06),
          blurRadius: 20,
          offset: const Offset(0, -4),
        ),
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
      ),
    );
  }
}
