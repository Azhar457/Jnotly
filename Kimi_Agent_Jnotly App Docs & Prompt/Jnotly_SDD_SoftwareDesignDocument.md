⚙

**JNOTLY**

Just Note Daily - Aplikasi Pencatatan Event Organizer

**SOFTWARE DESIGN DOCUMENT**

Versi 1.0 | April 2026

**Daftar Isi**

(Klik kanan pada daftar isi dan pilih “Update Field” untuk memperbarui nomor halaman)

1\. Executive Summary 3

2\. Deskripsi Produk 4

3\. Kebutuhan Fitur 5

4\. User Stories 7

5\. Non-Functional Requirements 8

6\. Success Metrics 9

# 1\. Introduction

## 1.1 Purpose

Dokumen ini menjelaskan desain teknis dan arsitektur aplikasi Jnotly. Dokumen ini ditujukan untuk developer, technical lead, dan stakeholder teknis.

## 1.2 Scope

Dokumen ini mencakup arsitektur sistem, desain database, desain API, dan implementasi fitur utama aplikasi Jnotly.

# 2\. System Architecture

## 2.1 Architecture Overview

Jnotly menggunakan arsitektur “Clean Architecture” dengan pemisahan yang jelas antara layer presentasi, domain, dan data. Aplikasi ini adalah aplikasi mobile native yang mengutamakan penyimpanan lokal dengan dukungan sinkronisasi opsional.

## 2.2 Technology Stack

| **Layer** | **Technology** | **Keterangan** |
| --- | --- | --- |
| Mobile | Flutter / React Native | Cross-platform development |
| State Management | Provider / BLoC / Redux | App state handling |
| Local DB | SQLite / Hive | Local data storage |
| Notifications | Local Notifications | Push & alarm notifications |

## 2.3 Layer Architecture

| **Layer** | **Responsibility** | **Components** |
| --- | --- | --- |
| Presentation | UI & User Interaction | Screens, Widgets, Controllers |
| Domain | Business Logic | Use Cases, Entities, Repositories |
| Data | Data Access | Models, DAO, Local DB |

# 3\. Database Design

## 3.1 Entity Relationship Diagram

Berikut adalah entitas utama dalam sistem Jnotly:

### 3.1.1 Note Entity

| **Field** | **Type** | **Constraint** | **Description** |
| --- | --- | --- | --- |
| id  | UUID | Primary Key | Unique identifier |
| title | VARCHAR(255) | Required | Judul catatan |
| description | TEXT | Optional | Deskripsi detail |
| event_date | DATETIME | Required | Tanggal acara |
| status_id | UUID | Foreign Key | Reference ke Status |
| created_at | DATETIME | Auto | Waktu pembuatan |
| updated_at | DATETIME | Auto | Waktu update terakhir |
| is_archived | BOOLEAN | Default: false | Status arsip |

### 3.1.2 Status Entity

| **Field** | **Type** | **Constraint** | **Description** |
| --- | --- | --- | --- |
| id  | UUID | Primary Key | Unique identifier |
| name | VARCHAR(100) | Required | Nama status |
| color | VARCHAR(7) | Required | Kode warna HEX |
| trigger_days | INTEGER | Required | Trigger dalam hari |
| is_default | BOOLEAN | Default: false | Status default sistem |
| priority | INTEGER | Default: 0 | Urutan prioritas |

### 3.1.3 Reminder Entity

| **Field** | **Type** | **Constraint** | **Description** |
| --- | --- | --- | --- |
| id  | UUID | Primary Key | Unique identifier |
| note_id | UUID | Foreign Key | Reference ke Note |
| reminder_time | DATETIME | Required | Waktu pengingat |
| type | ENUM | Required | Type: notification/alarm |
| is_enabled | BOOLEAN | Default: true | Status aktif |
| repeat_daily | BOOLEAN | Default: false | Ulangi harian |

# 4\. API Design

## 4.1 Note API

| **Method** | **Endpoint** | **Description** |
| --- | --- | --- |
| GET | /api/notes | Mendapatkan semua catatan |
| GET | /api/notes/{id} | Mendapatkan detail catatan |
| POST | /api/notes | Membuat catatan baru |
| PUT | /api/notes/{id} | Mengupdate catatan |
| DELETE | /api/notes/{id} | Menghapus catatan |
| GET | /api/notes/status/{statusId} | Filter by status |

## 4.2 Status API

| **Method** | **Endpoint** | **Description** |
| --- | --- | --- |
| GET | /api/status | Mendapatkan semua status |
| POST | /api/status | Membuat status kustom |
| PUT | /api/status/{id} | Mengupdate status |
| DELETE | /api/status/{id} | Menghapus status kustom |

# 5\. Status Calculation Logic

## 5.1 Algorithm Overview

Sistem status otomatis menghitung selisih hari antara tanggal saat ini dengan tanggal acara, kemudian menentukan status berdasarkan aturan yang telah ditentukan.

## 5.2 Pseudo Code

function calculateStatus(eventDate, currentDate, statusRules): daysUntilEvent = calculateDaysDifference(eventDate, currentDate) for rule in statusRules sorted by trigger_days DESC: if daysUntilEvent >= rule.trigger_days: return rule.status return statusRules.getDefault() // Default: Urgent/D-Day

## 5.3 Background Service

Aplikasi menjalankan background service yang berjalan setiap jam untuk: 1. Memeriksa perubahan status berdasarkan waktu 2. Mengirim notifikasi saat status berubah 3. Memicu alarm sesuai pengaturan pengguna

# 6\. Notification System

## 6.1 Push Notification

| **Aspek** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Trigger | Status change, custom reminder | High |
| Delivery | Local notification (no server) | High |
| Format | Title, body, action buttons | Medium |

## 6.2 Alarm System

Alarm system menggunakan platform-specific APIs: - Android: AlarmManager dengan exact alarm permission - iOS: UNUserNotificationCenter dengan time-based trigger

# 7\. Security Design

| **Aspek** | **Implementasi** | **Prioritas** |
| --- | --- | --- |
| Data Encryption | AES-256 untuk data sensitif | High |
| Secure Storage | Keychain (iOS) / Keystore (Android) | High |
| Input Validation | Sanitasi input pengguna | High |
| Biometric Auth | Opsi Face ID / Fingerprint | Medium |

**JNOTLY**

Just Note Daily

Software Design Document

© 2026 Jnotly Team. All rights reserved.