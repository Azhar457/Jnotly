✨

**JNOTLY**

**GOOGLE STITCH PROMPT**

Prompt untuk Generate UI/UX Wireframe

Mengikuti Standar Google Stitch

Versi 1.0 | April 2026

# 1\. Google Stitch Prompt Guide

Dokumen ini berisi prompt yang dioptimalkan untuk Google Stitch (stitch.withgoogle.com) sesuai dengan standar prompt guide dari Google AI Community.

## 1.1 Struktur Prompt Stitch

Berdasarkan https://discuss.ai.google.dev/t/stitch-prompt-guide/83844, prompt yang efektif untuk Stitch memiliki struktur berikut:

Context - Konteks aplikasi dan tujuannya

Requirements - Fitur dan fungsionalitas yang dibutuhkan

Design Specifications - Spesifikasi desain yang detail

Screens - Daftar screen yang perlu dibuat

Interactions - Pola interaksi pengguna

# 2\. Main Stitch Prompt

**Copy dan paste prompt berikut ke Google Stitch:**

Create a complete mobile app UI/UX design for JNOTLY (Just Note Daily) - a task management app specifically designed for Event Organizers. ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 💼 CONTEXT: Jnotly is a note-taking and task management app for Event Organizers (EO) to track event preparation tasks. The app features an automatic status system that changes task status based on countdown to event date (H-X system). 📌 CORE FEATURES: 1. Notes Management - Create, edit, delete event notes with title, description, and event date 2. Auto Status System - Status changes automatically based on days until event: - Planned (H-60+): Gray #94A3B8 - On Track (H-30 to H-4): Blue #3B82F6 - Urgent (H-3 to H-1): Orange #F59E0B - Critical (H-0): Red #EF4444 - Completed: Green #10B981 3. Customizable Status Rules - Users can modify trigger days and create custom statuses 4. Push Notifications - Alert when status changes 5. Daily Alarm - Recurring alarm with task summary 🎨 DESIGN SPECIFICATIONS: - Platform: Mobile app (iOS/Android) - Style: Modern, clean, professional - Design System: Material Design 3 - Primary Color: #3B82F6 (Blue) - Background: #F8FAFC (Light gray-white) - Surface: #FFFFFF (White) - Text Primary: #1E293B (Dark slate) - Text Secondary: #64748B (Slate) - Border Radius: 8px (cards), 16px (buttons) - Spacing: 8px base unit - Typography: Inter or SF Pro 📱 SCREENS TO DESIGN: 1. SPLASH SCREEN - App logo (pencil + calendar icon concept) - App name: JNOTLY - Tagline: Just Note Daily - Gradient background (blue to indigo) 2. ONBOARDING SCREEN (3 pages) - Page 1: Welcome + app purpose illustration - Page 2: Auto status feature explanation - Page 3: Notification & alarm features - Get Started CTA button 3. HOME / DASHBOARD - App bar: Logo (left), Profile icon (right) - Summary cards row (3 cards): \* Total Notes: count with document icon \* On Track: count with blue indicator \* Urgent: count with orange/red indicator - Filter chips: All, On Track, Urgent, Completed - Notes list with cards showing: \* Title \* Status badge (colored pill) \* Countdown: H-X days \* Event date - FAB (Floating Action Button): + icon for add note - Bottom navigation: Home, Calendar, Settings 4. CREATE NOTE SCREEN - App bar: Back arrow, Title “New Note”, Save button - Form fields: \* Title input (outlined, required) \* Description textarea (outlined, optional) \* Event Date picker (calendar icon) - Status preview section (shows predicted status) - Reminder toggle with time picker 5. NOTE DETAIL SCREEN - App bar: Back, Edit icon, Delete icon - Large status badge with color - Countdown display: “H-15 days until event” - Title and description - Event date card - Reminders section with list - Add Reminder button 6. STATUS MANAGEMENT SCREEN - App bar: Back, Title “Status Rules” - Info banner: “Default rules can be modified” - List of status rules with: \* Drag handle (reorder) \* Color dot \* Status name \* Trigger days (e.g., “30 days before”) \* Toggle switch (enable/disable) - FAB: + icon for add custom status 7. ADD/EDIT STATUS SCREEN - App bar: Back, Title, Save - Status name input - Color picker (preset palette + custom) - Slider: Trigger Days (0-365) - Preview card showing how it will look 8. CALENDAR VIEW SCREEN - App bar: Title “Calendar” - Monthly calendar view - Dots under dates with events - Today button - Event list below calendar 9. NOTIFICATION SETTINGS SCREEN - App bar: Back, Title “Notifications” - Toggle: Enable Push Notifications - Toggle: Enable Daily Alarm - Time picker: Alarm Time (when enabled) - Sound selection for alarm - Vibration toggle 10. SETTINGS SCREEN - App bar: Title “Settings” - Section: Account (profile info) - Section: Preferences \* Language (Indonesia/English) \* Theme (Light/Dark/System) - Section: Status Rules (navigates to status management) - Section: Notification Settings - Section: Data (Export, Backup) - Section: About (version, help) 👆 INTERACTION PATTERNS: - Swipe left on note: Quick actions (Edit, Delete) - Pull to refresh: Update status calculations - Long press: Multi-select mode - Drag and drop: Reorder status rules - Tap on note: Open detail - Tap on FAB: Create new note ✅ DELIVERABLES: Generate all 10 screens as high-fidelity wireframes with: - Proper spacing and layout - All UI elements and components - Correct colors as specified - Realistic content (Indonesian language for labels) - Consistent design across all screens

# 3\. Additional Stitch Prompts

## 3.1 Prompt untuk Komponen Spesifik

Create a UI component library for Jnotly mobile app with these components: 1. NoteCard Component - Shows: Title, status badge, countdown, date - Status badge colors: Gray, Blue, Orange, Red, Green - Swipe actions area - Shadow and rounded corners 2. StatusBadge Component - Pill-shaped with icon - 5 color variants - Small and medium sizes 3. CountdownWidget - Shows: “H-X days” or “Today!” - Color changes based on urgency 4. SummaryCard - Icon + number + label - 3 variants with different accent colors 5. EmptyState - Illustration - Title and description - CTA button Show all components in a component showcase screen.

## 3.2 Prompt untuk Dark Mode

Create dark mode versions of these Jnotly screens: 1. Home Dashboard 2. Note Detail 3. Settings Dark mode specifications: - Background: #0F172A (Dark slate) - Surface: #1E293B (Slate 800) - Text Primary: #F8FAFC (White) - Text Secondary: #94A3B8 (Slate 400) - Keep same accent colors for status badges - Adjust shadows for dark theme

## 3.3 Prompt untuk Icon Set

Create an icon set for Jnotly app with these icons: NAVIGATION ICONS (line style, 24x24): - Home (filled when active) - Calendar - Settings ACTION ICONS: - Add/Plus (for FAB) - Edit/Pencil - Delete/Trash - Back/Arrow - Search - Filter - Notification/Bell - Alarm/Clock STATUS ICONS: - Checkmark (completed) - Alert/Warning (urgent) - Flag (on track) - Calendar (planned) - Fire/Star (critical) Show all icons in an icon grid with labels. Style: Outline icons with 2px stroke, rounded corners.

# 4\. Tips Menggunakan Google Stitch

## 4.1 Best Practices

Selalu mulai dengan context yang jelas tentang aplikasi

Gunakan emoji untuk memisahkan section dengan jelas

Sertakan hex color codes untuk konsistensi warna

Berikan contoh content yang realistis

Spesifikasikan ukuran dan spacing

## 4.2 Iterasi Prompt

Jika hasil pertama tidak sesuai, gunakan prompt iteratif:

ITERASI 1: “Great start! Now add more padding between elements” ITERASI 2: “Change the status badge to be more prominent” ITERASI 3: “Add a bottom navigation bar with Home, Calendar, and Settings icons” ITERASI 4: “Make the colors more vibrant, especially the urgent status”

## 4.3 Export dan Penggunaan

Setelah mendapatkan wireframe dari Stitch: 1. Download sebagai PNG atau SVG 2. Import ke Figma/Adobe XD untuk refinement 3. Gunakan sebagai reference untuk development 4. Extract assets (icons, colors) untuk style guide

**JNOTLY**

Google Stitch Prompt

© 2026 Jnotly Team. All rights reserved.