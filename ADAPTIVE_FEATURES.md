# Adaptive features in the project

This document shows **where adaptive/responsive behavior already exists** and **where it would be used** (recommended places).

---

## 1. Already in use

### Responsive layout (`lib/widgets/responsive.dart`)
- **Breakpoints**: compact (<600), medium (600–900), expanded (≥900).
- **Helpers**: `screenWidth`/`screenHeight`, `horizontalPadding(context)`, `sectionSpacing(context)`, `gridCrossAxisCount`, `gridChildAspectRatio`, `carouselMaxHeight`, `bodyFontSize`, etc.

### Screens that use responsive helpers
| Location | What’s adaptive |
|----------|------------------|
| `lib/screens/homescreen.dart` | `horizontalPadding(context)`, `horizontalPaddingValue`, carousel height, grid, section spacing |
| `lib/screens/cart_screen.dart` | `horizontalPaddingValue`, `horizontalPadding(context)` |
| `lib/screens/browse_screen.dart` | `horizontalPadding(context)` |
| `lib/screens/wislist.dart` | `horizontalPadding(context)`, `smallSpacing(context)` |
| `lib/screens/landing_page/onboarding/onboarding_screen.dart` | `horizontalPadding(context)` |
| `lib/widgets/product_card.dart` | `LayoutBuilder` + `gridChildAspectRatio(context)`, `smallSpacing(context)` |

### MediaQuery (safe area / insets)
- `lib/screens/product_details/product_details.dart` — `MediaQuery.of(context).padding` for dialog/bottom sheet positions.
- `lib/widgets/address/edit_adress.dart`, `add_address.dart` — `viewInsets.bottom` for keyboard.
- `lib/screens/product_details/buy_now_bottomsheet.dart`, `lib/screens/checkout_screen.dart` — same for bottom sheets.

---

## 2. Where to use adaptive features

### 2.1 Platform-adaptive widgets (iOS vs Android look)

Use Flutter’s built-in `.adaptive()` so controls match the platform (e.g. iOS-style spinner on iOS, Material on Android).

| File | Line / usage | Change |
|------|----------------|--------|
| `lib/screens/product_details/product_details.dart` | ~442 (image placeholder), ~926 (image preview) | `CircularProgressIndicator()` → `CircularProgressIndicator.adaptive()` |
| `lib/screens/product_details/product_details.dart` | Shimmer screen (no indicator; optional) | — |
| `lib/screens/landing_page/verify_email_screen.dart` | ~185, ~194 | `CircularProgressIndicator(...)` → `CircularProgressIndicator.adaptive(...)` |
| `lib/screens/product_details/buy_now_bottomsheet.dart` | ~60, ~691 | `CircularProgressIndicator()` → `CircularProgressIndicator.adaptive()` |
| `lib/screens/checkout_screen.dart` | ~104 | `CircularProgressIndicator()` → `CircularProgressIndicator.adaptive()` |
| `lib/screens/profile/order_history.dart` | ~199, ~344 | `CircularProgressIndicator(...)` → `CircularProgressIndicator.adaptive(...)` |
| `lib/screens/profile/track_order.dart` | ~166, ~429 | Same |
| `lib/widgets/commons.dart` | ~123 | Same (in custom widget) |
| `lib/widgets/webview.dart` | `AlertDialog` (~211, ~243, ~277) | Optionally use `showCupertinoDialog` + `CupertinoAlertDialog` when `Theme.of(context).platform == TargetPlatform.iOS` (or keep Material everywhere for consistency) |
| `lib/screens/profile/account settings/address_screen.dart` | ~217 | `CircularProgressIndicator()` → `CircularProgressIndicator.adaptive()` |
| `lib/screens/homescreen.dart` | ~340, ~510 | Same |
| `lib/screens/cart_screen.dart` | ~63, ~337 | Same |
| `lib/screens/landing_page/sign_in.dart` | ~128 | Same |
| `lib/screens/landing_page/create_account.dart` | ~261 | Same |
| `lib/screens/browse_screen.dart` | ~298 | Same |
| `lib/screens/wislist.dart` | ~71, ~257 | Same |
| `lib/widgets/product_card.dart` | ~117 | Same |
| `lib/screens/profile/profile.dart` | ~95 | Same |
| `lib/widgets/main_screen.dart` | ~97 | Same |

So: **every `CircularProgressIndicator`** can be switched to **`CircularProgressIndicator.adaptive()`** for platform-adaptive loading spinners.

---

### 2.2 Responsive layout (screen-size adaptive)

Use `responsive.dart` in screens that still use fixed `kHorizontalPadding` or fixed sizes so they adapt on tablets and large phones.

| File | Current | Use instead |
|------|--------|-------------|
| **Product details** | | |
| `lib/screens/product_details/product_details.dart` | `kHorizontalPadding` (fixed 17), fixed font sizes, fixed aspect ratio | Import `responsive.dart`; use `horizontalPadding(context)` for scroll content and bottom bar; optionally `sectionSpacing(context)`, `bodyFontSize(context)`; consider `screenWidth(context)` for image aspect on large screens. |
| **Buy now bottom sheet** | | |
| `lib/screens/product_details/buy_now_bottomsheet.dart` | `kHorizontalPadding` | `horizontalPadding(context)` where content is padded. |
| **Checkout** | | |
| `lib/screens/checkout_screen.dart` | Various fixed paddings | `horizontalPadding(context)`, `defaultPadding(context)` / `sectionSpacing(context)` where appropriate. |
| **Address & profile** | | |
| `lib/screens/profile/account settings/address_screen.dart` | `kHorizontalPadding`, `EdgeInsets.all(17)` | `horizontalPadding(context)`, `defaultPadding(context)`. |
| `lib/widgets/address/edit_adress.dart`, `add_address.dart` | Fixed paddings | Same. |
| **Auth / onboarding** | | |
| `lib/screens/landing_page/sign_in.dart` | `kHorizontalPadding` | `horizontalPadding(context)` (or keep fixed for narrow auth layout). |
| `lib/screens/landing_page/create_account.dart` | Same | Same. |
| `lib/screens/landing_page/forgot_password/otp_verification.dart` | Same | Same. |
| `lib/screens/landing_page/forgot_password/new_password.dart` | Same | Same. |
| `lib/screens/landing_page/verify_email_screen.dart` | Same | Same. |
| **Other** | | |
| `lib/widgets/commons.dart` | `EdgeInsets.all(17)` in dialogs/sheets | `EdgeInsets.all(defaultPadding(context))` if dialog has context. |
| `lib/screens/profile/leave_review.dart` | `EdgeInsets.all(17)` | `defaultPadding(context)` where applicable. |
| `lib/screens/profile/account settings/account_security.dart` | `EdgeInsets.all(17)` | Same. |

So: **any screen or bottom sheet that uses `kHorizontalPadding` or fixed 17/16 padding** is a candidate for **`horizontalPadding(context)`** and, where it makes sense, **`defaultPadding(context)`** / **`sectionSpacing(context)`** from `responsive.dart`.

---

### 2.3 Optional: dialogs and sheets (platform-adaptive)

- **Dialogs**: Today the app uses Material `AlertDialog` everywhere (e.g. `lib/widgets/webview.dart`, `lib/widgets/commons.dart`). To make them adaptive, you could show `CupertinoAlertDialog` on iOS and `AlertDialog` on Android (e.g. with `Theme.of(context).platform == TargetPlatform.iOS`).
- **Bottom sheets**: `showModalBottomSheet` is Material; on iPad/large screens you could use a different presentation (e.g. centered or form sheet) if you add tablet-specific layouts later.

---

## 3. Summary

| Category | Already used | Where to use |
|----------|--------------|--------------|
| **Responsive (screen size)** | `responsive.dart`; homescreen, cart, browse, wishlist, product_card, onboarding | Product details, buy now sheet, checkout, address screens, auth screens, profile screens — use `horizontalPadding(context)` and related helpers. |
| **Platform-adaptive widgets** | — | Replace all `CircularProgressIndicator` with `CircularProgressIndicator.adaptive()`; optionally adaptive dialogs on iOS. |
| **Safe area / insets** | Product details, address sheets, buy now, checkout | Already used where needed; can standardize with `padding(context)` from responsive if desired. |

If you want, the next step can be applying these in code (e.g. start with product details + all `CircularProgressIndicator.adaptive()`).
