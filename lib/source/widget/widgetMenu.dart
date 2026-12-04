import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sihr/source/env/env.dart';
import 'package:sihr/source/router/string.dart';
import 'package:sihr/source/service/pegawai/cubit/get_pegawai_cubit.dart';
import 'package:sihr/source/widget/skeleton.dart';
import 'package:url_launcher/url_launcher.dart';

class WidgetMenuUtama extends StatelessWidget {
  const WidgetMenuUtama({super.key});

  Future<void> cekcv(BuildContext context) async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    var idPegawai = pref.getString("id_pegawai");
    var token = pref.getString("token");
    final uri = Uri.parse("https://hris.rsuumc.com/pegawai/$idPegawai?token=$token");
    if (!await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Tidak dapat membuka halaman CV.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GetPegawaiCubit, GetPegawaiState>(
      builder: (context, state) {
        if (state is GetPegawaiLoading) {
          return Skeleton.skeleton1(height: 200);
        }
        if (state is GetPegawaiFailed || state is GetPegawaiLoaded == false) {
          return const SizedBox.shrink();
        }

        final items = <_MenuItemData>[
          _MenuItemData(
            title: 'Izin',
            assetPath: 'assets/images/izin.png',
            tileColor: synergyLavenderBg,
            onTap: () => Navigator.pushNamed(context, izinScreen),
          ),
          _MenuItemData(
            title: 'Lembur',
            assetPath: 'assets/images/visit.png',
            tileColor: synergyEmeraldBg,
            onTap: () => Navigator.pushNamed(context, lemburScreen),
          ),
          _MenuItemData(
            title: 'Cuti',
            assetPath: 'assets/images/cuti.png',
            tileColor: synergyAmberBg,
            onTap: () => Navigator.pushNamed(context, cutiScreen),
          ),
          _MenuItemData(
            title: 'Profile',
            assetPath: 'assets/images/male.png',
            tileColor: synergyBlueBg,
            onTap: () => Navigator.pushNamed(context, profileScreen),
          ),
          _MenuItemData(
            title: 'Berita',
            assetPath: 'assets/images/News.png',
            tileColor: synergyLavenderBg,
            onTap: () => Navigator.pushNamed(context, newsScreen),
          ),
          _MenuItemData(
            title: 'Pelatihan',
            assetPath: 'assets/images/Training.png',
            tileColor: synergyEmeraldBg,
            onTap: () => Navigator.pushNamed(context, pelatihanScreen),
          ),
          _MenuItemData(
            title: 'Log Book',
            assetPath: 'assets/images/GoodNotes.png',
            tileColor: synergyAmberBg,
            onTap: () => Navigator.pushNamed(context, logbookPerawatScreen),
          ),
          _MenuItemData(
            title: 'Slip Gaji',
            assetPath: 'assets/images/Money.png',
            tileColor: synergyBlueBg,
            onTap: () => Navigator.pushNamed(context, slipgajiScreen),
          ),
          _MenuItemData(
            title: 'CV Saya',
            assetPath: 'assets/images/CV.png',
            tileColor: synergyLavenderBg,
            onTap: () => cekcv(context),
          ),
          _MenuItemData(
            title: 'Approval',
            assetPath: 'assets/images/CheckFile.png',
            tileColor: synergyEmeraldBg,
            onTap: () => Navigator.pushNamed(context, approvalScreen),
          ),
        ];

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: synergyBorder),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF111126).withValues(alpha: 0.05),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              crossAxisSpacing: 8,
              mainAxisSpacing: 14,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.circular(14),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: item.tileColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.asset(item.assetPath, fit: BoxFit.contain),
                    ),
                    const SizedBox(height: 6),
                    AutoSizeText(
                      item.title,
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontFamily: 'JakartaSansMedium',
                        color: synergyTextPrimary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _MenuItemData {
  final String title;
  final String assetPath;
  final Color tileColor;
  final VoidCallback onTap;

  const _MenuItemData({
    required this.title,
    required this.assetPath,
    required this.tileColor,
    required this.onTap,
  });
}
