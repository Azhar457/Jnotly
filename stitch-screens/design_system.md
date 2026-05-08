# Design System Document: The Executive Planner

## 1. Overview & Creative North Star
**Creative North Star: "The Architectural Editor"**
Event organization is a chaotic discipline; this design system brings order through calm, editorial precision. We are moving away from the "cluttered utility" of standard productivity apps toward a high-end, tactile experience that feels like a premium physical planner.

The "Architectural Editor" approach prioritizes:
*   **Intentional White Space:** Space is not "empty"; it is a functional tool used to group information without the need for visual "noise."
*   **Asymmetric Sophistication:** Moving away from rigid, centered grids to favor left-heavy editorial alignments that guide the eye naturally.
*   **Tonal Authority:** Using color not just for decoration, but as a structural material to define hierarchy.

## 2. Colors & Surface Philosophy
This system leverages Material Design 3 logic but executes it with a "Quiet Luxury" aesthetic. We replace harsh lines with tonal shifts.

### The Palette
*   **Primary (`#0058be`):** Our "Command Blue." Use this for high-impact actions and key focus states.
*   **Surface Tiers:**
    *   `surface_container_lowest`: `#ffffff` (Pure white for primary cards/content).
    *   `background`: `#f8f9ff` (The canvas for the entire app).
    *   `surface_container_low`: `#eff4ff` (Subtle nesting for secondary groupings).
*   **Status Tonalities:** 
    *   `Planned`: `#94A3B8` (Slate Gray)
    *   `Urgent`: `#F59E0B` (Amber)
    *   `Critical`: `#EF4444` (Ruby)
    *   `Completed`: `#10B981` (Emerald)

### The "No-Line" Rule
**Explicit Instruction:** Do not use 1px solid borders to separate sections. 
Boundaries must be defined by background color shifts. For example, a `surface_container_low` section sitting on a `background` canvas provides enough contrast for the human eye to perceive a boundary without the "trapped" feeling of a border.

### The "Glass & Gradient" Rule
To elevate the app from "Standard Utility" to "Premium Tool":
*   **Floating Elements:** Use `surface_variant` with 80% opacity and a 20px Backdrop Blur for Top App Bars or Floating Action Buttons. This allows the event data to bleed through, creating a sense of depth.
*   **Signature Gradients:** For main CTAs or "Hero" event cards, use a subtle linear gradient from `primary` (#0058be) to `primary_container` (#2170e4) at a 135° angle.

## 3. Typography
We utilize **Inter** for its neutral, architectural clarity. The hierarchy is designed to feel like a high-end magazine masthead.

*   **Display (Large/Medium):** Reserved for "Event Countdown" or "Daily Summary" numbers. Use `-0.02em` letter spacing to feel tight and custom.
*   **Headline (Small):** Use for Page Titles. Always left-aligned with a generous top margin to create an editorial "header" feel.
*   **Title (Medium/Small):** Your primary navigation and card headings. Use a slightly heavier weight (Medium 500) than body text.
*   **Body (Large/Medium):** The workhorse. Maintain a line height of `1.5` to ensure readability during high-stress event management.
*   **Labels:** Use for metadata (timestamps, guest counts). Always in `on_surface_variant` (#424754) to recede visually.

## 4. Elevation & Depth
We abandon the 2014-era drop shadow in favor of **Tonal Layering.**

### The Layering Principle
Depth is achieved by stacking surface tokens. 
*   **Level 0 (Base):** `background` (#f8f9ff).
*   **Level 1 (Section):** `surface_container_low` (#eff4ff) used for large content blocks.
*   **Level 2 (Active Card):** `surface_container_lowest` (#ffffff) for the interactive units.

### Ambient Shadows
If a "floating" effect is required (e.g., a modal or FAB):
*   **Shadow Color:** Use a tinted version of `on_surface` (Dark Slate) at 6% opacity.
*   **Blur:** Use high values (16px to 32px) to mimic natural, ambient light.

### The "Ghost Border" Fallback
If contrast testing fails, use a "Ghost Border": `outline_variant` (#c2c6d6) at **15% opacity**. It should be felt, not seen.

## 5. Components

### Buttons
*   **Primary:** 16px radius. Gradient fill (Primary to Primary Container). White text.
*   **Secondary:** 16px radius. `surface_container_high` fill with `primary` text. No border.
*   **Tertiary:** No fill, no border. `primary` text. Used for low-emphasis actions like "Cancel."

### Cards & Lists
*   **Constraint:** Zero dividers. Use `24px` of vertical white space to separate list items.
*   **Interaction:** On tap, a card should transition from `surface_container_lowest` to `surface_container_high` rather than showing a shadow.

### Status Chips
*   **The Look:** Soft, high-chroma backgrounds with dark text. 
*   **Style:** 9999px (pill) radius. Use the status colors at 12% opacity for the background, and 100% opacity for the text. This ensures the status is visible but doesn't distract from the event title.

### Input Fields
*   **Style:** Minimalist. No bottom line or box border. Use a `surface_container_low` background with an 8px radius. 
*   **Focus State:** The background shifts to `surface_container_lowest` with a 1px `primary` ghost border (20% opacity).

### Specialized Component: The "Timeline Pulse"
For Event Organizers, a custom "Pulse" component shows the current progress of an event. It uses a thin horizontal line in `outline_variant` with a glowing dot in `primary` that uses a 10px outer glow (8% opacity) to signify "Current Time."

## 6. Do's and Don'ts

### Do
*   **Do** embrace asymmetry. Align text to the left and leave the right side open for "breathability."
*   **Do** use color as a status indicator, not a decorative element.
*   **Do** use "Surface Tints" to group related items (e.g., all "Urgent" tasks sit on a very faint orange-tinted surface).

### Don't
*   **Don't** use black (#000000) for text. Always use `on_surface` (Dark Slate) to keep the look sophisticated and soft.
*   **Don't** use standard Material 1px dividers. They create "visual cages" that slow down the professional user.
*   **Don't** use shadows to create depth when a color shift can do the job. 
*   **Don't** cram information. If a screen feels full, use a horizontal scroll (Carousel) for secondary metadata.
