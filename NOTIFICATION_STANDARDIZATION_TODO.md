# Notification UI Standardization TODO

## Task Summary
Standardize the notification UI across all system pages using a centralized reusable widget.

## Architecture
1. Created reusable widget: `lib/web/components/notification_overlay_button.dart`
2. Uses centralized NotificationPanel and NotificationBadge components
3. Avoids duplicating _showNotifications logic across pages

## Requirements
1. Reuse the exact notification widget and styling from homepage.dart
2. Do not modify existing page layouts, logic, or styling
3. The notification must render as an overlay above all page content
4. It must appear on top layer using Stack + Positioned or Overlay implementation
5. The notification should appear when the notification button is clicked
6. It must not push or resize existing content
7. Maintain responsiveness across web layout

## Pages to Update
- [x] HomePage (already has proper implementation - keep as is)
- [x] CheckUpPage - lib/web/checkup.dart
- [x] HealthMetricsPage - lib/web/health_metrics.dart
- [x] AnalyticsPage - lib/web/Analytics.dart
- [x] PrenatalPage - lib/web/prenatal.dart
- [x] ImmunizationPage - lib/web/Immunization.dart
- [x] PatientRecordPage - lib/web/patient.dart
- [x] CommunicablePage - lib/web/communicable.dart
- [x] NonCommunicablePage - lib/web/non-communicable.dart
- [x] MortalityPage - lib/web/Mortality.dart

## Implementation Steps (using centralized widget)
1. [ ] Add import: `import 'package:mycapstone_project/web/components/notification_overlay_button.dart';`
2. [ ] Replace notification IconButton with: `NotificationOverlayButton()`
3. [ ] Remove any local _showNotifications state and hardcoded badge implementations

## Files to Edit
- lib/web/checkup.dart
- lib/web/health_metrics.dart
- lib/web/Analytics.dart
- lib/web/prenatal.dart
- lib/web/Immunization.dart
- lib/web/patient.dart
- lib/web/communicable.dart
- lib/web/non-communicable.dart
- lib/web/Mortality.dart

