import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sihr/source/env/env.dart';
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
    return locationPermission!.isGranted && cameraPermission!.isGranted;
  }
}
