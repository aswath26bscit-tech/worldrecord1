import 'package:material_ui/material_ui.dart';

enum AnnouncementCategory {
  urgent('Urgent', Icons.priority_high_rounded, Color(0xFFE11D48)),
  drill('Drill', Icons.campaign_rounded, Color(0xFF4F46E5)),
  advisory('Advisory', Icons.info_outline_rounded, Color(0xFFD97706)),
  allClear('All Clear', Icons.verified_rounded, Color(0xFF0D9488));

  const AnnouncementCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class EmergencyAnnouncement {
  const EmergencyAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.timestamp,
    required this.category,
    this.pinned = false,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String author;
  final String timestamp;
  final AnnouncementCategory category;
  final bool pinned;
  final bool read;

  EmergencyAnnouncement copyWith({bool? pinned, bool? read}) {
    return EmergencyAnnouncement(
      id: id,
      title: title,
      body: body,
      author: author,
      timestamp: timestamp,
      category: category,
      pinned: pinned ?? this.pinned,
      read: read ?? this.read,
    );
  }
}

List<EmergencyAnnouncement> buildSeedAnnouncements() {
  return const [
    EmergencyAnnouncement(
      id: 'AN-103',
      title: 'Quarterly Fire Evacuation Drill — Friday 3:00 PM',
      body: 'All teams on Floors 1–3 should follow assigned Floor Wardens to Zone A or B. Target evacuation time: under 4 minutes.',
      author: 'Arjun Nair • Chief Warden',
      timestamp: 'Today, 09:30 AM',
      category: AnnouncementCategory.drill,
      pinned: true,
      read: false,
    ),
    EmergencyAnnouncement(
      id: 'AN-102',
      title: 'Floor 2 East Stairwell Inspection',
      body: 'Facilities is clearing two delivery cartons near the East landing. Use West Stairwell A as primary exit until confirmed clear.',
      author: 'Ramesh Iyer • Facilities',
      timestamp: 'Today, 11:10 AM',
      category: AnnouncementCategory.advisory,
      pinned: false,
      read: false,
    ),
    EmergencyAnnouncement(
      id: 'AN-101',
      title: 'Emergency Lighting Test Passed',
      body: 'All illuminated EXIT signs and stairwell backup LEDs passed the monthly 90-minute battery check with zero faults.',
      author: 'Building Security Desk',
      timestamp: 'Yesterday, 05:00 PM',
      category: AnnouncementCategory.allClear,
      pinned: false,
      read: true,
    ),
  ];
}
