import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _checkedThisSession = false;

  static final List<Map<String, String>> appAlerts = [
    {
      'title': '⏰ Stipendium Hungaricum Deadline Approaching',
      'body': 'Deadline: 15 Jan 2027 • Apply via HEC e-Portal & Tempus Foundation.',
      'time': 'Upcoming Deadline',
    },
    {
      'title': '🎓 New Scholarship Open: Türkiye Bursları 2027',
      'body': 'Fully funded BS, MS & PhD applications opening on turkiyeburslari.gov.tr.',
      'time': 'New Announcement',
    },
  ];

  static final List<Map<String, dynamic>> _trackedDeadlines = [
    {
      'id': 'hungaricum_2027',
      'title': 'Stipendium Hungaricum Scholarship',
      'deadline': DateTime(2027, 1, 15),
      'portal': 'HEC Pakistan & Tempus Foundation',
    },
    {
      'id': 'turkiye_2027',
      'title': 'Türkiye Bursları Scholarship',
      'deadline': DateTime(2027, 2, 20),
      'portal': 'turkiyeburslari.gov.tr',
    },
    {
      'id': 'csc_china_2027',
      'title': 'CSC China Government Scholarship',
      'deadline': DateTime(2027, 2, 15),
      'portal': 'campuschina.org & HEC',
    },
  ];

  static Future<void> init() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(settings: settings);

    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();

    _listenForNewScholarships();
  }

  static Future<void> checkUpcomingDeadlines({bool forceNotify = false}) async {
    if (_checkedThisSession && !forceNotify) return;
    _checkedThisSession = true;

    final now = DateTime.now();
    for (final item in _trackedDeadlines) {
      final DateTime deadline = item['deadline'] as DateTime;
      final int daysLeft = deadline.difference(now).inDays;

      if (daysLeft >= 0 && daysLeft <= 35) {
        final title = '⏰ Deadline in $daysLeft Days: ${item['title']}';
        final body =
            'Last date: ${deadline.day}/${deadline.month}/${deadline.year} • Apply via ${item['portal']}.';
        await showNotification(title: title, body: body, tag: 'Deadline Alert');
        if (!forceNotify) break;
      }
    }
  }

  static void _listenForNewScholarships() {
    FirebaseFirestore.instance
        .collection('scholarships_announcements')
        .snapshots()
        .listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          final data = change.doc.data();
          if (data != null && data['title'] != null) {
            showNotification(
              title: '🎓 New Scholarship: ${data['title']}',
              body: data['summary']?.toString() ??
                  'New international scholarship announced. Tap to view details.',
              tag: 'New Scholarship',
            );
          }
        }
      }
    }, onError: (_) {});
  }

  static Future<void> showNotification({
    required String title,
    required String body,
    String tag = 'Scholarship Alert',
  }) async {
    final alreadyExists = appAlerts.any((a) => a['title'] == title);
    if (!alreadyExists) {
      appAlerts.insert(0, {
        'title': title,
        'body': body,
        'time': tag,
      });
    }

    const androidDetails = AndroidNotificationDetails(
      'abrovia_scholarships',
      'Scholarship Deadlines & New Grants',
      channelDescription:
          'Alerts when scholarship deadlines approach or new scholarships open',
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      id: title.hashCode,
      title: title,
      body: body,
      notificationDetails: details,
    );
  }
}
