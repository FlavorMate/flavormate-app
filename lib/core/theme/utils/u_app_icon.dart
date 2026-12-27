import 'package:flutter/services.dart';

class UAppIcon {
  /// Throws an exception if the icon can't be changed.
  static Future<void> changeIcon(AppIcon icon) async {
    const platform = MethodChannel('flavormate/icon');

    final response = await platform
        .invokeMethod('changeIcon', {
          'iconName': icon.value,
        })
        .timeout(const Duration(seconds: 5));

    if (response == false) throw Exception('Unknown icon: ${icon.value}');
  }
}

enum AppIcon {
  appIcon('AppIcon'),
  winter2025('Winter2025Icon'),
  spring2026('Spring2026Icon'),
  summer2026('Summer2026Icon'),
  autumn2026('Autumn2026Icon'),
  ;

  final String value;

  const AppIcon(this.value);
}
