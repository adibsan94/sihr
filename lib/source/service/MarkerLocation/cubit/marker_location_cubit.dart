import 'package:bloc/bloc.dart';
import 'package:geocoding/geocoding.dart';
// import 'package:location/location.dart';
import 'package:meta/meta.dart';
import 'package:geolocator/geolocator.dart';
// import 'package:safe_device/safe_device.dart';

part 'marker_location_state.dart';

class MarkerLocationCubit extends Cubit<MarkerLocationState> {
  MarkerLocationCubit() : super(MarkerLocationInitial());

  // Location location = Location();
  // bool? serviceEnabled;
  // PermissionStatus? permissionGranted;
  // LocationData? locationData;
  bool? serviceEnabled;
  LocationPermission? permission;

  void getCurrentLocation() async {
    // bool isJailBroken = await SafeDevice.isJailBroken;
    // bool isRealDevice = await SafeDevice.isRealDevice;
    // bool isMockLocation = await SafeDevice.isMockLocation;
    // bool isSafeDevice = await SafeDevice.isSafeDevice;
    // print("jailbrokder: $isJailBroken");
    // print("realDevice: $isRealDevice");
    // print("mockLocation: $isMockLocation");
    // print("safeDevice: $isSafeDevice");
    // Test if location services are enabled.
    emit(MarkerLocationLoading());

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled!) {
      return Future.error('Location services are disabled.');
      // emit(MarkerLocationFailed(isMock: false, message: "Lokasi (GPS) tidak aktif. Mohon aktifkan lokasi terlebih dahulu."));
      // return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        emit(MarkerLocationFailed(
            isMock: false,
            message:
                "Izin lokasi ditolak. Mohon izinkan akses lokasi untuk melakukan absensi."));
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      emit(MarkerLocationFailed(
          isMock: false,
          message:
              "Izin lokasi ditolak permanen. Aktifkan izin lokasi di Pengaturan aplikasi."));
      return;
    }

    try {
      final location = await Geolocator.getCurrentPosition();
      print("isMock : ${location.isMocked}");
      if (location.isMocked == true) {
        emit(MarkerLocationFailed(
            isMock: true, message: "Maaf, fake gps terdeteksi"));
        return;
      }

      List<Placemark> placemarks = [const Placemark(street: "-", name: "-")];
      try {
        final result = await placemarkFromCoordinates(
            location.latitude, location.longitude);
        if (result.isNotEmpty) {
          placemarks = result;
        }
      } catch (_) {}

      emit(MarkerLocationLoaded(
          latitude: location.latitude,
          longitude: location.longitude,
          myPlacement: placemarks));
    } catch (e) {
      emit(MarkerLocationFailed(
          isMock: false,
          message:
              "Gagal mendapatkan lokasi. Pastikan GPS aktif dan coba lagi."));
    }
    // serviceEnabled = await location.serviceEnabled();
    // if (!serviceEnabled!) {
    //   serviceEnabled = await location.requestService();
    //   if (!serviceEnabled!) {
    //     return;
    //   }
    // }

    // permissionGranted = await location.hasPermission();
    // if (permissionGranted == PermissionStatus.denied) {
    //   permissionGranted = await location.requestPermission();
    //   if (permissionGranted != PermissionStatus.granted) {
    //     return;
    //   }
    // }

    // await location.getLocation().then((data) {
    //   print(data.isMock);
    //   print(data);
    //   emit(MarkerLocationLoaded(latitude: data.latitude, longitude: data.longitude));
    // });
  }
}
