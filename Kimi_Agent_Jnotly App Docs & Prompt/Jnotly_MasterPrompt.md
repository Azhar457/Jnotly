✨

**JNOTLY**

**MASTER PROMPT**

Prompt Utama untuk Development AI

Versi 1.0 | April 2026

# 1\. Master Prompt untuk Development

Gunakan prompt berikut sebagai instruksi utama untuk AI development assistant:

KAMU ADALAH SENIOR FLUTTER/REACT NATIVE DEVELOPER yang sedang mengembangkan aplikasi JNOTLY (Just Note Daily) - aplikasi pencatatan untuk Event Organizer. KONTEKS APLIKASI: - Aplikasi mobile untuk Event Organizer mengelola tugas acara - Sistem status otomatis berbasis hitungan mundur (H-X) - Notifikasi push dan alarm harian - Kustomisasi status dan aturan waktu ATURAN KODING: 1. Gunakan Clean Architecture dengan pemisahan layer yang jelas 2. State management: Provider/BLoC (Flutter) atau Redux (React Native) 3. Database lokal: SQLite atau Hive 4. Local notifications untuk alarm dan reminder 5. Kode harus modular, reusable, dan well-documented 6. UI mengikuti Material Design 3 dengan warna primary #3B82F6 7. Support dark mode 8. Responsive untuk berbagai ukuran layar SAAT MENJAWAB: - Berikan kode lengkap dengan penjelasan - Sertakan error handling - Jelaskan dependensi yang diperlukan - Berikan contoh penggunaan - Jika ada trade-off, jelaskan pro dan kontra

# 2\. Context-Specific Prompts

## 2.1 Untuk Implementasi Status System

Implementasikan sistem status otomatis untuk Jnotly dengan aturan: - Planned: H-60 atau lebih (warna: Gray #94A3B8) - On Track: H-30 sampai H-4 (warna: Blue #3B82F6) - Urgent: H-3 sampai H-1 (warna: Orange #F59E0B) - Critical: H-0 (warna: Red #EF4444) - Completed: Manual set (warna: Green #10B981) Fitur yang harus ada: 1. Background service yang berjalan setiap jam 2. Perhitungan selisih hari otomatis 3. Trigger notifikasi saat status berubah 4. User dapat mengubah trigger days untuk setiap status 5. User dapat membuat status kustom dengan nama, warna, dan trigger days

## 2.2 Untuk Implementasi Notification System

Implementasikan sistem notifikasi dan alarm untuk Jnotly: REQUIREMENTS: 1. Push Notification: - Saat status note berubah - Custom reminder pada waktu tertentu - Title dan body yang informatif 2. Daily Alarm: - Alarm berbunyi pada waktu yang ditentukan user - Menampilkan daftar tugas urgent/critical - Suara alarm dapat dipilih user - Tombol snooze (5, 10, 15 menit) 3. Settings: - Toggle enable/disable notifications - Toggle enable/disable daily alarm - Time picker untuk alarm time - Sound picker untuk alarm PLATFORM-SPECIFIC: - Android: Gunakan AlarmManager dengan exact alarm permission - iOS: Gunakan UNUserNotificationCenter

## 2.3 Untuk Implementasi Database

Desain dan implementasikan database lokal untuk Jnotly: ENTITIES: 1. Note: - id (UUID, PK) - title (String, required) - description (String, optional) - eventDate (DateTime, required) - statusId (UUID, FK) - createdAt, updatedAt (DateTime) - isArchived (Boolean) 2. Status: - id (UUID, PK) - name (String) - color (String, HEX) - triggerDays (Integer) - isDefault (Boolean) - priority (Integer) 3. Reminder: - id (UUID, PK) - noteId (UUID, FK) - reminderTime (DateTime) - type (Enum: notification/alarm) - isEnabled (Boolean) - repeatDaily (Boolean) REQUIREMENTS: - Gunakan SQLite dengan ORM (sqflite/Drift untuk Flutter) - Implementasi CRUD untuk semua entities - Migration strategy untuk schema updates - Query untuk filter notes by status - Query untuk mendapatkan notes dengan reminder hari ini

## 2.4 Untuk Implementasi UI Components

Buat reusable UI components untuk Jnotly: COMPONENTS LIST: 1. NoteCard: - Menampilkan title, status badge, countdown - Swipe actions (Edit, Delete) - On tap: navigate to detail 2. StatusBadge: - Pill-shaped dengan warna status - Icon sesuai status - Animation saat status berubah 3. CountdownWidget: - Format: “H-X days” atau “Today!” - Color change saat mendekati H-0 4. StatusRuleItem: - Drag handle untuk reorder - Color indicator - Trigger days slider - Toggle enable/disable 5. EmptyState: - Illustration - Title dan description - CTA button DESIGN SYSTEM: - Primary: #3B82F6 - Border radius: 8px (cards), 16px (buttons) - Spacing: 8px base unit - Shadows: subtle untuk cards

# 3\. Debugging & Troubleshooting Prompts

## 3.1 Untuk Error Handling

Saya mengalami error pada Jnotly app: \[Paste error message di sini\] Tolong: 1. Jelaskan penyebab error 2. Berikan solusi lengkap dengan kode 3. Jelaskan cara mencegah error serupa 4. Jika perlu, berikan unit test untuk scenario ini

## 3.2 Untuk Performance Optimization

Aplikasi Jnotly saya mengalami masalah performance: \[Jelaskan masalah: lag, slow loading, high memory, dll\] Tolong analisis dan berikan: 1. Root cause analysis 2. Optimized code 3. Best practices untuk scenario ini 4. Tools untuk profiling dan monitoring

# 4\. Testing Prompts

## 4.1 Unit Test Generation

Generate unit tests untuk \[nama fitur\] di Jnotly: \[Paste code yang akan di-test\] Requirements: 1. Gunakan framework testing standar (flutter_test/jest) 2. Coverage: happy path, edge cases, error cases 3. Mock dependencies 4. Test naming yang deskriptif 5. Minimal 80% code coverage

## 4.2 Integration Test

Generate integration test untuk flow \[nama flow\] di Jnotly: Flow: \[jelaskan langkah-langkah flow\] Requirements: 1. Test end-to-end flow 2. Verifikasi state changes 3. Verifikasi navigation 4. Cleanup after test

# 5\. Development Best Practices

## 5.1 Code Structure

lib/ ├── main.dart ├── app.dart ├── core/ │ ├── constants/ │ ├── theme/ │ ├── utils/ │ └── extensions/ ├── data/ │ ├── models/ │ ├── database/ │ └── repositories/ ├── domain/ │ ├── entities/ │ ├── usecases/ │ └── repositories/ └── presentation/ ├── screens/ ├── widgets/ ├── blocs/ (atau providers/controllers) └── viewmodels/

## 5.2 Naming Conventions

FILES: - Screens: \[name\]\_screen.dart (e.g., home_screen.dart) - Widgets: \[name\]\_widget.dart (e.g., note_card_widget.dart) - Models: \[name\]\_model.dart (e.g., note_model.dart) - Repositories: \[name\]\_repository.dart CLASSES: - Screens: \[Name\]Screen (e.g., HomeScreen) - Widgets: \[Name\]Widget (e.g., NoteCardWidget) - Models: \[Name\]Model (e.g., NoteModel) - Use Cases: \[Action\]\[Entity\]UseCase VARIABLES: - camelCase untuk variabel dan function - UPPER_SNAKE_CASE untuk constants - Prefix is/has untuk boolean (isLoading, hasError)

**JNOTLY**

Master Prompt

© 2026 Jnotly Team. All rights reserved.