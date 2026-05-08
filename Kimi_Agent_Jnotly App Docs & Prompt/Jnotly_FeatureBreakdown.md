✅

**JNOTLY**

**FEATURE BREAKDOWN**

Detail Pembagian Fitur dan Estimasi Development

Versi 1.0 | April 2026

# 1\. Overview

Dokumen ini berisi pembagian fitur aplikasi Jnotly beserta estimasi waktu development, kompleksitas, dan dependensi antar fitur. Dokumen ini digunakan untuk perencanaan sprint dan alokasi resource development.

# 2\. Epic Breakdown

## 2.1 Epic: Core Note Management

| **ID** | **Feature** | **Description** | **Est** | **Complx** | **Depend** |
| --- | --- | --- | --- | --- | --- |
| NOTE-001 | Create Note | Form pembuatan catatan baru | 8h  | Medium | \-  |
| NOTE-002 | Edit Note | Form edit catatan existing | 6h  | Low | NOTE-001 |
| NOTE-003 | Delete Note | Hapus catatan dengan konfirmasi | 4h  | Low | NOTE-001 |
| NOTE-004 | View Note Detail | Tampilan detail catatan | 6h  | Medium | NOTE-001 |
| NOTE-005 | Archive Note | Arsipkan catatan | 4h  | Low | NOTE-001 |
| NOTE-006 | Duplicate Note | Duplikasi catatan | 4h  | Low | NOTE-001 |
| NOTE-007 | Search Notes | Pencarian catatan | 8h  | Medium | NOTE-001 |
| NOTE-008 | Filter Notes | Filter berdasarkan status | 6h  | Medium | STATUS-001 |

## 2.2 Epic: Status Management

| **ID** | **Feature** | **Description** | **Est** | **Complx** | **Depend** |
| --- | --- | --- | --- | --- | --- |
| STATUS-001 | Default Status System | Sistem status otomatis | 16h | High | \-  |
| STATUS-002 | Status Calculation Engine | Engine perhitungan status | 12h | High | STATUS-001 |
| STATUS-003 | View Status Rules | Tampilan aturan status | 6h  | Medium | STATUS-001 |
| STATUS-004 | Edit Status Rules | Edit aturan default | 10h | High | STATUS-001 |
| STATUS-005 | Create Custom Status | Buat status kustom | 8h  | Medium | STATUS-001 |
| STATUS-006 | Delete Custom Status | Hapus status kustom | 4h  | Low | STATUS-005 |
| STATUS-007 | Reorder Status | Urusan prioritas status | 6h  | Low | STATUS-005 |
| STATUS-008 | Status Color Picker | Pemilih warna status | 8h  | Medium | STATUS-005 |

## 2.3 Epic: Notification & Alarm

| **ID** | **Feature** | **Description** | **Est** | **Complx** | **Depend** |
| --- | --- | --- | --- | --- | --- |
| NOTIF-001 | Push Notification System | Sistem notifikasi lokal | 16h | High | \-  |
| NOTIF-002 | Status Change Notification | Notifikasi perubahan status | 8h  | Medium | NOTIF-001, STATUS-001 |
| NOTIF-003 | Custom Reminder | Pengingat kustom | 10h | Medium | NOTIF-001 |
| NOTIF-004 | Daily Alarm | Alarm harian | 12h | High | NOTIF-001 |
| NOTIF-005 | Alarm Sound Selection | Pilihan suara alarm | 6h  | Low | NOTIF-004 |
| NOTIF-006 | Snooze Feature | Fitur tunda alarm | 8h  | Medium | NOTIF-004 |
| NOTIF-007 | Notification Settings | Pengaturan notifikasi | 6h  | Medium | NOTIF-001 |

## 2.4 Epic: Dashboard & UI

| **ID** | **Feature** | **Description** | **Est** | **Complx** | **Depend** |
| --- | --- | --- | --- | --- | --- |
| UI-001 | Splash Screen | Tampilan splash | 4h  | Low | \-  |
| UI-002 | Onboarding Flow | Alur onboarding | 12h | Medium | \-  |
| UI-003 | Home Dashboard | Dashboard utama | 16h | High | NOTE-001, STATUS-001 |
| UI-004 | Bottom Navigation | Navigasi bawah | 8h  | Medium | \-  |
| UI-005 | Calendar View | Tampilan kalender | 16h | High | NOTE-001 |
| UI-006 | Dark Mode | Mode gelap | 12h | Medium | \-  |
| UI-007 | Empty States | Tampilan kosong | 6h  | Low | \-  |
| UI-008 | Loading States | Tampilan loading | 4h  | Low | \-  |

## 2.5 Epic: Settings & Data

| **ID** | **Feature** | **Description** | **Est** | **Complx** | **Depend** |
| --- | --- | --- | --- | --- | --- |
| SET-001 | Settings Screen | Halaman pengaturan | 8h  | Medium | \-  |
| SET-002 | Language Selection | Pilihan bahasa | 10h | Medium | \-  |
| SET-003 | Theme Selection | Pilihan tema | 6h  | Low | UI-006 |
| SET-004 | Data Export | Ekspor data | 12h | Medium | \-  |
| SET-005 | Backup & Restore | Backup dan restore | 16h | Medium | \-  |
| SET-006 | Biometric Auth | Autentikasi biometrik | 12h | Medium | \-  |

# 3\. Sprint Planning

## 3.1 Sprint 1: Foundation (Week 1-2)

| **Feature ID** | **Estimasi** | **Deskripsi** |
| --- | --- | --- |
| Setup Project | 16h | Project setup, dependencies, architecture |
| UI-001 | 4h  | Splash Screen |
| NOTE-001 | 8h  | Create Note |
| NOTE-004 | 6h  | View Note Detail |
| UI-004 | 8h  | Bottom Navigation |

## 3.2 Sprint 2: Core Features (Week 3-4)

| **Feature ID** | **Estimasi** | **Deskripsi** |
| --- | --- | --- |
| NOTE-002 | 6h  | Edit Note |
| NOTE-003 | 4h  | Delete Note |
| STATUS-001 | 16h | Default Status System |
| STATUS-002 | 12h | Status Calculation Engine |
| UI-003 | 16h | Home Dashboard |

## 3.3 Sprint 3: Status Management (Week 5-6)

| **Feature ID** | **Estimasi** | **Deskripsi** |
| --- | --- | --- |
| STATUS-003 | 6h  | View Status Rules |
| STATUS-004 | 10h | Edit Status Rules |
| STATUS-005 | 8h  | Create Custom Status |
| STATUS-008 | 8h  | Status Color Picker |
| NOTE-008 | 6h  | Filter Notes |

## 3.4 Sprint 4: Notifications (Week 7-8)

| **Feature ID** | **Estimasi** | **Deskripsi** |
| --- | --- | --- |
| NOTIF-001 | 16h | Push Notification System |
| NOTIF-002 | 8h  | Status Change Notification |
| NOTIF-004 | 12h | Daily Alarm |
| NOTIF-007 | 6h  | Notification Settings |

## 3.5 Sprint 5: Polish & Additional (Week 9-10)

| **Feature ID** | **Estimasi** | **Deskripsi** |
| --- | --- | --- |
| UI-002 | 12h | Onboarding Flow |
| UI-005 | 16h | Calendar View |
| UI-006 | 12h | Dark Mode |
| SET-001 | 8h  | Settings Screen |
| Bug Fixes | 16h | Testing and bug fixes |

# 4\. Estimation Summary

## 4.1 Total Effort

| **Epic** | **Total Hours** | **Story Points** | **Sprint** |
| --- | --- | --- | --- |
| Core Note Management | 46h | 23 SP | 1-2 |
| Status Management | 62h | 31 SP | 2-3 |
| Notification & Alarm | 70h | 35 SP | 4   |
| Dashboard & UI | 74h | 37 SP | 1, 5 |
| Settings & Data | 54h | 27 SP | 5   |
| TOTAL | 306h | 153 SP | 10 weeks |

## 4.2 Team Allocation

Rekomendasi team composition:

- 1 Flutter/React Native Developer (Full-time)
- 1 UI/UX Designer (Part-time, Sprint 1 & 5)
- 1 QA Engineer (Part-time, Sprint 4 & 5)

## 4.3 Timeline

Total Development Time: 10 Weeks (2.5 Months) MVP Release: End of Week 8 Full Release: End of Week 10

**JNOTLY**

Feature Breakdown

© 2026 Jnotly Team. All rights reserved.