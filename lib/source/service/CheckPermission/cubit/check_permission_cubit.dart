import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:location/location.dart' as loc;
import 'package:permission_handler/permission_handler.dart';
import 'package:sihr/source/env/env.dart';
import 'package:sihr/source/widget/customDialog.dart';
import 'package:sihr/source/widget/widgetCheckPermision.dart';

part 'check_permission_state.dart';

class CheckPermissionCubit extends Cubit<CheckPermissionState> {
  CheckPermissionCubit() : super(CheckPermissionInitial());

  Future<bool> checkPermissionGranted(BuildContext context) async {
    locationPermission = await Permission.location.status;
    cameraPermission = await Permission.camera.status;
    print(locationPermission);
    print(cameraPermission);
    if (locationPermission!.isGranted && cameraPermission!.isGranted) {
      return true;
    }

    if (!context.mounted) return false;
    await showModalBottomSheet(
      context: context,
      isDismissible: true,
      builder: (sheetContext) {
        return CheckPermissionView(onPermissionRequest: () async {
          locationPermission = await Permission.location.request();
          cameraPermission = await Permission.camera.request();
          if (locationPermission!.isPermanentlyDenied || cameraPermission!.isPermanentlyDenied) {
            await openAppSettings();
            locationPermission = await Permission.location.status;
            cameraPermission = await Permission.camera.status;
          }
          if (sheetContext.mounted) {
            Navigator.pop(sheetContext);
          }
        }, onCancel: () {
          Navigator.pop(sheetContext);
        });
      },
    );

    locationPermission = await Permission.location.status;
    cameraPermission = await Permission.camera.status;
    if (locationPermission!.isGranted) {
      await _requestLocationServiceSilent();
    }
    return locationPermission!.isGranted && cameraPermission!.isGranted;
  }

  Future<bool> _requestLocationServiceSilent() async {
    bool isEnabled = await Geolocator.isLocationServiceEnabled();
    if (isEnabled) return true;
    try {
      final location = loc.Location();
      isEnabled = await location.requestService();
    } catch (_) {
      isEnabled = await Geolocator.isLocationServiceEnabled();
    }
    return isEnabled;
  }

  Future<bool> ensureLocationServiceEnabled(BuildContext context) async {
    final isEnabled = await _requestLocationServiceSilent();

    if (isEnabled) return true;
    if (!context.mounted) return false;

    MyDialog.dialogInfo(
      context,
      "Lokasi (GPS) tidak aktif. Aktifkan lokasi terlebih dahulu?",
      () {},
      () async {
        await Geolocator.openLocationSettings();
      },
    );
    return false;
  }
}
