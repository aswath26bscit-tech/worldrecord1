import 'package:material_ui/material_ui.dart';

import 'models/announcement_models.dart';
import 'models/fire_alert_models.dart';
import 'models/incident_report_models.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/safe_exit_map_screen.dart';
import 'screens/safety_checklist_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  ThemeMode _themeMode = ThemeMode.light;
  int _selectedIndex = 0;
  List<FireAlert> _fireAlerts = buildSeedFireAlerts();
  List<EmergencyIncidentReport> _incidentReports = buildSeedIncidentReports();
  List<EmergencyAnnouncement> _announcements = buildSeedAnnouncements();

  void _postAnnouncement(EmergencyAnnouncement announcement) {
    setState(() {
      _announcements = [announcement, ..._announcements];
    });
  }

  void _toggleAnnouncementPin(String id) {
    setState(() {
      _announcements = _announcements.map((a) {
        if (a.id != id) return a;
        return a.copyWith(pinned: !a.pinned);
      }).toList();
    });
  }

  void _toggleAnnouncementRead(String id) {
    setState(() {
      _announcements = _announcements.map((a) {
        if (a.id != id) return a;
        return a.copyWith(read: !a.read);
      }).toList();
    });
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void _toggleAlertAcknowledge(String id) {
    setState(() {
      _fireAlerts = _fireAlerts.map((alert) {
        if (alert.id != id) return alert;
        return alert.copyWith(acknowledged: !alert.acknowledged);
      }).toList();
    });
  }

  void _broadcastAlert(FireAlert alert) {
    setState(() {
      _fireAlerts = [alert, ..._fireAlerts];
    });
  }

  void _submitIncidentReport(
    EmergencyIncidentReport report, {
    required bool broadcastAlert,
  }) {
    setState(() {
      _incidentReports = [report, ..._incidentReports];
      if (broadcastAlert) {
        _fireAlerts = [
          FireAlert(
            id: 'FA-${DateTime.now().millisecondsSinceEpoch % 10000}',
            title: report.title,
            location: report.location,
            message: report.description,
            severity: report.priority == ReportPriority.critical
                ? AlertSeverity.critical
                : AlertSeverity.warning,
            timestamp: 'Just now',
          ),
          ..._fireAlerts,
        ];
      }
    });
  }

  void _updateReportStatus(String id, ReportStatus status) {
    setState(() {
      _incidentReports = _incidentReports.map((report) {
        if (report.id != id) return report;
        return report.copyWith(status: status);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;
    final destinations = <Widget>[
      DashboardScreen(
        isDarkMode: isDarkMode,
        onToggleTheme: _toggleTheme,
        onNavigateToChecklist: () => setState(() => _selectedIndex = 1),
        onNavigateToMap: () => setState(() => _selectedIndex = 2),
        onNavigateToGuide: () => setState(() => _selectedIndex = 3),
        fireAlerts: _fireAlerts,
        onToggleAlertAcknowledge: _toggleAlertAcknowledge,
        onBroadcastAlert: _broadcastAlert,
        incidentReports: _incidentReports,
        onSubmitReport: _submitIncidentReport,
        announcements: _announcements,
        onPostAnnouncement: _postAnnouncement,
        onToggleAnnouncementPin: _toggleAnnouncementPin,
        onToggleAnnouncementRead: _toggleAnnouncementRead,
      ),
      const SafetyChecklistScreen(),
      const SafeExitMapScreen(),
      GuideScreen(
        fireAlerts: _fireAlerts,
        onToggleAlertAcknowledge: _toggleAlertAcknowledge,
        onBroadcastAlert: _broadcastAlert,
        incidentReports: _incidentReports,
        onSubmitReport: _submitIncidentReport,
        onUpdateReportStatus: _updateReportStatus,
        onNavigateToMap: () => setState(() => _selectedIndex = 2),
        announcements: _announcements,
        onPostAnnouncement: _postAnnouncement,
        onToggleAnnouncementPin: _toggleAnnouncementPin,
        onToggleAnnouncementRead: _toggleAnnouncementRead,
      ),
    ];

    return MaterialApp(
      title: 'OfficeExit Dashboard',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: IndexedStack(index: _selectedIndex, children: destinations),
          ),
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isDarkMode ? const Color(0xFF243041) : const Color(0xFFE2E8F0),
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.fact_check_outlined),
                  selectedIcon: Icon(Icons.fact_check_rounded),
                  label: 'Checklists',
                ),
                NavigationDestination(
                  icon: Icon(Icons.map_outlined),
                  selectedIcon: Icon(Icons.map_rounded),
                  label: 'Exit Map',
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book_rounded),
                  label: 'Guide',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
