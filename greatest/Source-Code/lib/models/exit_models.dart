import 'package:material_ui/material_ui.dart';

enum ExitStatus {
  pending('Pending', Color(0xFFD97706)),
  inReview('In Review', Color(0xFF4F46E5)),
  cleared('Cleared', Color(0xFF0D9488)),
  atRisk('At Risk', Color(0xFFE11D48));

  const ExitStatus(this.label, this.color);

  final String label;
  final Color color;
}

class ExitChecklistItem {
  const ExitChecklistItem({
    required this.id,
    required this.title,
    required this.owner,
    this.completed = false,
  });

  final String id;
  final String title;
  final String owner;
  final bool completed;

  ExitChecklistItem copyWith({bool? completed}) {
    return ExitChecklistItem(
      id: id,
      title: title,
      owner: owner,
      completed: completed ?? this.completed,
    );
  }
}

class ExitRecord {
  const ExitRecord({
    required this.id,
    required this.employeeName,
    required this.role,
    required this.department,
    required this.lastWorkingDay,
    required this.exitType,
    required this.assetsPending,
    required this.checklist,
    required this.flaggedRisk,
  });

  final String id;
  final String employeeName;
  final String role;
  final String department;
  final String lastWorkingDay;
  final String exitType;
  final int assetsPending;
  final List<ExitChecklistItem> checklist;
  final bool flaggedRisk;

  String get initials {
    final parts = employeeName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  int get completedTasks => checklist.where((item) => item.completed).length;

  int get totalTasks => checklist.length;

  double get progress => totalTasks == 0 ? 1.0 : completedTasks / totalTasks;

  ExitStatus get status {
    if (completedTasks == totalTasks && totalTasks > 0) {
      return ExitStatus.cleared;
    }
    if (flaggedRisk) {
      return ExitStatus.atRisk;
    }
    if (completedTasks == 0) {
      return ExitStatus.pending;
    }
    return ExitStatus.inReview;
  }

  ExitRecord copyWith({
    List<ExitChecklistItem>? checklist,
    int? assetsPending,
    bool? flaggedRisk,
  }) {
    return ExitRecord(
      id: id,
      employeeName: employeeName,
      role: role,
      department: department,
      lastWorkingDay: lastWorkingDay,
      exitType: exitType,
      assetsPending: assetsPending ?? this.assetsPending,
      checklist: checklist ?? this.checklist,
      flaggedRisk: flaggedRisk ?? this.flaggedRisk,
    );
  }
}

List<ExitRecord> buildSeedExitRecords() {
  return [
    const ExitRecord(
      id: 'EX-1042',
      employeeName: 'Ananya Nair',
      role: 'Senior Product Designer',
      department: 'Design',
      lastWorkingDay: 'Jan 05',
      exitType: 'Resignation',
      assetsPending: 1,
      flaggedRisk: false,
      checklist: [
        ExitChecklistItem(id: '1', title: 'Knowledge transfer doc', owner: 'Design Lead', completed: true),
        ExitChecklistItem(id: '2', title: 'Figma & cloud access revoke', owner: 'IT Ops', completed: true),
        ExitChecklistItem(id: '3', title: 'Return MacBook Pro & badge', owner: 'Facilities', completed: false),
        ExitChecklistItem(id: '4', title: 'Final payroll settlement', owner: 'Finance', completed: true),
      ],
    ),
    const ExitRecord(
      id: 'EX-1043',
      employeeName: 'Karthik Menon',
      role: 'Backend Engineer',
      department: 'Engineering',
      lastWorkingDay: 'Jan 02',
      exitType: 'Resignation',
      assetsPending: 2,
      flaggedRisk: true,
      checklist: [
        ExitChecklistItem(id: '1', title: 'Repository ownership transfer', owner: 'Tech Lead', completed: true),
        ExitChecklistItem(id: '2', title: 'Rotate production SSH keys', owner: 'Security', completed: false),
        ExitChecklistItem(id: '3', title: 'Return laptop & security key', owner: 'IT Ops', completed: false),
        ExitChecklistItem(id: '4', title: 'Exit interview with HR', owner: 'People Ops', completed: false),
      ],
    ),
    const ExitRecord(
      id: 'EX-1044',
      employeeName: 'Meera Krishnan',
      role: 'HR Business Partner',
      department: 'People',
      lastWorkingDay: 'Dec 31',
      exitType: 'Internal Transfer',
      assetsPending: 0,
      flaggedRisk: false,
      checklist: [
        ExitChecklistItem(id: '1', title: 'Handover active requisitions', owner: 'HR Head', completed: true),
        ExitChecklistItem(id: '2', title: 'Update HRIS permissions', owner: 'IT Ops', completed: true),
        ExitChecklistItem(id: '3', title: 'Return office access card', owner: 'Facilities', completed: true),
        ExitChecklistItem(id: '4', title: 'Sign transfer clearance', owner: 'People Ops', completed: true),
      ],
    ),
    const ExitRecord(
      id: 'EX-1045',
      employeeName: 'Rohan Desai',
      role: 'Account Executive',
      department: 'Sales',
      lastWorkingDay: 'Jan 09',
      exitType: 'Resignation',
      assetsPending: 1,
      flaggedRisk: false,
      checklist: [
        ExitChecklistItem(id: '1', title: 'CRM pipeline reassignment', owner: 'Sales Ops', completed: false),
        ExitChecklistItem(id: '2', title: 'Client transition emails', owner: 'Manager', completed: false),
        ExitChecklistItem(id: '3', title: 'Return corporate card & phone', owner: 'Finance', completed: false),
        ExitChecklistItem(id: '4', title: 'Schedule exit interview', owner: 'People Ops', completed: false),
      ],
    ),
    const ExitRecord(
      id: 'EX-1046',
      employeeName: 'Divya Sharma',
      role: 'QA Automation Lead',
      department: 'Engineering',
      lastWorkingDay: 'Jan 12',
      exitType: 'Contract End',
      assetsPending: 1,
      flaggedRisk: false,
      checklist: [
        ExitChecklistItem(id: '1', title: 'Archive test suite credentials', owner: 'Security', completed: true),
        ExitChecklistItem(id: '2', title: 'CI/CD runbook handover', owner: 'Engineering', completed: true),
        ExitChecklistItem(id: '3', title: 'Return test devices (2)', owner: 'IT Ops', completed: false),
        ExitChecklistItem(id: '4', title: 'Final invoice approval', owner: 'Finance', completed: false),
      ],
    ),
    const ExitRecord(
      id: 'EX-1047',
      employeeName: 'Siddharth Rao',
      role: 'Operations Analyst',
      department: 'Operations',
      lastWorkingDay: 'Jan 03',
      exitType: 'Resignation',
      assetsPending: 0,
      flaggedRisk: false,
      checklist: [
        ExitChecklistItem(id: '1', title: 'Vendor contract handover', owner: 'Ops Lead', completed: true),
        ExitChecklistItem(id: '2', title: 'ERP access deactivation', owner: 'IT Ops', completed: true),
        ExitChecklistItem(id: '3', title: 'Return desk key & badge', owner: 'Facilities', completed: true),
        ExitChecklistItem(id: '4', title: 'Release experience letter', owner: 'People Ops', completed: true),
      ],
    ),
  ];
}
