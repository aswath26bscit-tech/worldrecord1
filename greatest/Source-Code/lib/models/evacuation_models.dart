import 'package:material_ui/material_ui.dart';

enum EmergencyType {
  fire(
    label: 'Fire',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFE11D48),
    summary: 'Activate alarm, stay low under smoke, and exit via nearest stairwell.',
    steps: [
      'Trigger the nearest manual fire alarm pull station immediately.',
      'Stay low beneath smoke and test closed doors with the back of your hand before opening.',
      'Use designated fire stairwells only — never use elevators.',
      'Proceed calmly to your assigned outdoor assembly point and check in with your Floor Warden.',
    ],
    avoidNote: 'Do not stop to collect personal bags or re-enter the building until cleared by emergency services.',
  ),
  earthquake(
    label: 'Earthquake',
    icon: Icons.vibration_rounded,
    color: Color(0xFFD97706),
    summary: 'Drop, Cover, and Hold On until shaking stops, then evacuate safely.',
    steps: [
      'Drop to your hands and knees away from glass walls, shelves, and hanging fixtures.',
      'Take cover under a sturdy desk or table and protect your head and neck.',
      'Hold on until the shaking completely stops, then expect aftershocks.',
      'Once safe, exit via stairs watching for fallen debris and gather in the open assembly zone.',
    ],
    avoidNote: 'Do not run outside during active shaking or stand in doorways.',
  ),
  medical(
    label: 'Medical',
    icon: Icons.medical_services_rounded,
    color: Color(0xFF0D9488),
    summary: 'Call First Aid Lead, keep the area clear, and guide responders in.',
    steps: [
      'Assess scene safety first and alert the Security Desk or nearest First Aid Lead.',
      'Call local emergency services with exact building address, floor, and room number.',
      'Retrieve the nearest AED / first aid kit located beside the central elevator lobby.',
      'Assign one colleague to wait at the main entrance to escort paramedics directly.',
    ],
    avoidNote: 'Do not move an injured person unless they are in immediate danger.',
  ),
  powerOutage(
    label: 'Power Outage',
    icon: Icons.power_off_rounded,
    color: Color(0xFF4F46E5),
    summary: 'Use emergency lighting, secure active work, and follow warden instructions.',
    steps: [
      'Remain calm at your desk while backup generator and emergency strip lights engage.',
      'Use your phone flashlight carefully to avoid glare in dark corridors or stairwells.',
      'If evacuation is announced, move steadily along illuminated green exit signs.',
      'Check if anyone is trapped in an elevator and notify Facilities immediately.',
    ],
    avoidNote: 'Do not use open flames or lighters for illumination inside the office.',
  ),
  security(
    label: 'Security',
    icon: Icons.shield_rounded,
    color: Color(0xFF1E3A5F),
    summary: 'Move away from threat, lock down if unable to exit, and silence devices.',
    steps: [
      'If a safe exit path is clear, leave immediately via the farthest stairwell and leave belongings.',
      'If evacuation is unsafe, move into the nearest lockable room away from windows.',
      'Lock or barricade the door, turn off lights, and set phones to silent mode.',
      'Contact Security or emergency services silently via text/message when safe.',
    ],
    avoidNote: 'Do not open a locked door until verified emergency personnel confirm all-clear.',
  );

  const EmergencyType({
    required this.label,
    required this.icon,
    required this.color,
    required this.summary,
    required this.steps,
    required this.avoidNote,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String summary;
  final List<String> steps;
  final String avoidNote;
}

class AssemblyPoint {
  const AssemblyPoint({
    required this.name,
    required this.zone,
    required this.floorsAssigned,
    required this.walkTime,
    required this.capacity,
    required this.landmark,
    required this.wardenName,
    required this.wardenExt,
    required this.accentColor,
  });

  final String name;
  final String zone;
  final String floorsAssigned;
  final String walkTime;
  final String capacity;
  final String landmark;
  final String wardenName;
  final String wardenExt;
  final Color accentColor;
}

enum ContactCategory {
  urgent('Urgent'),
  safety('Safety'),
  facilities('Facilities');

  const ContactCategory(this.label);

  final String label;
}

class EmergencyContact {
  const EmergencyContact({
    required this.role,
    required this.name,
    required this.phone,
    required this.location,
    required this.availability,
    required this.category,
    required this.icon,
    required this.color,
  });

  final String role;
  final String name;
  final String phone;
  final String location;
  final String availability;
  final ContactCategory category;
  final IconData icon;
  final Color color;
}

class EvacuationChecklistItem {
  const EvacuationChecklistItem({
    required this.id,
    required this.title,
    required this.detail,
    this.checked = false,
  });

  final String id;
  final String title;
  final String detail;
  final bool checked;

  EvacuationChecklistItem copyWith({bool? checked}) {
    return EvacuationChecklistItem(
      id: id,
      title: title,
      detail: detail,
      checked: checked ?? this.checked,
    );
  }
}

const List<AssemblyPoint> seedAssemblyPoints = [
  AssemblyPoint(
    name: 'North Courtyard Plaza',
    zone: 'Zone A — Primary',
    floorsAssigned: 'Floors 1–3',
    walkTime: '2 min walk',
    capacity: '180 people',
    landmark: 'Beside main flagpole, 55 m north of Reception glass doors',
    wardenName: 'Arjun Nair',
    wardenExt: 'Ext. 2140',
    accentColor: Color(0xFF0D9488),
  ),
  AssemblyPoint(
    name: 'South Parking Bay',
    zone: 'Zone B — Secondary',
    floorsAssigned: 'Floors 4–6',
    walkTime: '3 min walk',
    capacity: '240 people',
    landmark: 'Open EV parking row opposite Gate 2 security booth',
    wardenName: 'Divya Sharma',
    wardenExt: 'Ext. 2195',
    accentColor: Color(0xFF2B4C7E),
  ),
  AssemblyPoint(
    name: 'East Garden Lawn',
    zone: 'Zone C — Visitors & Overflow',
    floorsAssigned: 'Lobby & Guests',
    walkTime: '2 min walk',
    capacity: '120 people',
    landmark: 'Shaded pergola walkway past East Fire Exit Door',
    wardenName: 'Meera Krishnan',
    wardenExt: 'Ext. 2012',
    accentColor: Color(0xFF4F46E5),
  ),
];

const List<EmergencyContact> seedEmergencyContacts = [
  EmergencyContact(
    role: 'Emergency Dispatch',
    name: 'Unified National Helpline',
    phone: '112',
    location: 'Direct external emergency line',
    availability: '24/7',
    category: ContactCategory.urgent,
    icon: Icons.call_rounded,
    color: Color(0xFFE11D48),
  ),
  EmergencyContact(
    role: 'Fire Brigade',
    name: 'City Fire & Rescue',
    phone: '101',
    location: 'Direct external fire dispatch',
    availability: '24/7',
    category: ContactCategory.urgent,
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFDC2626),
  ),
  EmergencyContact(
    role: 'Ambulance Service',
    name: 'Emergency Medical Response',
    phone: '108',
    location: 'Direct external ambulance line',
    availability: '24/7',
    category: ContactCategory.urgent,
    icon: Icons.medical_services_rounded,
    color: Color(0xFF0D9488),
  ),
  EmergencyContact(
    role: 'Police Control',
    name: 'Local Police Helpline',
    phone: '100',
    location: 'Direct external security line',
    availability: '24/7',
    category: ContactCategory.urgent,
    icon: Icons.local_police_rounded,
    color: Color(0xFF1E3A5F),
  ),
  EmergencyContact(
    role: 'Building Security Desk',
    name: 'Main Control Room',
    phone: 'Ext. 1001',
    location: 'Ground Floor Main Lobby',
    availability: '24/7',
    category: ContactCategory.safety,
    icon: Icons.security_rounded,
    color: Color(0xFF2B4C7E),
  ),
  EmergencyContact(
    role: 'Chief Fire Warden',
    name: 'Arjun Nair',
    phone: 'Ext. 2140',
    location: 'Floor 3 • West Wing',
    availability: 'On-site',
    category: ContactCategory.safety,
    icon: Icons.campaign_rounded,
    color: Color(0xFFD97706),
  ),
  EmergencyContact(
    role: 'First Aid & AED Lead',
    name: 'Dr. Kavya Rao',
    phone: 'Ext. 2208',
    location: 'Floor 2 • Wellness Room',
    availability: 'On-site',
    category: ContactCategory.safety,
    icon: Icons.health_and_safety_rounded,
    color: Color(0xFF0D9488),
  ),
  EmergencyContact(
    role: 'Facilities & Power',
    name: 'Ramesh Iyer',
    phone: 'Ext. 1805',
    location: 'Basement B1 • Utility Hub',
    availability: '24/7',
    category: ContactCategory.facilities,
    icon: Icons.engineering_rounded,
    color: Color(0xFF4F46E5),
  ),
  EmergencyContact(
    role: 'HR & Headcount Lead',
    name: 'Meera Krishnan',
    phone: 'Ext. 2012',
    location: 'Floor 1 • People Ops',
    availability: '9 AM–6 PM',
    category: ContactCategory.facilities,
    icon: Icons.badge_rounded,
    color: Color(0xFF0284C7),
  ),
];

List<EvacuationChecklistItem> buildSeedEvacuationChecklist() {
  return const [
    EvacuationChecklistItem(
      id: 'ev-1',
      title: 'Locate nearest stairwell exit',
      detail: 'Confirm both primary and backup stairwell doors are clear.',
    ),
    EvacuationChecklistItem(
      id: 'ev-2',
      title: 'Assist visitors & teammates',
      detail: 'Guide guests and anyone needing mobility support.',
    ),
    EvacuationChecklistItem(
      id: 'ev-3',
      title: 'Close doors behind you',
      detail: 'Slows smoke spread without locking colleagues inside.',
    ),
    EvacuationChecklistItem(
      id: 'ev-4',
      title: 'Leave heavy bags behind',
      detail: 'Take only essential ID or medication if immediately at hand.',
    ),
    EvacuationChecklistItem(
      id: 'ev-5',
      title: 'Check in at assembly point',
      detail: 'Report headcount to your assigned Floor Warden.',
    ),
  ];
}
