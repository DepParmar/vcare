# Sky Blue & Cyan Theme - Visual Preview 🎨

## Color Swatches

```
┌────────────────────────────────────────────────────────────┐
│                    PRIMARY COLORS                          │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  ████████  #0099FF - Bright Sky Blue                      │
│  Primary actions, AppBar, Links                           │
│                                                            │
│  ████████  #00D4FF - Cyan Accent                          │
│  Secondary actions, Floating buttons                      │
│                                                            │
│  ████████  #00E5FF - Light Cyan                           │
│  Gradients, Highlights                                    │
│                                                            │
└────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────┐
│                  BACKGROUND & SURFACES                     │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  ████████  #F0F8FF - Alice Blue (Background)              │
│  Main app background color                                │
│                                                            │
│  ████████  #FFFFFF - Pure White (Surface)                 │
│  Cards, dialogs, input fields                             │
│                                                            │
└────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────┐
│                    TEXT COLORS                             │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  ████████  #003D7A - Dark Blue (Primary Text)             │
│  Headlines, body text                                     │
│                                                            │
│  ████████  #0066CC - Medium Blue (Secondary Text)         │
│  Labels, captions, hints                                  │
│                                                            │
└────────────────────────────────────────────────────────────┘

┌────────────────────────────────────────────────────────────┐
│                   STATUS COLORS                            │
├────────────────────────────────────────────────────────────┤
│                                                            │
│  ████████  #00B36B - Teal Green (Success)                 │
│  Completed rentals, positive actions                      │
│                                                            │
│  ████████  #FFA500 - Orange (Warning)                     │
│  Pending rentals, alerts, incomplete orders               │
│                                                            │
│  ████████  #FF4444 - Red (Error)                          │
│  Errors, delete actions, failures                         │
│                                                            │
└────────────────────────────────────────────────────────────┘
```

## Screen Component Layout

### User Home Screen
```
┌────────────────────────────────────────────┐
│  ████ V Care          [search] [menu]      │  AppBar - Sky Blue
├────────────────────────────────────────────┤
│                                            │
│  Featured: [Gradient Banner]               │  Background - Alice Blue
│  ┌──────────────┐  ┌──────────────┐       │  Cards - White with shadow
│  │  Toy Card    │  │  Toy Card    │       │
│  │ ┌──────────┐ │  │ ┌──────────┐ │       │
│  │ │  Image   │ │  │ │  Image   │ │       │
│  │ └──────────┘ │  │ └──────────┘ │       │
│  │ Name         │  │ Name         │       │
│  │ ₹100/period  │  │ ₹150/period  │       │
│  │ Stock: 5     │  │ Stock: 3     │       │
│  │ [Rent Now]   │  │ [Rent Now]   │       │  Button - Sky Blue
│  └──────────────┘  └──────────────┘       │
│                                            │
│  More toys...                              │
│                                            │
└────────────────────────────────────────────┘
                    ▲
                    │
              FAB - Cyan Circle
```

### Admin Order Management Screen
```
┌────────────────────────────────────────────┐
│  ████ Admin Dashboard [add toy] [more]     │  AppBar - Sky Blue
├────────────────────────────────────────────┤
│                                            │
│  Pending Orders (█ Status)                 │
│  ┌──────────────────────────────────────┐  │
│  │ Order #1234                          │  │  Card - White
│  │ User: John Doe | 9876543210          │  │  Status: Orange badge
│  │ Toys: Bike, Scooter                  │  │
│  │ Pickup: 2025-10-30 | 9am-1pm         │  │
│  │ [✓ Confirm]  [✗ Cancel]              │  │  Buttons - Sky Blue
│  └──────────────────────────────────────┘  │
│                                            │
│  ┌──────────────────────────────────────┐  │
│  │ Order #1235                          │  │
│  │ User: Jane Smith | 9876543211        │  │
│  │ Toys: Doll, Building Set             │  │
│  │ Status: ✓ Completed (Green)          │  │
│  │ [View Details]                       │  │
│  └──────────────────────────────────────┘  │
│                                            │
└────────────────────────────────────────────┘
```

### Input Form Example
```
┌────────────────────────────────────────────┐
│  ████ Add Toy                              │  AppBar - Sky Blue
├────────────────────────────────────────────┤
│                                            │
│  Toy Name                                  │  Label - Medium Blue
│  ┌────────────────────────────────────────┐│  Input - White with
│  │ Enter toy name...                      ││  Sky Blue border
│  └────────────────────────────────────────┘│
│                                            │
│  Description                               │
│  ┌────────────────────────────────────────┐│
│  │ Enter toy description...               ││
│  │                                        ││
│  └────────────────────────────────────────┘│
│                                            │
│  Rent Price (₹)                            │
│  ┌────────────────────────────────────────┐│
│  │ 100                                    ││
│  └────────────────────────────────────────┘│
│                                            │
│  Stock                                     │
│  ┌────────────────────────────────────────┐│
│  │ 5                                      ││
│  └────────────────────────────────────────┘│
│                                            │
│  Images (0/4)                              │  Count badge
│  [+ Add Images]                            │  Button - Sky Blue
│                                            │
│  ┌─────────────────────────────────┐      │
│  │ [Create Toy]  [Cancel]          │      │  Action buttons
│  └─────────────────────────────────┘      │
│                                            │
└────────────────────────────────────────────┘
```

### Alert & Status Examples
```
┌────────────────────────────────────────────┐
│  🟡 Incomplete Rentals                     │  Orange - Attention
│  You have 2 incomplete rentals.             │
│  Complete payment to finish your order.    │
│  ┌──────────────────────────────────────┐  │
│  │ Toy: Bicycle                         │  │
│  │ [Complete with OTP]                  │  │
│  └──────────────────────────────────────┘  │
└────────────────────────────────────────────┘

┌────────────────────────────────────────────┐
│  ✓ Order Confirmed                         │  Green - Success
│  Your rental order #1234 is confirmed!     │
│  Pickup: Oct 30, 2025 at 9am               │
└────────────────────────────────────────────┘

┌────────────────────────────────────────────┐
│  ✗ Error                                   │  Red - Error
│  Failed to create rental order.            │
│  Please try again or contact support.      │
│  [Retry] [Support]                         │
└────────────────────────────────────────────┘
```

## Gradient Examples

### Primary Gradient (Sky Blue → Cyan)
```
    ┌──────────────────────┐
    │ ▓▓▓░░░░░░░░░░░░░░░░ │
    │ ▓▓▓░░░░░░░░░░░░░░░░ │
    │ ▓▓▓░░░░░░░░░░░░░░░░ │
    │ ▓▓▓░░░░░░░░░░░░░░░░ │
    │ ▓▓▓░░░░░░░░░░░░░░░░ │
    └──────────────────────┘
    Dark Sky Blue → Light Cyan
    Used for: Hero sections, Feature highlights
```

### Accent Gradient (Cyan → Light Cyan)
```
    ┌──────────────────────┐
    │ ░░░░░░░░░░░░░░░░░░░░ │
    │ ░░░░░░░░░░░░░░░░░░░░ │
    │ ░░░░░░░░░░░░░░░░░░░░ │
    │ ░░░░░░░░░░░░░░░░░░░░ │
    │ ░░░░░░░░░░░░░░░░░░░░ │
    └──────────────────────┘
    Cyan → Very Light Cyan
    Used for: Secondary features, Decorations
```

## Spacing & Sizing

```
Border Radius Consistency:
┌─────────────────┐
│   Button: 12px  │  Small-medium curves
└─────────────────┘

┌──────────────────┐
│   Card: 12px     │  Consistent with buttons
└──────────────────┘

┌───────────────────┐
│  Dialog: 16px     │  Slightly more rounded
└───────────────────┘

┌──────────────────────┐
│  BottomSheet: 20px   │  Most rounded (at top)
└──────────────────────┘
```

## Shadow & Elevation

```
Cards & FAB: 2-4px shadow
┌──────────────────┐
│ ┌──────────────┐ │
│ │    Card      │ │  Subtle elevation
│ └──────────────┘ │
└──────────────────┘
     ▀▀▀▀▀▀▀▀▀▀▀
     Shadow

AppBar: No shadow (flat design)
┌────────────────────┐
│ Toolbar            │  Clean, modern look
└────────────────────┘
```

## Responsive Design

The theme scales beautifully across devices:
- **Phone**: Full width cards, padded content
- **Tablet**: Multi-column layouts, larger touch targets
- **Desktop**: Wide layout, sidebar navigation

All colors remain consistent and accessible.

## Dark Mode Considerations

Future dark theme would use:
- Dark Blue backgrounds (#0A1428)
- Light Cyan text accents
- Cyan for primary actions
- Similar color relationships for consistency
