# Spec: Memoir — Indian 30+ User Redesign

## Objective

Redesign the existing Memoir Flutter app (Android + iOS) to feel warm, familiar, and effortless for Indian users aged 30 and above — specifically targeting mothers and women in that generation who may not be heavy smartphone users but want a private space to record memories, track medicines, manage household finances, and store passwords safely.

**Who is the user:** Indian women 30–65+, comfortable with WhatsApp but not technical apps. They want something that feels like opening a personal diary — not a productivity tool.

**Success looks like:** A user can open the app, speak a memory, save it, photograph a receipt and have the amount auto-filled — without reading any instructions.

---

## Decisions Made

| Question | Decision |
|---|---|
| UI Language | English only |
| Voice input language | English (Telugu support deferred to Phase 2) |
| Photo attachments | Yes — receipts + chitti slips, with OCR to extract written content for analysis |
| Onboarding | Guided tour on first launch (3–5 screens) |
| App name | Keep "Memoir" |
| Hindi localization | Phase 2 |

---

## Tech Stack

| Layer | Technology |
|---|---|
| Mobile | Flutter 3.x (Dart) — Android + iOS |
| Backend | .NET 8 Web API (existing — see new endpoints below) |
| Database | Supabase (PostgreSQL) |
| State | Provider (existing pattern) |
| Voice input | `speech_to_text: ^6.6.0` |
| OCR (on-device) | `google_mlkit_text_recognition: ^0.13.0` |
| Image picking | `image_picker: ^1.1.0` |
| Fonts | `google_fonts: ^6.2.1` — Yeseva One (headings) + Hind (body) |
| Number/date formatting | `intl: ^0.19.0` |
| HTTP | `dio` (existing) |

---

## Commands

```bash
# Run on device/emulator
flutter run

# Build Android APK
flutter build apk --release

# Build iOS
flutter build ios --release

# Get/update packages
flutter pub get

# Analyze
flutter analyze

# Tests
flutter test
```

---

## Project Structure

```
flutter/memoir_app/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── models.dart                  ← existing models (unchanged)
│   │   └── chitti_models.dart           ← NEW: ChittiGroup, ChittiMember, ChittiPayment
│   ├── services/
│   │   ├── api_service.dart             ← extend with chitti + photo endpoints
│   │   ├── ocr_service.dart             ← NEW: ML Kit text extraction wrapper
│   │   └── voice_service.dart           ← NEW: speech_to_text wrapper
│   ├── providers/
│   │   ├── auth_provider.dart           ← unchanged
│   │   └── chitti_provider.dart         ← NEW: chitti state
│   ├── utils/
│   │   ├── constants.dart               ← redesigned colors + strings
│   │   ├── theme.dart                   ← redesigned theme
│   │   └── formatters.dart             ← NEW: ₹ formatting, Indian date format
│   ├── screens/
│   │   ├── onboarding/
│   │   │   └── onboarding_screen.dart   ← NEW: 4-page guided tour
│   │   ├── auth_screen.dart             ← visual redesign
│   │   ├── app_shell.dart               ← simplified 5-tab nav
│   │   ├── home_screen.dart             ← redesigned dashboard
│   │   ├── memories_screen.dart         ← larger cards + voice FAB
│   │   ├── finance_screen.dart          ← ₹ formatting + chitti tab
│   │   ├── chitti_screen.dart           ← NEW: chit fund tracker
│   │   ├── health_screen.dart           ← redesigned
│   │   ├── vault_screen.dart            ← redesigned
│   │   ├── timeline_screen.dart         ← moved to Home shortcut
│   │   └── search_screen.dart           ← accessible from app bar
│   └── widgets/
│       ├── add_memory_sheet.dart        ← voice input + photo attach
│       ├── add_finance_sheet.dart       ← receipt photo + OCR autofill
│       ├── add_chitti_sheet.dart        ← NEW: add chitti group / record payment
│       ├── voice_fab.dart               ← NEW: persistent mic button
│       └── ocr_result_card.dart         ← NEW: shows extracted text for confirmation
└── pubspec.yaml
```

---

## Design System

### Color Palette — Indian Warmth

```dart
class AppColors {
  // Primary — deep saffron / kumkum
  static const Color primary       = Color(0xFFD4621A);
  static const Color primaryLight  = Color(0xFFFFF0E0); // sandalwood cream
  static const Color primaryDark   = Color(0xFFB04E10);

  // Section accents — Indian dye palette
  static const Color memoryAccent  = Color(0xFFE8844A); // marigold
  static const Color memoryBg      = Color(0xFFFFF5E6);
  static const Color financeAccent = Color(0xFF2E7D6B); // mehendi green
  static const Color financeBg     = Color(0xFFE8F5F0);
  static const Color chittiAccent  = Color(0xFFC0851A); // turmeric gold
  static const Color chittiBg      = Color(0xFFFFF8E1);
  static const Color healthAccent  = Color(0xFF7B5EA7); // turmeric violet
  static const Color healthBg      = Color(0xFFF0E8F5);
  static const Color vaultAccent   = Color(0xFF1A6B9C); // peacock blue
  static const Color vaultBg       = Color(0xFFE8ECF5);

  // Neutrals
  static const Color background    = Color(0xFFFDF6EE); // warm parchment
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color textPrimary   = Color(0xFF2C1A0E); // deep brown
  static const Color textSecondary = Color(0xFF7A6355); // warm grey-brown
  static const Color divider       = Color(0xFFEDE0D4);
}
```

### Typography

```dart
// Yeseva One — warm serif, feels like a diary
// Hind — designed for Indian readability across all font sizes
textTheme: TextTheme(
  headlineLarge:  GoogleFonts.yesevaOne(fontSize: 30),
  headlineMedium: GoogleFonts.yesevaOne(fontSize: 24),
  titleLarge:     GoogleFonts.hind(fontSize: 20, fontWeight: FontWeight.w600),
  bodyLarge:      GoogleFonts.hind(fontSize: 18),  // minimum body size
  bodyMedium:     GoogleFonts.hind(fontSize: 16),
  labelLarge:     GoogleFonts.hind(fontSize: 16, fontWeight: FontWeight.w600),
)
```

### Touch Targets

- All interactive elements: minimum **56×56 px**
- Bottom nav icons: **32 px** icon, always-visible label
- FAB (mic button): **64 px** diameter
- Form fields: **60 px** height minimum

---

## Feature: Voice Input

Users dictate memories instead of typing.

**Flow:**
1. Persistent mic FAB on Memories screen
2. Tap opens Add Memory sheet with mic active immediately
3. Pulsing waveform animation while listening
4. Recognized text fills description field in real time
5. Tap Save — done

**Package:** `speech_to_text`
**Language:** `en_IN` locale (Indian English accent recognition)
**Permissions:** `RECORD_AUDIO` (Android), `NSMicrophoneUsageDescription` (iOS)
**Fallback:** Drop to keyboard silently if permission denied or device has no mic

---

## Feature: Photo Attachments + OCR Analysis

Users photograph receipts or chitti slips. The app reads the text and pre-fills fields.

### Receipt OCR (Finance screen)

**Flow:**
1. In Add Finance Entry sheet, tap the camera icon
2. Pick from gallery or take photo
3. ML Kit extracts text on-device (no network call)
4. App parses extracted text for:
   - Amount (looks for ₹ symbol, numeric patterns like `1,500` or `1500.00`)
   - Merchant/description (first or second text line)
   - Date (regex for DD/MM/YYYY or Indian date patterns)
5. Pre-fills the form fields — user confirms or edits
6. Photo stored as attachment on the finance record

### Chitti Slip OCR (Chitti screen)

**Flow:**
1. Tap "Add payment from slip" in a chitti group
2. Photograph the handwritten chitti receipt
3. OCR extracts member name, amount, date, auction winner
4. Pre-fills chitti payment form — user confirms

**Package:** `google_mlkit_text_recognition`
**Processing:** On-device only — no image sent to any server
**Storage:** Images stored in app's local document directory (not uploaded in Phase 1)

---

## Feature: Chitti Group Tracker

A chit fund (chitti) is a rotating savings group. 10–30 members each contribute a fixed amount monthly. Each month, one member wins the auction and receives the full pot.

### What the app tracks:

| Entity | Fields |
|---|---|
| ChittiGroup | name, total_members, monthly_amount, start_date, end_date, my_role (organizer/member) |
| ChittiMember | name, phone, auction_month (the month they received the pot) |
| ChittiPayment | member_id, month, amount_paid, paid_on, slip_image_path |
| ChittiAuction | month, winner_member_id, pot_amount, my_bid |

### Chitti screen layout:

- **My Chittis** list — one card per group showing: group name, monthly amount, months remaining, my total paid so far
- Tap a group → Group detail: member list, payment history, upcoming auction date
- **Add payment** button with OCR slip option
- **Summary card** at top: total monthly commitment across all groups (e.g., "You contribute ₹4,500/month across 3 chittis")

### Backend additions needed:

New endpoints (to add to .NET API):

```
GET    /api/chitti                    ← list user's chitti groups
POST   /api/chitti                    ← create group
GET    /api/chitti/{id}               ← group detail with members + payments
PUT    /api/chitti/{id}               ← update group
DELETE /api/chitti/{id}               ← delete group
POST   /api/chitti/{id}/members       ← add member
POST   /api/chitti/{id}/payments      ← record payment
GET    /api/chitti/{id}/payments      ← list payments
```

New DB tables: `ChittiGroups`, `ChittiMembers`, `ChittiPayments`

---

## Feature: Guided Onboarding

First-time users (no JWT token stored) see a 4-screen walkthrough before reaching login.

| Screen | Heading | Content |
|---|---|---|
| 1 | "Your Personal Diary" | Illustration of memories screen. "Write, speak, or photograph your memories" |
| 2 | "Track Your Money" | Finance + chitti illustration. "Record expenses and manage your chitti groups" |
| 3 | "Health, Safe & Simple" | Medicine reminder illustration. "Never miss a medicine. Store passwords safely." |
| 4 | "Your stories, always private" | Lock illustration. "Everything is yours. Password-protected and secure." |

- Swipe or tap Next to advance
- Skip button always visible (top right)
- Page dots at bottom
- Last screen: large "Get Started" button → Auth screen
- Onboarding shown only once (stored in SharedPreferences)

---

## Navigation

5-tab bottom navigation (always labeled):

| Tab | Icon (filled when active) | Label |
|---|---|---|
| Home | `home_rounded` | Home |
| Diary | `auto_stories` | Diary |
| Finance | `account_balance_wallet_rounded` | Money |
| Health | `favorite_rounded` | Health |
| Safe | `lock_rounded` | Safe |

- Chitti accessible from Finance tab (sub-section)
- Timeline accessible from Home (dedicated button)
- Search accessible from app bar (magnifier icon)

---

## Indian UX Conventions

- **Currency:** `₹` symbol, Indian comma placement: `₹1,23,456` (not `₹123,456`)
- **Date display:** `15 Aug 2024` format everywhere
- **Greeting:** `Namaste, [FirstName] 🙏`
- **Empty states:** Warm text + simple illustration, never blank
- **Errors:** Plain English — "Couldn't save. Check your internet and try again." — never error codes
- **Confirmation dialogs:** "Are you sure?" before any delete action
- **Finance labels:** Use familiar Indian terms — "Lent" = "Given", "Borrowed" = "Taken" (evaluate with actual users)

---

## Permissions Summary

| Permission | Platform | Used for |
|---|---|---|
| `RECORD_AUDIO` | Android | Voice input |
| `NSMicrophoneUsageDescription` | iOS | Voice input |
| `READ_MEDIA_IMAGES` / `READ_EXTERNAL_STORAGE` | Android | Image picker |
| `NSPhotoLibraryUsageDescription` | iOS | Image picker |
| `CAMERA` | Android + iOS | Take receipt photo |

All permissions requested contextually (when the feature is first used), not at app launch.

---

## Testing Strategy

| Type | Tool | Scope |
|---|---|---|
| Unit | `flutter_test` | OCR parser, ₹ formatter, chitti summary calculations |
| Widget | `flutter_test` | Each screen renders without crash; onboarding flow completes |
| Integration | Manual on device | Voice → save memory; photo → OCR → finance entry; chitti payment flow |

Tests live in `test/` mirroring `lib/` structure.

---

## Boundaries

**Always do:**
- Use ₹ with Indian comma formatting everywhere money appears
- Keep touch targets ≥ 56 px
- Show a loading indicator for any action that takes >300ms
- Confirm before delete
- Test voice and camera on a real Android device (emulator lacks mic/camera)
- Process photos on-device — never upload raw images in Phase 1

**Ask first:**
- Adding a new bottom nav tab
- Any backend schema changes beyond the chitti tables
- Adding a paid API or cloud service for OCR/AI

**Never do:**
- Show raw API error codes to users
- Font size below 16 px anywhere
- More than 3 taps to complete a core action
- Upload photos to a server without explicit user consent

---

## Success Criteria

- [ ] Onboarding shown on first launch; skipped on subsequent launches
- [ ] User can speak a memory and save it in under 30 seconds
- [ ] User can photograph a receipt; amount and description auto-fill in the finance form
- [ ] Chitti group can be created, members added, and payments recorded
- [ ] Chitti summary shows total monthly commitment across all groups
- [ ] All money values display with ₹ and Indian comma format
- [ ] All text is readable at arm's length on a 6-inch phone (min 18 px body)
- [ ] Home screen shows medicine alert if any are due today
- [ ] App builds and runs on Android and iOS without errors
- [ ] No action requires more than 3 taps from the relevant screen

---

## Phase 2 (Not in scope now)

- Telugu UI language support (`tel` locale)
- Telugu voice input recognition
- Hindi UI language support
- Photo upload to cloud storage (Supabase Storage)
- AI-powered spending analysis from receipts over time
- Chitti group sharing (WhatsApp export of payment receipts)
- Family member access / caregiver view
