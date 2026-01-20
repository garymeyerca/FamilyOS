# FamilyOS Design System

This document provides detailed instructions for styling any page in the FamilyOS application to maintain visual consistency.

## Philosophy

FamilyOS uses a **warm, sophisticated, editorial aesthetic**—not juvenile or cartoonish. The design should feel:
- Modern and refined
- Warm and approachable
- Clean with generous whitespace
- Highly readable with large, bold typography

**Never use emojis in the UI.** Use SVG icons instead.

---

## Fonts

Load Google Fonts in the `<head>`:

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Instrument+Serif:ital@0;1&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
```

| Purpose | Font Family | Weight |
|---------|-------------|--------|
| Headlines, display text | `'Instrument Serif', Georgia, serif` | 400-500 |
| Body text, UI elements | `'Inter', -apple-system, sans-serif` | 400, 500, 600 |

---

## Color Palette

```css
:root {
  /* Backgrounds */
  --color-bg: #FAFAF9;           /* Stone-50 - main background */
  --color-surface: #FFFFFF;       /* White - cards, inputs */
  --color-warm: #FDF4E7;          /* Warm cream - accent sections */
  --color-dark: #1C1917;          /* Stone-900 - dark sections */

  /* Text */
  --color-text: #1C1917;          /* Stone-900 - primary text */
  --color-text-secondary: #78716C; /* Stone-500 - secondary text */

  /* Borders */
  --color-border: #E7E5E4;        /* Stone-200 - subtle borders */

  /* Accent - Amber */
  --color-accent: #B45309;        /* Amber-700 - links, highlights */
  --color-accent-hover: #92400E;  /* Amber-800 - hover state */
}
```

### Additional Feature Colors (for icons/badges only)

```css
/* Icon backgrounds with their text colors */
.icon-blue    { background: #DBEAFE; color: #1D4ED8; }
.icon-green   { background: #DCFCE7; color: #15803D; }
.icon-purple  { background: #EDE9FE; color: #7C3AED; }
.icon-amber   { background: #FEF3C7; color: #B45309; }
.icon-rose    { background: #FFE4E6; color: #BE123C; }
.icon-teal    { background: #CCFBF1; color: #0D9488; }
```

---

## Spacing System

Use consistent spacing throughout:

```css
:root {
  --space-xs: 0.5rem;    /* 8px */
  --space-sm: 0.75rem;   /* 12px */
  --space-md: 1rem;      /* 16px */
  --space-lg: 1.5rem;    /* 24px */
  --space-xl: 2rem;      /* 32px */
  --space-2xl: 3rem;     /* 48px */
  --space-3xl: 4rem;     /* 64px */
  --space-4xl: 6rem;     /* 96px */
}
```

---

## Border Radius

```css
:root {
  --radius-sm: 6px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-xl: 16px;
}
```

---

## Typography Scale

### Headlines

| Element | Size | Line Height | Font |
|---------|------|-------------|------|
| Hero title | `clamp(3.25rem, 7vw, 5rem)` | 1.05 | Instrument Serif |
| Section title | `clamp(2.25rem, 5vw, 3rem)` | 1.1 | Instrument Serif |
| Card title | `1.1875rem` (19px) | 1.3 | Inter 600 |
| Page title | `2rem` | 1.2 | Instrument Serif |

### Body Text

| Element | Size | Line Height | Font |
|---------|------|-------------|------|
| Large body | `1.25rem` (20px) | 1.6 | Inter 400 |
| Body | `1rem` (16px) | 1.6 | Inter 400 |
| Small/labels | `0.875rem` (14px) | 1.5 | Inter 500-600 |
| Eyebrow | `0.875rem` uppercase | 1.5 | Inter 600, letter-spacing: 0.1em |

---

## Component Patterns

### Buttons

```css
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: var(--space-xs);
  font-family: var(--font-sans);
  font-weight: 600;
  font-size: 1rem;
  padding: 0.75rem 1.5rem;
  border-radius: var(--radius-md);
  text-decoration: none;
  transition: all 0.15s ease;
  cursor: pointer;
  border: none;
  white-space: nowrap;
}

.btn-lg {
  padding: 1rem 2rem;
  font-size: 1.0625rem;
}

/* Primary - dark background */
.btn-primary {
  background: var(--color-text);
  color: white;
}
.btn-primary:hover {
  background: #292524;
}

/* Secondary - outlined */
.btn-secondary {
  background: var(--color-surface);
  color: var(--color-text);
  border: 1px solid var(--color-border);
}
.btn-secondary:hover {
  border-color: #D6D3D1;
  background: #FAFAF9;
}

/* Accent - amber */
.btn-accent {
  background: var(--color-accent);
  color: white;
}
.btn-accent:hover {
  background: var(--color-accent-hover);
}
```

**Touch targets:** Minimum 48px height for parent views, 64px for child views.

### Cards

```css
.card {
  background: var(--color-surface);
  border: 1px solid var(--color-border);
  border-radius: var(--radius-lg);
  padding: var(--space-xl);
}

.card:hover {
  border-color: #D6D3D1;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.04);
  transform: translateY(-2px);
}
```

### Form Inputs

```css
.input {
  width: 100%;
  padding: var(--space-md);
  font-family: var(--font-sans);
  font-size: 1.125rem;
  border: 1px solid var(--color-border);
  border-radius: var(--radius-md);
  background: var(--color-bg);
  color: var(--color-text);
  transition: all 0.15s ease;
}

.input:focus {
  outline: none;
  border-color: var(--color-accent);
  background: white;
  box-shadow: 0 0 0 3px rgba(180, 83, 9, 0.1);
}

.input::placeholder {
  color: #A8A29E;
}

.input-label {
  display: block;
  font-size: 0.9375rem;
  font-weight: 600;
  color: var(--color-text);
  margin-bottom: var(--space-sm);
}
```

### Section Headers

```css
.section-header {
  text-align: center;
  margin-bottom: var(--space-3xl);
}

.section-eyebrow {
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--color-accent);
  text-transform: uppercase;
  letter-spacing: 0.1em;
  margin-bottom: var(--space-md);
}

.section-title {
  font-family: var(--font-serif);
  font-size: clamp(2.25rem, 5vw, 3rem);
  letter-spacing: -0.02em;
  margin-bottom: var(--space-md);
  font-weight: 500;
}

.section-description {
  font-size: 1.1875rem;
  line-height: 1.6;
  color: var(--color-text-secondary);
  max-width: 560px;
  margin: 0 auto;
}
```

---

## Page Templates

### Auth Pages (Login, Signup)

Structure:
```html
<div class="auth-page">
  <div class="auth-container">
    <header class="auth-header">
      <a href="/" class="auth-logo">FamilyOS</a>
    </header>

    <main class="auth-main">
      <div class="auth-card">
        <h1 class="auth-title">Page Title</h1>
        <p class="auth-subtitle">Supporting text</p>

        <form class="auth-form">
          <!-- Form fields -->
        </form>
      </div>

      <p class="auth-footer">
        Footer link text
      </p>
    </main>
  </div>
</div>
```

Key styles:
- Center the card vertically and horizontally
- Max-width of 420px for the card
- Use the warm background (`--color-bg`)
- Card has subtle shadow and border

### Dashboard Pages

Structure:
```html
<div class="dashboard">
  <header class="dashboard-header">
    <!-- Logo, user info, actions -->
  </header>

  <main class="dashboard-main">
    <div class="dashboard-container">
      <!-- Content sections -->
    </div>
  </main>
</div>
```

Key styles:
- Sticky header with border-bottom
- Max-width container (1200px for parent, 600px for child)
- Sections with consistent spacing

### Child-Facing Pages

For child login and PIN entry:
- Use warmer, more inviting colors
- Larger touch targets (64px minimum)
- Simpler, cleaner layouts
- Warm gradient backgrounds using amber/stone tones
- Large, friendly typography

---

## Subtle Effects

### Grain Texture

Add subtle texture to backgrounds:

```css
.page::before {
  content: '';
  position: fixed;
  inset: 0;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 256 256' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noise'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='4' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noise)'/%3E%3C/svg%3E");
  opacity: 0.03;
  pointer-events: none;
  z-index: 0;
}
```

### Animations

```css
@media (prefers-reduced-motion: no-preference) {
  .fade-in {
    opacity: 0;
    transform: translateY(16px);
    animation: fadeIn 0.5s ease forwards;
  }

  .fade-in-delay-1 { animation-delay: 0.1s; }
  .fade-in-delay-2 { animation-delay: 0.2s; }

  @keyframes fadeIn {
    to {
      opacity: 1;
      transform: translateY(0);
    }
  }
}
```

---

## SVG Icons

Use inline SVGs with these properties:
- `fill="none"`
- `stroke="currentColor"`
- `stroke-width="2"` (or 1.5 for smaller icons)
- `stroke-linecap="round"`
- `stroke-linejoin="round"`
- `viewBox="0 0 24 24"`

Common icon sizes:
- Navigation: 20-24px
- Buttons: 16-20px
- Feature icons: 24px in a 48px container

---

## Responsive Breakpoints

```css
/* Mobile first, then scale up */
@media (min-width: 640px)  { /* sm */ }
@media (min-width: 768px)  { /* md */ }
@media (min-width: 1024px) { /* lg */ }
@media (min-width: 1280px) { /* xl */ }
```

Key responsive behaviors:
- Single column on mobile, multi-column on desktop
- Reduce spacing on mobile (`--space-3xl` instead of `--space-4xl`)
- Stack buttons vertically on mobile
- Hide secondary nav links on mobile

---

## Links

```css
/* In-page links (amber accent) */
.link {
  color: var(--color-accent);
  text-decoration: none;
  font-weight: 500;
  transition: color 0.2s;
}
.link:hover {
  color: var(--color-accent-hover);
}

/* Navigation links (subtle) */
.nav-link {
  color: var(--color-text-secondary);
  text-decoration: none;
  font-weight: 500;
  transition: color 0.2s;
}
.nav-link:hover {
  color: var(--color-text);
}
```

---

## Flash Messages / Alerts

```css
.alert {
  padding: var(--space-md) var(--space-lg);
  border-radius: var(--radius-md);
  font-size: 1rem;
  margin-bottom: var(--space-lg);
}

.alert-error {
  background: #FEF2F2;
  border: 1px solid #FECACA;
  color: #991B1B;
}

.alert-success {
  background: #F0FDF4;
  border: 1px solid #BBF7D0;
  color: #166534;
}

.alert-warning {
  background: #FFFBEB;
  border: 1px solid #FDE68A;
  color: #92400E;
}
```

---

## Do's and Don'ts

### Do:
- Use warm, stone-based neutrals
- Use Instrument Serif for headlines
- Use Inter for body and UI text
- Keep typography large and readable
- Use amber as the primary accent color
- Add subtle grain texture to backgrounds
- Maintain generous whitespace

### Don't:
- Use emojis anywhere in the UI
- Use bright, saturated colors (like indigo-600)
- Use small, hard-to-read text
- Use generic system fonts
- Create busy, cluttered layouts
- Use multiple competing accent colors
- Forget touch target sizes for interactive elements

---

## Quick Reference: CSS Variables

Copy this block to any page's `<style>` section:

```css
:root {
  --color-bg: #FAFAF9;
  --color-surface: #FFFFFF;
  --color-text: #1C1917;
  --color-text-secondary: #78716C;
  --color-border: #E7E5E4;
  --color-accent: #B45309;
  --color-accent-hover: #92400E;
  --color-warm: #FDF4E7;
  --color-dark: #1C1917;
  --font-serif: 'Instrument Serif', Georgia, serif;
  --font-sans: 'Inter', -apple-system, sans-serif;
  --space-xs: 0.5rem;
  --space-sm: 0.75rem;
  --space-md: 1rem;
  --space-lg: 1.5rem;
  --space-xl: 2rem;
  --space-2xl: 3rem;
  --space-3xl: 4rem;
  --space-4xl: 6rem;
  --radius-sm: 6px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-xl: 16px;
}
```
