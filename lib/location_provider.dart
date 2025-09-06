import 'package:flutter/material.dart';

class LocationProvider extends ChangeNotifier {
  String _cityName = 'Bengaluru,india';

  String get cityName => _cityName;

  void updateCityName(String newCityName) {
    _cityName = newCityName;
    notifyListeners();
  }
}