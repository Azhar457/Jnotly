✏️

**JNOTLY**

Just Note Daily - Aplikasi Pencatatan Event Organizer

**UI/UX WIREFRAME DOCUMENT**

Versi 1.0 | April 2026

**Daftar Isi**

(Klik kanan pada daftar isi dan pilih “Update Field” untuk memperbarui nomor halaman)

1\. Executive Summary 3

2\. Deskripsi Produk 4

3\. Kebutuhan Fitur 5

4\. User Stories 7

5\. Non-Functional Requirements 8

6\. Success Metrics 9

# 1\. Design System

## 1.1 Color Palette

| **Nama** | **Hex Code** | **Penggunaan** |
| --- | --- | --- |
| Primary | #3B82F6 | Tombol utama, header, link |
| Secondary | #6366F1 | Aksi sekunder, accent |
| Success | #10B981 | Status completed, success message |
| Warning | #F59E0B | Status urgent, warning |
| Danger | #EF4444 | Status critical, delete action |
| Background | #F8FAFC | Background utama |
| Surface | #FFFFFF | Card, dialog background |
| Text Primary | #1E293B | Judul, teks utama |
| Text Secondary | #64748B | Deskripsi, hint text |

## 1.2 Typography

| **Style** | **Size** | **Weight** | **Usage** |
| --- | --- | --- | --- |
| H1  | 24sp | Bold | Screen title |
| H2  | 20sp | SemiBold | Section header |
| H3  | 18sp | SemiBold | Card title |
| Body | 16sp | Regular | Paragraph text |
| Caption | 14sp | Regular | Secondary info |
| Small | 12sp | Regular | Timestamp, labels |

## 1.3 Spacing & Layout

Grid System: 8px base unit Screen Width: 360dp (baseline) Margins: 16dp horizontal Card Padding: 16dp Element Gap: 8dp / 16dp

# 2\. Wireframe Screens

## 2.1 Splash Screen

**Splash Screen:** Tampilan awal saat aplikasi dibuka  
• Logo Jnotly di tengah layar  
• Tagline “Just Note Daily”  
• Loading indicator (opsional)  
• Background: Gradient biru ke ungu

## 2.2 Onboarding Screen

**Onboarding:** Pengenalan fitur untuk pengguna baru  
• 3 halaman swipeable  
• Ilustrasi fitur utama  
• Tombol “Get Started” di akhir  
• Skip button di pojok kanan atas

## 2.3 Home / Dashboard

**Home Dashboard:** Halaman utama aplikasi  
• Header dengan logo dan profile icon  
• Ringkasan: Total notes, Urgent, On Track  
• Filter chips: All, On Track, Urgent, Completed  
• List catatan dengan card design  
• FAB (Floating Action Button) untuk tambah note  
• Bottom Navigation: Home, Calendar, Settings

## 2.4 Create Note Screen

**Create Note:** Form pembuatan catatan baru  
• App bar dengan title “New Note” dan tombol Save  
• Input field: Title (required)  
• Text area: Description (optional)  
• Date picker: Event Date (required)  
• Preview status berdasarkan tanggal  
• Section: Set Reminder (toggle)

## 2.5 Note Detail Screen

**Note Detail:** Detail dan edit catatan  
• App bar dengan tombol Edit dan Delete  
• Status badge dengan warna  
• Countdown: “H-15 days”  
• Detail informasi catatan  
• Section: Reminders (list)  
• Button: Add Reminder

## 2.6 Status Management Screen

**Status Management:** Pengaturan status dan aturan  
• App bar dengan title “Status Rules”  
• List status dengan drag to reorder  
• Setiap item: Nama, warna, trigger days  
• Toggle untuk enable/disable  
• FAB untuk add custom status  
• Info: “Default rules can be modified”

## 2.7 Add/Edit Status Screen

**Add/Edit Status:** Form kustomisasi status  
• Input: Status Name  
• Color picker (preset + custom)  
• Slider: Trigger Days (0-365)  
• Preview card  
• Tombol Save dan Cancel

## 2.8 Reminder Settings Screen

**Reminder Settings:** Pengaturan notifikasi dan alarm  
• Toggle: Enable Notifications  
• Toggle: Enable Daily Alarm  
• Time picker: Alarm Time  
• Sound selection for alarm  
• Vibration toggle  
• Test notification button

## 2.9 Calendar View Screen

**Calendar View:** Tampilan kalender event  
• Monthly calendar view  
• Dots indicator untuk hari dengan event  
• List event di bawah kalender  
• Swipe untuk ganti bulan  
• Today button untuk kembali ke hari ini

## 2.10 Settings Screen

**Settings:** Pengaturan aplikasi  
• Section: Account  
• Section: Preferences (Language, Theme)  
• Section: Status Rules  
• Section: Notification Settings  
• Section: Data (Export, Backup)  
• Section: About

# 3\. Component Library

## 3.1 Buttons

| **Component** | **Specification** | **Usage** |
| --- | --- | --- |
| Primary Button | Filled, rounded 8px, #3B82F6 | CTA utama |
| Secondary Button | Outlined, rounded 8px, #3B82F6 border | Aksi sekunder |
| Text Button | No background, text only | Aksi minor |
| FAB | Circular, 56dp, elevated | Tambah catatan |
| Icon Button | 48dp touch target, icon only | Toolbar actions |

## 3.2 Cards

| **Component** | **Specification** | **Usage** |
| --- | --- | --- |
| Note Card | 16dp padding, 8dp radius, shadow | List item catatan |
| Status Card | Color indicator, compact | Status picker |
| Summary Card | Icon + number + label | Dashboard stats |

## 3.3 Input Fields

| **Component** | **Specification** | **Usage** |
| --- | --- | --- |
| Text Field | Outlined style, 8dp radius | Title input |
| Text Area | Multi-line, auto-expand | Description |
| Date Picker | Modal, calendar view | Event date |
| Time Picker | Clock or scroll | Alarm time |
| Toggle | Material switch | On/Off settings |

## 3.4 Status Indicators

| **Status** | **Visual** | **Behavior** |
| --- | --- | --- |
| Planned | Gray dot + text | Static, no animation |
| On Track | Blue pill badge | Subtle pulse on update |
| Urgent | Orange pill + icon | Gentle bounce animation |
| Critical | Red pill + alert icon | Pulse animation, prominent |
| Completed | Green checkmark | Check animation on complete |

# 4\. Interaction Patterns

## 4.1 Navigation

\- Bottom Navigation untuk main sections - Back button di App Bar untuk kembali - Deep linking ke note detail dari notifikasi

## 4.2 Gestures

\- Swipe left pada note: Quick actions (Edit, Delete) - Pull to refresh: Update status - Long press: Multi-select - Drag and drop: Reorder status rules

## 4.3 Animations

\- Status change: Color transition 300ms - Card appear: Fade + slide up 200ms - FAB press: Scale down 100ms - Page transition: Slide from right 300ms

# 5\. Responsive Considerations

Karena ini aplikasi mobile, responsive focus pada: - Tablet: 2-column layout untuk list - Foldable: Adaptasi saat screen size berubah - Landscape: Side-by-side view untuk tablet

**JNOTLY**

Just Note Daily

UI/UX Wireframe Document

© 2026 Jnotly Team. All rights reserved.