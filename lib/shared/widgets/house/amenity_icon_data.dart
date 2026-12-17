import 'package:flutter/material.dart';

abstract final class AmenityIconData {
  static IconData forAmenity(String amenity) => switch (amenity.toLowerCase()) {
    'wi-fi' => Icons.wifi_rounded,
    'water included' => Icons.water_drop_outlined,
    'electricity included' => Icons.bolt_rounded,
    'aircon' => Icons.ac_unit_rounded,
    'parking' => Icons.local_parking_rounded,
    'laundry' => Icons.local_laundry_service_outlined,
    'cctv' => Icons.videocam_outlined,
    'kitchen' => Icons.kitchen_outlined,
    'study area' => Icons.menu_book_outlined,
    _ => Icons.check_circle_outline_rounded,
  };
}
