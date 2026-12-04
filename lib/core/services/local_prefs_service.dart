import 'package:shared_preferences/shared_preferences.dart';

/// Which alerts the user wants. Saved on this device.
class NotificationPrefs {
  const NotificationPrefs({this.push = true, this.rent = true, this.news = true});

  final bool push;
  final bool rent;
  final bool news;

  NotificationPrefs copyWith({bool? push, bool? rent, bool? news}) => NotificationPrefs(
        push: push ?? this.push,
        rent: rent ?? this.rent,
        news: news ?? this.news,
      );
}

class LocalPrefsService {
  static const _push = 'notif_push';
  static const _rent = 'notif_rent';
  static const _news = 'notif_news';

  Future<NotificationPrefs> loadNotificationPrefs() async {
    final p = await SharedPreferences.getInstance();
    return NotificationPrefs(
      push: p.getBool(_push) ?? true,
      rent: p.getBool(_rent) ?? true,
      news: p.getBool(_news) ?? true,
    );
  }

  Future<void> saveNotificationPrefs(NotificationPrefs prefs) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_push, prefs.push);
    await p.setBool(_rent, prefs.rent);
    await p.setBool(_news, prefs.news);
  }
}
