import 'package:flutter/material.dart';
import 'package:sihr/source/env/env.dart';

class MyDialog {
  static Future<void> dialogLoading(BuildContext context) {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  padding: const EdgeInsets.all(9),
                  decoration: const BoxDecoration(
                    color: synergyPurpleLight,
                    shape: BoxShape.circle,
                  ),
                  child: const CircularProgressIndicator(
                    color: hijau,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    "Mohon tunggu...",
                    style: TextStyle(
                      fontFamily: 'JakartaSansSemiBold',
                      fontSize: 15,
                      color: synergyTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> _showSynergyDialog({
    required BuildContext context,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String message,
    required String okLabel,
    Color okColor = hijau,
    VoidCallback? onPressedOk,
    String? cancelLabel,
    VoidCallback? onPressedCancel,
    bool barrierDismissible = true,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) {
        return PopScope(
          canPop: barrierDismissible,
          child: Dialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 30, color: iconColor),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'JakartaSansBold',
                      fontSize: 17,
                      color: synergyTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'JakartaSansMedium',
                      fontSize: 13.5,
                      height: 1.45,
                      color: synergyTextMuted,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      if (cancelLabel != null) ...[
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(dialogContext).pop();
                              onPressedCancel?.call();
                            },
                            style: OutlinedButton.styleFrom(
                              backgroundColor: synergyBg,
                              foregroundColor: synergyTextPrimary,
                              side: const BorderSide(color: synergyBorder),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: Text(
                              cancelLabel,
                              style: const TextStyle(fontFamily: 'JakartaSansSemiBold', fontSize: 14),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(dialogContext).pop();
                            onPressedOk?.call();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: okColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(
                            okLabel,
                            style: const TextStyle(fontFamily: 'JakartaSansBold', fontSize: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> dialogAlert(BuildContext context, dynamic message) {
    return _showSynergyDialog(
      context: context,
      icon: Icons.error_outline_rounded,
      iconBg: const Color(0xFFFEE2E2),
      iconColor: synergyRed,
      title: 'Perhatian',
      message: '$message',
      okLabel: 'Mengerti',
      okColor: synergyRed,
    );
  }

  static Future<void> dialogSuccess(BuildContext context, dynamic message, {VoidCallback? onPressedOk}) {
    return _showSynergyDialog(
      context: context,
      icon: Icons.check_circle_rounded,
      iconBg: synergyEmeraldBg,
      iconColor: synergyEmerald,
      title: 'Berhasil',
      message: '$message',
      okLabel: 'OK',
      okColor: hijau,
      onPressedOk: onPressedOk,
      barrierDismissible: false,
    );
  }

  static Future<void> dialogSuccess2(BuildContext context, dynamic message) {
    return dialogSuccess(context, message);
  }

  static Future<void> dialogAlert2(BuildContext context, dynamic message, {VoidCallback? onPressedOk}) {
    return _showSynergyDialog(
      context: context,
      icon: Icons.error_outline_rounded,
      iconBg: const Color(0xFFFEE2E2),
      iconColor: synergyRed,
      title: 'Perhatian',
      message: '$message',
      okLabel: 'OK',
      okColor: synergyRed,
      onPressedOk: onPressedOk,
      barrierDismissible: false,
    );
  }

  static Future<void> dialogInfo(
    BuildContext context,
    dynamic message,
    VoidCallback onPressedCancel,
    VoidCallback onPressedOk,
  ) {
    return _showSynergyDialog(
      context: context,
      icon: Icons.help_outline_rounded,
      iconBg: synergyPurpleLight,
      iconColor: synergyPurple,
      title: 'Konfirmasi',
      message: '$message',
      cancelLabel: 'Batal',
      onPressedCancel: onPressedCancel,
      okLabel: 'Ya, Lanjutkan',
      okColor: hijau,
      onPressedOk: onPressedOk,
    );
  }
}
