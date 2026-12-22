import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../modeles/produit.dart';
import '../outils/outils_dates.dart';

// Fonctionnalité native : notifications du téléphone
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'peremption',                       // identifiant du canal
      'Péremption des produits',          // nom visible dans les paramètres Android
      channelDescription: 'Alertes avant la date de péremption',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  // À appeler une fois au démarrage (dans main.dart)
  static Future<void> initialiser() async {
    tz.initializeTimeZones();
    const reglages = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await _plugin.initialize(reglages);

    // Android 13+ : demande l'autorisation d'afficher des notifications
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Programme un rappel [delaiJours] avant la péremption, à l'heure choisie
  static Future<void> programmer(Produit p,
      {required int delaiJours, required int heure, required int minute}) async {
    if (p.id == null) return;
    final jour = p.datePeremption.subtract(Duration(days: delaiJours));
    final moment = DateTime(jour.year, jour.month, jour.day, heure, minute);
    if (moment.isBefore(DateTime.now())) return; // moment déjà passé : rien à programmer

    await _plugin.zonedSchedule(
      p.id!,
      '⏰ ${p.nom}',
      _message(p, delaiJours),
      tz.TZDateTime.from(moment, tz.UTC), // même instant, exprimé en UTC
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static String _message(Produit p, int delaiJours) {
    final date = OutilsDates.courte(p.datePeremption);
    if (delaiJours <= 1) return 'Expire demain ($date). Pensez à le consommer ou à le vendre !';
    return 'Expire dans $delaiJours jours ($date). Voir les propositions dans FrigoZéro.';
  }

  // Mode démo : notification affichée 30 secondes plus tard (application ouverte)
  static Future<void> demo(Produit? p) async {
    await Future.delayed(const Duration(seconds: 30));
    await _plugin.show(
      9999,
      p != null ? '⏰ ${p.nom}' : '⏰ FrigoZéro',
      p != null
          ? 'Expire le ${OutilsDates.courte(p.datePeremption)}. Voir les propositions dans FrigoZéro.'
          : 'Ceci est une notification de démonstration.',
      _details,
    );
  }

  static Future<void> annuler(int id) => _plugin.cancel(id);

  static Future<void> toutAnnuler() => _plugin.cancelAll();
}