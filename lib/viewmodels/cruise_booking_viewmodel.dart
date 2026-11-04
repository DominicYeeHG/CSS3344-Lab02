import 'package:flutter/foundation.dart';

import '../models/cruise_destination.dart';

class CruiseBookingViewModel extends ChangeNotifier {
  final CruiseDestination destination = const CruiseDestination(
    name: 'Rajang River Express Cruise',
    location: 'Sibu Waterfront, Sarawak',
    description:
    'Experience Sibu along the Rajang River, the longest river in '
        'Malaysia. Enjoy the river views, local heritage, and the unique '
        'waterfront atmosphere of Sarawak.',
    imagePath: 'assets/images/rajang_river.jpg',
  );

  static const List<String> packages = [
    'Private River Cruise',
    'Sunset Cruise',
    'Sunrise Cruise',
    'Rural Cruise',
    'SMI Park Cruise',
  ];

  int _starCount = 43;
  bool _isStarred = false;
  DateTime? _visitDate;
  String _selectedPackage = packages.first;
  bool _isDarkMode = false;

  int get starCount => _starCount;
  bool get isStarred => _isStarred;
  DateTime? get visitDate => _visitDate;
  String get selectedPackage => _selectedPackage;
  bool get isDarkMode => _isDarkMode;

  void toggleStar() {
    _isStarred = !_isStarred;
    _starCount += _isStarred ? 1 : -1;
    notifyListeners();
  }

  void setVisitDate(DateTime date) {
    _visitDate = date;
    notifyListeners();
  }

  void setPackage(String package) {
    if (!packages.contains(package)) return;

    _selectedPackage = package;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }
}