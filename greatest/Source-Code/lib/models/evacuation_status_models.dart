import 'package:material_ui/material_ui.dart';

enum EvacuationMemberStatus {
  safe('Safe', Icons.check_circle_rounded, Color(0xFF0D9488)),
  evacuating('Evacuating', Icons.directions_run_rounded, Color(0xFF4F46E5)),
  needsAssist('Needs Assist', Icons.accessible_forward_rounded, Color(0xFFD97706)),
  unaccounted('Unaccounted', Icons.help_outline_rounded, Color(0xFFE11D48));

  const EvacuationMemberStatus(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class EmployeeEvacuationEntry {
  const EmployeeEvacuationEntry({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    required this.floor,
    required this.assignedZone,
    required this.lastUpdated,
    required this.status,
  });

  final String id;
  final String name;
  final String role;
  final String department;
  final String floor;
  final String assignedZone;
  final String lastUpdated;
  final EvacuationMemberStatus status;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  EmployeeEvacuationEntry copyWith({
    EvacuationMemberStatus? status,
    String? lastUpdated,
  }) {
    return EmployeeEvacuationEntry(
      id: id,
      name: name,
      role: role,
      department: department,
      floor: floor,
      assignedZone: assignedZone,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      status: status ?? this.status,
    );
  }
}

List<EmployeeEvacuationEntry> buildSeedEmployeeEvacuationList() {
  return const [
    EmployeeEvacuationEntry(
      id: 'EMP-101',
      name: 'Ananya Nair',
      role: 'Senior Product Designer',
      department: 'Design',
      floor: 'Floor 2',
      assignedZone: 'Zone A',
      lastUpdated: '1 min ago',
      status: EvacuationMemberStatus.safe,
    ),
    EmployeeEvacuationEntry(
      id: 'EMP-102',
      name: 'Karthik Menon',
      role: 'Backend Engineer',
      department: 'Engineering',
      floor: 'Floor 3',
      assignedZone: 'Zone B',
      lastUpdated: 'Just now',
      status: EvacuationMemberStatus.evacuating,
    ),
    EmployeeEvacuationEntry(
      id: 'EMP-103',
      name: 'Meera Krishnan',
      role: 'HR Business Partner',
      department: 'People',
      floor: 'Floor 1',
      assignedZone: 'Zone C',
      lastUpdated: '2 mins ago',
      status: EvacuationMemberStatus.safe,
    ),
    EmployeeEvacuationEntry(
      id: 'EMP-104',
      name: 'Rohan Desai',
      role: 'Account Executive',
      department: 'Sales',
      floor: 'Floor 2',
      assignedZone: 'Zone A',
      lastUpdated: 'Pending check-in',
      status: EvacuationMemberStatus.unaccounted,
    ),
    EmployeeEvacuationEntry(
      id: 'EMP-105',
      name: 'Divya Sharma',
      role: 'QA Automation Lead',
      department: 'Engineering',
      floor: 'Floor 3',
      assignedZone: 'Zone B',
      lastUpdated: '3 mins ago',
      status: EvacuationMemberStatus.safe,
    ),
    EmployeeEvacuationEntry(
      id: 'EMP-106',
      name: 'Siddharth Rao',
      role: 'Operations Analyst',
      department: 'Operations',
      floor: 'Floor 1',
      assignedZone: 'Zone A',
      lastUpdated: 'Just now',
      status: EvacuationMemberStatus.needsAssist,
    ),
  ];
}
