✏

**JNOTLY**

Just Note Daily - Aplikasi Pencatatan Event Organizer

**PRODUCT REQUIREMENTS DOCUMENT**

Versi 1.0 | April 2026

**Daftar Isi**

(Klik kanan pada daftar isi dan pilih “Update Field” untuk memperbarui nomor halaman)

1\. Executive Summary 3

2\. Deskripsi Produk 4

3\. Kebutuhan Fitur 5

4\. User Stories 7

5\. Non-Functional Requirements 8

6\. Success Metrics 9

# 1\. Executive Summary

Jnotly (Just Note Daily) adalah aplikasi mobile yang dirancang khusus untuk Event Organizer (EO) dalam mengelola dan memantau tugas-tugas terkait penyelenggaraan acara. Aplikasi ini menyediakan sistem pencatatan dengan fitur penjadwalan cerdas yang secara otomatis mengubah status tugas berdasarkan jarak waktu menuju hari-H acara.

## 1.1 Tujuan Produk

Memberikan solusi pencatatan dan manajemen tugas yang efisien bagi Event Organizer dengan sistem status otomatis berbasis waktu, notifikasi, dan alarm pengingat harian.

## 1.2 Target Pengguna

- Event Organizer profesional
- Wedding Organizer
- Corporate Event Planner
- Personal Assistant untuk manajemen acara

# 2\. Deskripsi Produk

## 2.1 Konsep Dasar

Jnotly mengadopsi konsep “Time-Based Status Management” dimana setiap catatan/tugas memiliki status yang berubah secara otomatis berdasarkan hitungan mundur menuju tanggal acara. Sistem ini membantu EO untuk memprioritaskan tugas dengan lebih efektif.

## 2.2 Nilai Proposisi

1.  **Otomatisasi Status**: Status tugas berubah otomatis berdasarkan waktu
2.  **Fleksibilitas**: Pengguna dapat menyesuaikan aturan status sesuai kebutuhan
3.  **Multi-Notifikasi**: Notifikasi push dan alarm harian
4.  **Kustomisasi**: Buat status kustom sesuai alur kerja tim

# 3\. Kebutuhan Fitur

## 3.1 Fitur Utama

### 3.1.1 Manajemen Catatan (Notes Management)

| **Fitur** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Create Note | Membuat catatan baru dengan judul, deskripsi, dan tanggal acara | High |
| Edit Note | Mengubah detail catatan yang sudah dibuat | High |
| Delete Note | Menghapus catatan yang tidak diperlukan | High |
| Archive Note | Mengarsipkan catatan untuk referensi masa depan | Medium |
| Duplicate Note | Menduplikasi catatan untuk acara serupa | Medium |

### 3.1.2 Sistem Status Otomatis (Auto Status System)

Sistem status default dengan aturan berbasis hitungan mundur (H-X):

| **Status** | **Trigger** | **Warna** | **Keterangan** |
| --- | --- | --- | --- |
| Planned | H-60 atau lebih | Gray #94A3B8 | Tugas direncanakan |
| On Track | H-30 sampai H-4 | Blue #3B82F6 | Dalam proses |
| Urgent | H-3 sampai H-1 | Orange #F59E0B | Segera dikerjakan |
| Critical | H-0 (Hari H) | Red #EF4444 | Hari ini! |
| Completed | Manual set | Green #10B981 | Selesai |

### 3.1.3 Kustomisasi Status

| **Fitur** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Edit Default Rules | Mengubah aturan default status (H-30, H-3, dll) | High |
| Create Custom Status | Membuat status baru dengan nama dan warna kustom | High |
| Set Status Trigger | Menentukan trigger waktu untuk setiap status | High |
| Status Color Picker | Memilih warna untuk setiap status | Medium |
| Status Priority | Mengatur prioritas status | Medium |

### 3.1.4 Notifikasi dan Alarm

| **Fitur** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Push Notification | Notifikasi push saat status berubah | High |
| Daily Alarm | Alarm pengingat harian untuk tugas mendesak | High |
| Custom Reminder | Pengingat kustom pada waktu tertentu | High |
| Notification Settings | Pengaturan preferensi notifikasi | Medium |
| Snooze Feature | Menunda notifikasi untuk ditinjau nanti | Low |

## 3.2 Fitur Tambahan

| **Fitur** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Dashboard Overview | Tampilan ringkasan semua tugas berdasarkan status | Medium |
| Calendar View | Integrasi kalender untuk melihat tugas per tanggal | Medium |
| Search & Filter | Pencarian dan filter catatan | Medium |
| Data Export | Mengekspor data ke PDF atau Excel | Low |
| Dark Mode | Tampilan mode gelap | Low |

# 4\. User Stories

## 4.1 Sebagai Event Organizer

**US-001:** Saya ingin membuat catatan tugas dengan tanggal acara agar bisa memantau persiapan acara

**US-002:** Saya ingin melihat status tugas berubah otomatis saat mendekati hari-H agar tahu prioritas kerja

**US-003:** Saya ingin menerima notifikasi saat tugas menjadi urgent agar tidak terlewat

**US-004:** Saya ingin mengatur alarm harian untuk tugas penting agar selalu diingatkan

**US-005:** Saya ingin bisa mengubah aturan status sesuai kebutuhan acara saya

## 4.2 Sebagai Team Leader EO

**US-006:** Saya ingin membuat status kustom untuk alur kerja tim saya

**US-007:** Saya ingin melihat dashboard overview semua tugas tim

# 5\. Non-Functional Requirements

## 5.1 Performance

| **Aspek** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Response Time | Aplikasi merespons interaksi dalam < 2 detik | High |
| Load Time | Halaman utama dimuat dalam < 3 detik | High |
| Offline Support | Aplikasi dapat diakses offline dengan fitur terbatas | Medium |

## 5.2 Security

| **Aspek** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Data Encryption | Data disimpan dengan enkripsi AES-256 | High |
| Local Storage | Data utama disimpan secara lokal di perangkat | High |
| Backup | Opsi backup ke cloud (opsional) | Medium |

## 5.3 Compatibility

| **Aspek** | **Deskripsi** | **Prioritas** |
| --- | --- | --- |
| Platform | Android 8.0+ dan iOS 14+ | High |
| Screen Sizes | Responsive untuk berbagai ukuran layar | High |
| Localization | Bahasa Indonesia (default) dan English | Medium |

# 6\. Success Metrics

| **Metrik** | **Target** | **Cara Ukur** |
| --- | --- | --- |
| User Acquisition | 1000 downloads/bulan | Analytics |
| Daily Active Users | 40% dari total users | Analytics |
| Task Completion Rate | \> 80% | In-app tracking |
| User Retention | 60% setelah 30 hari | Cohort analysis |
| App Store Rating | \> 4.5 stars | Store reviews |

**JNOTLY**

Just Note Daily

Product Requirements Document

© 2026 Jnotly Team. All rights reserved.