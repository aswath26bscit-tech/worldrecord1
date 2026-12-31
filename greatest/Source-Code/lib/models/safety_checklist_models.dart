import 'package:material_ui/material_ui.dart';

enum SafetyCategory {
  exits('Exits', Icons.exit_to_app_rounded, Color(0xFF0D9488)),
  fireEquipment('Fire Gear', Icons.fire_extinguisher_rounded, Color(0xFFE11D48)),
  lighting('Lighting', Icons.lightbulb_rounded, Color(0xFFD97706)),
  signage('Signage', Icons.signpost_rounded, Color(0xFF4F46E5)),
  medical('Medical', Icons.medical_services_rounded, Color(0xFF0284C7));

  const SafetyCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

enum SafetyCheckStatus {
  pending('Pending', Color(0xFF64748B)),
  pass('Pass', Color(0xFF0D9488)),
  issue('Issue', Color(0xFFE11D48));

  const SafetyCheckStatus(this.label, this.color);

  final String label;
  final Color color;
}

class BuildingSafetyItem {
  const BuildingSafetyItem({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    this.status = SafetyCheckStatus.pending,
    this.note = '',
  });

  final String id;
  final String title;
  final String location;
  final SafetyCategory category;
  final SafetyCheckStatus status;
  final String note;

  BuildingSafetyItem copyWith({
    SafetyCheckStatus? status,
    String? note,
  }) {
    return BuildingSafetyItem(
      id: id,
      title: title,
      location: location,
      category: category,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }
}

List<BuildingSafetyItem> buildSeedBuildingSafetyChecklist() {
  return const [
    BuildingSafetyItem(
      id: 'bs-1',
      title: 'Emergency exit doors unobstructed',
      location: 'Floors 1–3 • All wings',
      category: SafetyCategory.exits,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-2',
      title: 'Panic bars & self-closing latches work',
      location: 'Stairwells A, B & C',
      category: SafetyCategory.exits,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-3',
      title: 'Stairwell landings clear of storage boxes',
      location: 'Floor 2 • East landing',
      category: SafetyCategory.exits,
      status: SafetyCheckStatus.issue,
      note: 'Two delivery cartons near landing door — Facilities notified.',
    ),
    BuildingSafetyItem(
      id: 'bs-4',
      title: 'Fire extinguishers in green pressure zone',
      location: 'All corridors & pantry',
      category: SafetyCategory.fireEquipment,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-5',
      title: 'Manual fire alarm pull stations accessible',
      location: 'Elevator lobbies & exits',
      category: SafetyCategory.fireEquipment,
      status: SafetyCheckStatus.pending,
    ),
    BuildingSafetyItem(
      id: 'bs-6',
      title: 'Sprinkler heads unobstructed (18" clearance)',
      location: 'Floor 3 • Server room & storage',
      category: SafetyCategory.fireEquipment,
      status: SafetyCheckStatus.pending,
    ),
    BuildingSafetyItem(
      id: 'bs-7',
      title: 'Illuminated green EXIT signs lit',
      location: 'All floor corridors',
      category: SafetyCategory.lighting,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-8',
      title: 'Backup stairwell emergency LEDs tested',
      location: 'Stairwells A, B & C',
      category: SafetyCategory.lighting,
      status: SafetyCheckStatus.pending,
    ),
    BuildingSafetyItem(
      id: 'bs-9',
      title: 'Evacuation floor maps posted & current',
      location: 'Near every lift core',
      category: SafetyCategory.signage,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-10',
      title: 'Outdoor assembly point signs visible',
      location: 'Zones A, B & C',
      category: SafetyCategory.signage,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-11',
      title: 'AED battery & electrode pads in date',
      location: 'Floor 1 lobby & Floor 2 wellness',
      category: SafetyCategory.medical,
      status: SafetyCheckStatus.pass,
    ),
    BuildingSafetyItem(
      id: 'bs-12',
      title: 'First aid kits sealed & stocked',
      location: 'Floors 1–3',
      category: SafetyCategory.medical,
      status: SafetyCheckStatus.pending,
    ),
  ];
}
