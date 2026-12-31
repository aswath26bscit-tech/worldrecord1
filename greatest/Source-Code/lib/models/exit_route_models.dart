import 'package:material_ui/material_ui.dart';

enum SafetyMarkerType {
  exitDoor('Exit', Icons.exit_to_app_rounded, Color(0xFF0D9488)),
  extinguisher('Extinguisher', Icons.fire_extinguisher_rounded, Color(0xFFE11D48)),
  aed('AED', Icons.medical_services_rounded, Color(0xFF0284C7)),
  alarm('Alarm', Icons.notifications_active_rounded, Color(0xFFD97706)),
  noElevator('No Lift', Icons.elevator_rounded, Color(0xFF64748B));

  const SafetyMarkerType(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class FloorRoomRect {
  const FloorRoomRect({
    required this.label,
    required this.rect,
    this.isCore = false,
  });

  final String label;
  final Rect rect;
  final bool isCore;
}

class FloorSafetyMarker {
  const FloorSafetyMarker({
    required this.label,
    required this.position,
    required this.type,
  });

  final String label;
  final Offset position;
  final SafetyMarkerType type;
}

class OfficeFloorPlan {
  const OfficeFloorPlan({
    required this.id,
    required this.shortLabel,
    required this.title,
    required this.assemblyPoint,
    required this.primaryExitName,
    required this.alternateExitName,
    required this.primaryDistance,
    required this.primaryTime,
    required this.alternateDistance,
    required this.alternateTime,
    required this.rooms,
    required this.markers,
    required this.primaryRoute,
    required this.alternateRoute,
  });

  final String id;
  final String shortLabel;
  final String title;
  final String assemblyPoint;
  final String primaryExitName;
  final String alternateExitName;
  final String primaryDistance;
  final String primaryTime;
  final String alternateDistance;
  final String alternateTime;
  final List<FloorRoomRect> rooms;
  final List<FloorSafetyMarker> markers;
  final List<Offset> primaryRoute;
  final List<Offset> alternateRoute;
}

const List<OfficeFloorPlan> seedOfficeFloorPlans = [
  OfficeFloorPlan(
    id: 'f1',
    shortLabel: 'Floor 1',
    title: 'Ground Floor — Reception & Lobby',
    assemblyPoint: 'North Courtyard Plaza (Zone A)',
    primaryExitName: 'North Main Exit',
    alternateExitName: 'East Fire Door',
    primaryDistance: '32 m',
    primaryTime: '~35 sec',
    alternateDistance: '48 m',
    alternateTime: '~50 sec',
    rooms: [
      FloorRoomRect(label: 'Reception', rect: Rect.fromLTWH(0.06, 0.12, 0.28, 0.30)),
      FloorRoomRect(label: 'Visitor Lounge', rect: Rect.fromLTWH(0.06, 0.56, 0.28, 0.32)),
      FloorRoomRect(label: 'Lift Core', rect: Rect.fromLTWH(0.42, 0.36, 0.16, 0.26), isCore: true),
      FloorRoomRect(label: 'Security', rect: Rect.fromLTWH(0.66, 0.12, 0.28, 0.30)),
      FloorRoomRect(label: 'Café', rect: Rect.fromLTWH(0.66, 0.56, 0.28, 0.32)),
    ],
    markers: [
      FloorSafetyMarker(label: 'North Exit', position: Offset(0.50, 0.06), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'East Exit', position: Offset(0.95, 0.49), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'South Exit', position: Offset(0.50, 0.94), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'AED', position: Offset(0.37, 0.49), type: SafetyMarkerType.aed),
      FloorSafetyMarker(label: 'Alarm', position: Offset(0.63, 0.22), type: SafetyMarkerType.alarm),
      FloorSafetyMarker(label: 'Lift', position: Offset(0.50, 0.49), type: SafetyMarkerType.noElevator),
    ],
    primaryRoute: [
      Offset(0.20, 0.72),
      Offset(0.20, 0.49),
      Offset(0.37, 0.49),
      Offset(0.37, 0.20),
      Offset(0.50, 0.20),
      Offset(0.50, 0.07),
    ],
    alternateRoute: [
      Offset(0.20, 0.72),
      Offset(0.37, 0.72),
      Offset(0.63, 0.72),
      Offset(0.63, 0.49),
      Offset(0.94, 0.49),
    ],
  ),
  OfficeFloorPlan(
    id: 'f2',
    shortLabel: 'Floor 2',
    title: 'Floor 2 — Product & Design Wing',
    assemblyPoint: 'North Courtyard Plaza (Zone A)',
    primaryExitName: 'West Stairwell A',
    alternateExitName: 'East Stairwell B',
    primaryDistance: '38 m',
    primaryTime: '~45 sec',
    alternateDistance: '54 m',
    alternateTime: '~60 sec',
    rooms: [
      FloorRoomRect(label: 'Design Studio', rect: Rect.fromLTWH(0.08, 0.12, 0.28, 0.32)),
      FloorRoomRect(label: 'Meeting Pods', rect: Rect.fromLTWH(0.08, 0.56, 0.28, 0.32)),
      FloorRoomRect(label: 'Lift Core', rect: Rect.fromLTWH(0.42, 0.36, 0.16, 0.26), isCore: true),
      FloorRoomRect(label: 'Product Bay', rect: Rect.fromLTWH(0.65, 0.12, 0.28, 0.32)),
      FloorRoomRect(label: 'Wellness', rect: Rect.fromLTWH(0.65, 0.56, 0.28, 0.32)),
    ],
    markers: [
      FloorSafetyMarker(label: 'Stairs A', position: Offset(0.05, 0.49), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'Stairs B', position: Offset(0.95, 0.49), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'Ext', position: Offset(0.39, 0.18), type: SafetyMarkerType.extinguisher),
      FloorSafetyMarker(label: 'AED', position: Offset(0.78, 0.50), type: SafetyMarkerType.aed),
      FloorSafetyMarker(label: 'Lift', position: Offset(0.50, 0.49), type: SafetyMarkerType.noElevator),
    ],
    primaryRoute: [
      Offset(0.78, 0.26),
      Offset(0.61, 0.26),
      Offset(0.61, 0.18),
      Offset(0.39, 0.18),
      Offset(0.39, 0.49),
      Offset(0.06, 0.49),
    ],
    alternateRoute: [
      Offset(0.78, 0.26),
      Offset(0.78, 0.49),
      Offset(0.94, 0.49),
    ],
  ),
  OfficeFloorPlan(
    id: 'f3',
    shortLabel: 'Floor 3',
    title: 'Floor 3 — Engineering & Server Core',
    assemblyPoint: 'South Parking Bay (Zone B)',
    primaryExitName: 'South Stairwell C',
    alternateExitName: 'West Stairwell A',
    primaryDistance: '44 m',
    primaryTime: '~50 sec',
    alternateDistance: '62 m',
    alternateTime: '~70 sec',
    rooms: [
      FloorRoomRect(label: 'Dev Bay West', rect: Rect.fromLTWH(0.08, 0.12, 0.28, 0.32)),
      FloorRoomRect(label: 'QA Lab', rect: Rect.fromLTWH(0.08, 0.56, 0.28, 0.32)),
      FloorRoomRect(label: 'Lift Core', rect: Rect.fromLTWH(0.42, 0.36, 0.16, 0.26), isCore: true),
      FloorRoomRect(label: 'Server Room', rect: Rect.fromLTWH(0.65, 0.12, 0.28, 0.30)),
      FloorRoomRect(label: 'Dev Bay East', rect: Rect.fromLTWH(0.65, 0.56, 0.28, 0.32)),
    ],
    markers: [
      FloorSafetyMarker(label: 'Stairs C', position: Offset(0.50, 0.94), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'Stairs A', position: Offset(0.05, 0.49), type: SafetyMarkerType.exitDoor),
      FloorSafetyMarker(label: 'Ext', position: Offset(0.62, 0.22), type: SafetyMarkerType.extinguisher),
      FloorSafetyMarker(label: 'Alarm', position: Offset(0.39, 0.72), type: SafetyMarkerType.alarm),
      FloorSafetyMarker(label: 'Lift', position: Offset(0.50, 0.49), type: SafetyMarkerType.noElevator),
    ],
    primaryRoute: [
      Offset(0.79, 0.72),
      Offset(0.61, 0.72),
      Offset(0.50, 0.72),
      Offset(0.50, 0.93),
    ],
    alternateRoute: [
      Offset(0.79, 0.72),
      Offset(0.61, 0.72),
      Offset(0.61, 0.26),
      Offset(0.39, 0.26),
      Offset(0.39, 0.49),
      Offset(0.06, 0.49),
    ],
  ),
];
