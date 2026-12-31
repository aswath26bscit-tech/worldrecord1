# OfficeExit — Office Safety Management System

> **Platform:** Android & Web (Flutter, Material 3)  
> **Status:** Complete Prototype (Offline-First)

---

## Description

**OfficeExit** is a modern, mobile-friendly **Office Safety & Evacuation Management System** built with Flutter and Material 3. It unifies day-to-day offboarding/clearance tracking, live fire emergency alerts, interactive floor & campus exit maps, building safety inspections, evacuation checklists, employee roll-call tracking, incident reporting, first-aid & accessibility guidance, safety training, and awareness quizzes into a single cohesive command center.

---

## Navigation & Core Modules

| Tab | What's Included |
|---|---|
| **Dashboard** | Active Fire Alert Banner, Hero Clearance Banner, **Office Safety Management Hub**, KPI Cards, Quick Actions, **Emergency Announcements**, **Employee Evacuation Status**, **Evacuation Progress Tracker** (with live drill timer), Department Breakdown, **Emergency Contacts** quick-numbers strip, and searchable Exit Requests |
| **Checklists** | **Building Safety Checklist** (Exits, Fire Gear, Lighting, Signage, Medical with Pass/Issue notes & custom checks) + **Evacuation Checklist** (4 grouped phases with progress bar & custom steps) |
| **Exit Map** | **Campus View** (Zone A/B/C outdoor assembly points & fire truck lane) + **Floor Plans** (Floors 1–3 with Primary & Alternate routes, AED/Extinguisher/Alarm/No-Lift markers) |
| **Guide** | **Fire Emergency Alerts**, **Emergency Announcements**, Scenario Protocols (Fire, Earthquake, Medical, Power Outage, Security), **Evacuation Preparation Steps**, **Step-by-Step Evacuation Procedures**, **Office Emergency Exit Routes**, **Fire Safety Instructions** (R.A.C.E. & P.A.S.S.), **Employee Safety Guidelines**, **First-Aid Safety Information**, **Accessibility Support Instructions**, **Safety Training**, **Safety Awareness Quiz**, **Emergency Reporting System**, **Emergency History Record**, **Assembly Point Locations**, and **Emergency Contacts** (`112`, `101`, `108`, `100`, & internal lines) |

---

## Design & Technical Highlights

- **Material 3 Light & Dark Mode:** Cohesive slate-blue, teal, indigo, amber, and rose semantic palette with instant theme toggle.
- **Mobile-Friendly & Responsive:** Full-bleed on phones with `44dp+` touch targets, centered `1120px` max-width shell on tablet/desktop, and adaptive 1/2/3/4-column grids.
- **Zero Extra Runtime Dependencies:** Custom-painted interactive floor plans and campus maps, live drill timer, clipboard copy for emergency numbers, and shared in-app state across tabs.

---

## Running Locally

```powershell
cd "greatest\Source-Code"
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080
```
