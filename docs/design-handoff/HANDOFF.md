# Coinsole (`~$ coinsole`) — Flutter Engineering Handoff (Phase 6)

- **Source of Truth (Design File):** [coinsole.figcraft](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/coinsole.figcraft) — 2 clean production pages (`Mobile Screens`: 37 screens · `Components`: Design System Board, 52 live icon/brand components, 3 Component Sets, 35 Variables, 19 Styles)
- **Exported Flutter Tokens:** [coinsole_tokens.dart](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/assets/coinsole_tokens.dart)
- **Exported Assets & Flow Previews:** `projects/coinsole/assets/handoff/` (`brand_pixel_mark.svg`, `00_design_system_board.png`, `01_unlock_flow.png` – `08_settings_forms.png`)
- **Target Flutter Codebase:** `/Users/admin/Desktop/Connecthink/personal-space/coinsole/coinsole-app`
- **Design System Spec:** [DESIGN.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/DESIGN.md) · **Product Spec:** [PRODUCT.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/PRODUCT.md)
- **Line-Entry Parser Spec:** `docs/superpowers/specs/2026-12-15-line-entry-design.md` (inside Flutter repo)

---

## 1. Rebrand Checklist (`Pixel Pocket` → `Coinsole`)

| Surface | Copy / Asset | Notes |
| --- | --- | --- |
| App display name (Android/iOS, Store, Unlock) | **`Coinsole`** | Official brand name (`Coin` + `Console`). |
| Home screen terminal header | **`~$ coinsole`** | `18px` Medium `#F0ECE4`, `IBM Plex Mono`, open header on `#0E0E0F`. |
| Splash / Unlock brand mark | **`~$_`** ([brand_pixel_mark.svg](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/assets/handoff/brand_pixel_mark.svg)) | White `~` (`#F0ECE4`) + Gold `$_` (`#FFD65A`). **Never recolor to red on PIN error** — keep true brand colors across all Unlock states. |
| UI language | **English** | All UI chrome, labels, dialogs, and validation copy standardized to English (Rp currency & user transaction notes remain natural Indonesian/English). |

---

## 2. Design Tokens & Theme Migration (`lib/core/theme/`)

Copy values directly from [coinsole_tokens.dart](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/assets/coinsole_tokens.dart) into `lib/core/theme/app_color.dart`, `app_spacing.dart`, `app_sizing.dart`, and `app_text_style.dart`:

### 2.1 Color Tokens (`Deep Obsidian`)
- **Surfaces:** `canvas #0E0E0F` · `card #171719` · `elevated / hairline #222225` · `border #2C2C30` · `keyboardTray #09090A` · `dotTrack #34343A` · `receiptDash #5C5652`
- **Ink (WCAG AA verified):** `primary #F0ECE4` (`16.5:1`) · `secondary #B0A898` (`8.2:1`) · `muted #968C82` (`5.8:1` on `#0E0E0F`, `5.2:1` on `#171719`)
- **Accent & Semantic:** `gold #FFD65A` · `goldBorder #4A4024` · `income #2EA043` · `incomeLow #164A2C` · `expense #F06464` · `expenseMid #C94145` · `dangerBg #2A1315` · `dangerBorder #C84E50`
- **Data Palette (Accounts & Categories):** `BCA #7FB0E8` · `Jago #E8B86B` · `GoPay #64D2DE` · `DANA #6AA6F0` · `Cash #6BBF7A` · `Housing #D4A39A` · `Meal #E07A5F` · `Coffee #A67B68`

### 2.2 Typography (`IBM Plex Mono`)
- Single font family: **`IBM Plex Mono`** (fallback `Fira Code`; **never** `JetBrains Mono`).
- Always enable **`FontFeature.tabularFigures()` (`tnum`)** on every currency figure, percentage, date, and counter.
- Scale: `24px Med` (Home Allowance Hero) · `23px Med` (Chart Net Hero) · `18px Med` (`~$ coinsole`) · `16px Reg` (Screen Headers) · `14px SemiBold` (Dialog Titles) · `12px Reg/Med` (Body / List Primary / Amounts) · `11px Reg` (Secondary / Input Buffer) · `10px / 9px` (Mono Meta / Sublabels).

### 2.3 Iconography Contract
- **100% `pixelarticons`** (`package:pixelarticons/pixel.dart`) across all screens: `Pixel.eye`, `Pixel.eyeclosed`, `Pixel.lock`, `Pixel.clock`, `Pixel.calendar`, `Pixel.label`, `Pixel.wallet`, `Pixel.clouddone`, `Pixel.cloud`, `Pixel.search`, `Pixel.trash`, `Pixel.arrowleft`, `Pixel.chevronleft`, `Pixel.chevronright`, `Pixel.chevrondown`, `Pixel.chevronup`, `Pixel.close`, `Pixel.check`, `Pixel.plus`, `Pixel.menu`, `Pixel.delete`, `Pixel.archive`, `Pixel.cornerdownleft`, `Pixel.warningbox`.
- **Single intentional exception:** The **4-Square Live Mini-Map Bento Menu** button (`16×16px` grid of four `6×6px` squares, `4px` gap) in the bottom chrome.

---

## 3. New & Updated Core Widgets (`lib/core/widgets/`)

### 3.1 `BayerDitherBar` (New `CustomPainter`)
Used on **Home** (`Today's allowance`, `Budget · 3`), **Unlock** (`30s Cooldown`), and **Chart** (`Expense Breakdown`).
- **Height:** `8px` (`12px` container when vertical pace marker is shown on Budget bars).
- **Exact pixel geometry (4px pitch, `2×2px` squares, 3 rows at `y = 0, 3, 6`):**
  1. **Solid fill** from `x = 0` to `w` (snapped to nearest `4px` grid step, `cornerRadius: 1.0`).
  2. **Clean `2px` dark gap** (`w..w+2`) — **no** dark track dots behind solid fill or inside this gap.
  3. **Bayer 5-column transition** (using bar color over dark surface, with underlying `#34343A` dots omitted at colored positions):
     - Col `0` (`x = w + 2`): `y = [0, 3, 6]` @ `opacity 0.95`
     - Col `1` (`x = w + 6`): `y = [0, 6]` @ `0.72` (dot at `y = 3` is `#34343A`)
     - Col `2` (`x = w + 10`): `y = [3]` @ `0.72`, `y = [6]` @ `0.45` (dot at `y = 0` is `#34343A`)
     - Col `3` (`x = w + 14`): `y = [0]` @ `0.45` (dots at `y = 3, 6` are `#34343A`)
     - Col `4` (`x = w + 18`): `y = [3]` @ `0.24` (dots at `y = 0, 6` are `#34343A`)
  4. **Empty track (`x >= w + 22`, every `4px`):** all 3 rows `y = [0, 3, 6]` in `#34343A`.
  5. **Optional Pace Marker (Budget bars only):** `2×12px` solid `#F0ECE4` vertical tick at `(elapsedDays / totalDays) * trackWidth`.

### 3.2 `BentoCommandBar` (Replaces `pixel_bottom_nav.dart`)
Single-bar bottom chrome (`46px` bar height, `79px` total with safe area, `#0E0E0F` with `1px #222225` top divider) shared across `Home`, `History`, `Chart`, and `Settings`:
- **Left (`Expanded`):** Terminal prompt bar `#171719`, `1.5px #2C2C30` border, radius `2px`: `$` (`#FFD65A`) + block cursor `7×15px` (`#FFD65A`) + `add transaction...` (`#968C82`) + right `32×30px` gold return key (`#FFD65A`, `Pixel.cornerdownleft` `#0E0E0F`). Tap opens `V3` (`NEW ENTRIES`) with keyboard raised.
- **Right (`46×46px` touch target):** 4-Square Live Mini-Map Bento button (`#171719`, `1.5px #2C2C30`, radius `2px`):
  - Active square `#FFD65A`, inactive `#F0ECE4`:
    - Top-Left = **Home** · Top-Right = **History** · Bottom-Left = **Chart** · Bottom-Right = **Settings**
  - Tap toggles **2×2 Command Grid** overlay right above the bar (button flips to `#FFD65A` border + `Pixel.close` `#FFD65A`), showing live glanceable stats (`Home · Rp 362k/day`, `History · 14 entries`, `Chart · 67% pace`, `Settings · accounts · pin`) + footer quick action `Lock app (PIN)` & `swipe bar ↔ switch`.

### 3.3 `PixelToggle` & `PixelConfirmDialog` (`pixel_confirm_dialog.dart`)
- **`PixelToggle`:** `36×20px`, `2px` radius, `12×12px` square thumb (`1px` radius). `On`: `#332B14` track + `1px #FFD65A` stroke + `#FFD65A` thumb right. `Off`: `#171719` track + `1px #2C2C30` stroke + `#5C5652` thumb left.
- **`PixelConfirmDialog`:** `#171719` card (`8px` radius, `1px #2C2C30` stroke, `72%` black scrim, `20px` padding). Supports optional **Mini Receipt Preview** slot (`#0E0E0F`, `1px #222225`) for destructive actions (`Delete transaction?` shows exact item title, category, account, date, and amount before confirming).

---

## 4. Screen-by-Screen Flutter Mapping (37 Frames → Codebase)

### Flow 01 · Unlock & Security (`01_unlock_flow.png`)
- **Spec:** [unlock-pin.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/unlock-pin.spec.md)
- **Target Files:**
  - `lib/features/auth/presentation/screens/unlock_pin_screen.dart`
  - `lib/features/auth/presentation/widgets/pin_scaffold.dart`
  - `lib/features/auth/presentation/widgets/pixel_pin_pad.dart`
  - `lib/features/auth/presentation/screens/forgot_pin_screen.dart`
- **Key Changes:**
  - Centered Calm-Pixel layout: open **`~$_`** SVG mark (true white/gold in all states!) + `Coinsole` title + 4 square pixel PIN slots (`14×14px` filled `#FFD65A`, error border `#F06464`).
  - 3×4 borderless keypad (`>= 48×48` targets) with neutral `Pixel.delete` backspace (never tinted red).
  - Lockout state replaces slots with `BayerDitherBar` 30s cooldown countdown (`#F06464` fill).
  - `Forgot PIN?` → `Reset PIN Warning` (`forgot_pin_screen.dart`): `Pixel.warningbox` `#F06464`, explicit list of what gets erased locally vs what stays safe in Google Drive, gated by typing `DELETE` (`#968C82` placeholder).

### Flow 02 · Home / Dashboard (`02_home_flow.png`)
- **Spec:** [dashboard.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/dashboard.spec.md)
- **Target Files:**
  - `lib/features/dashboard/presentation/screens/dashboard_screen.dart`
  - `lib/features/dashboard/presentation/screens/widgets/period_selector.dart`
  - `lib/features/dashboard/presentation/screens/widgets/recent_transactions_card.dart`
- **Key Changes:**
  - **Open Header (`52px`, no card/pill):** Left `~$ coinsole` (`18px Med`) · Right Open Typographic period selector (`December 2026` `#FFD65A` + `25 Nov - 24 Dec` `#968C82` + `Pixel.chevrondown` `#FFD65A`). Remove top-right orange Lock button (moved to `Settings → Security` + Bento Menu footer).
  - **Open Hero (`Today's allowance`):** `Day 13 / 30`, `Rp 362.111 / day` + `24×24` `Pixel.eye` / `Pixel.eyeclosed`, `18 days left · Rp 6.518.000 left`, `BayerDitherBar` (`#FFD65A`), and **1-line compact metrics strip**: left `■ In +12,5jt` (`#2EA043`) + `■ Out -4,98jt` (`#F06464`), right `■ Saved 600k/1jt` (`#FFD65A`).
  - **`Accounts · 5` card (`#171719`):** Collapsed shows 5 tinted chips (`bca`, `jago`, `gopay`, `dana`, `cash`); tap expands smoothly (`Home / 3`) to 5 hairline rows with live balance + `›` to `account_detail_screen.dart`.
  - **`Budget · 3` card (`#171719`):** `BayerDitherBar` + white vertical pace marker per category.
  - **`RECENT` card (`#171719`):** Receipt-style with `#5C5652` dashed divider, max 3 two-line entries (`Ramen · 12/06` / `Meal · DANA` / `-67.000` neutral white).
  - **`Period Picker Sheet` (`Home / 4` — `period_selector.dart`):** Unified `#0E0E0F` bottom sheet (`[×]` · `Select period` · `Manage`), Quick Mode hairline card (`Current Period` active gold tint `#1D1A12` + `Pixel.check` & `All Periods`), horizontal year filter chips (`2026` active gold · `2025` · `2024`), and scrollable year period list (`December 2026 [CURRENT] · 25 Nov – 24 Dec · Rp 12,5jt`, etc.).

### Flow 03 · New Entries / Quick Capture (`03_new_entries_main.png` & `03b_new_entries_states.png`)
- **Spec:** [terminal-capture.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/terminal-capture.spec.md)
- **Target Files:** New `lib/features/transactions/presentation/screens/terminal_capture_screen.dart` (replaces modal form for *Add*; existing `transaction_form_sheet.dart` stays for *Edit*!).
- **Key Changes:**
  - **3-Zone Split Terminal:**
    - **Header:** `[×]` (`44×44` hit target) + `NEW ENTRIES` + dynamic session range (`11/12 – 13/12 · 8 LINES`).
    - **Zone A (`LIVE RECEIPT PREVIEW`):** Auto-capped max height (`~177–192px`), auto-scrolls to follow latest entries, displays `↑ N earlier entries · scroll to view` strip when >3 rows, neutral white signed amounts (`-`, `+`, `→`), `Pixel.check` / `Pixel.alert`.
    - **Zone B (`~$ INPUT`):** Pure terminal multi-line buffer (**no line numbers `01/02`**), date headers **without leading dash** (`11 ──── 11 Dec '26`, `12/12 ──── 12 Dec '26`, `11/01/27 ──── 11 Jan '27`), inline tappable data-tinted chips (`[gopay ▾]`, `[Coffee ▾]`, `[bca ▾] → [jago ▾]`), explicit right-aligned status (`ok`, `transfer`, `[pick cat ▾]`, `no amount`, `needs target`), inline account autocomplete popover (`ACCOUNT SUGGESTION`), and type-filtered category dropdown (`EXPENSE CATEGORIES (-)`).
    - **Extra-Keys (2 rows above keyboard):** Row 1 contextual suggestions + `SAVE (N)` (`#FFD65A`, partial save keeps unready lines in buffer + shows `✓ 3 saved · 2 left to fix` banner); Row 2 quick tokens (`+`, `-`, `+date`, `>`, `adm`, `k`, `jt`, `TAB`).
  - Closing with unsaved lines triggers `Close without saving?` dialog (`Keep editing` / `Discard`).

### Flow 04 · History (`04_history_flow.png`)
- **Spec:** [history.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/history.spec.md)
- **Target Files:**
  - `lib/features/transactions/presentation/screens/transaction_screen.dart`
  - `lib/features/transactions/presentation/screens/widgets/transaction_list_item.dart`
  - `lib/features/transactions/presentation/screens/widgets/transaction_range_filter.dart`
  - New `lib/features/transactions/presentation/screens/widgets/spend_intensity_heatmap.dart`
- **Key Changes:**
  - **Open Header:** `History` + `Pixel.search` (`34×34`) + `Period ▾` / `Day ▾` (`#FFD65A`).
  - **16-Week Spend Intensity Heatmap (`RG-2` Bright Green ↔ Red, non-judgmental):**
    - `7 × 16` grid (`14×14px` cells, `4px` gap, `1px` radius): `Lv 0 #1F1F23` (`Rp 0`) · `Lv 1 #164A2C` (`< 50%` daily avg) · `Lv 2 #2EA043` (`50–100%`) · `Lv 3 #C94145` (`1×–2×`) · `Lv 4 #F06464` (`> 2×`).
    - Tap any day cell → switches to **Day Mode** (`1.5px #F0ECE4` border on active cell, footer shows neutral `-477k · 1.3× daily avg`, feed filters to that day).
    - Search Active automatically collapses heatmap so results surface immediately with `$ ▮ query` bar + `All | Expense | Income | Transfer` chips.
  - **Receipt Feed + Swipe-to-Delete (`Dismissible` end-to-start):**
    - Sliding a row lifts it subtly (`#1E1E22`, `1px #2C2C30`) revealing an in-card Deep Crimson slot (`78×44px`, `#2A1315`, `1px #C84E50`, `Pixel.trash` + `Delete`).
    - `confirmDismiss` opens `PixelConfirmDialog` with **Mini Receipt Preview** of the exact transaction (`Supermarket run · Groceries · Cash · 6 Dec · -Rp 180.000`).

### Flow 05 · Edit Transaction (`05_edit_flow.png`)
- **Spec:** [edit-transaction.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/edit-transaction.spec.md)
- **Target Files:** `lib/features/transactions/presentation/screens/widgets/transaction_form_sheet.dart`
- **Key Changes:**
  - **Compact `516px` Bottom Sheet** (`Open Hero × Receipt Ledger`):
    - Top bar: `[×]` · `Edit expense` / `Edit transfer` · `Pixel.trash` (`#F06464`).
    - **Open Hero:** Signed tappable amount (`- Rp 67.000` / `→ Rp 500.000`) + single tappable **`TransactionModel.description`** subtitle (`Ramen` — falls back to category name when null; **no duplicate `Note` row**!).
    - **Inline Hero Focus:** Tapping amount raises built-in dark **Numpad** (`[000] [k] [jt] [Done]`); tapping description raises QWERTY keyboard with `$ ▮ Ramen` inline focus.
    - **Metadata Ledger Card (`#171719`, 4 hairline rows):** `Type` (`Expense | Income` toggle; locked to `Transfer` on existing transfers), `Category` (or `From → To` + `Admin fee` on transfers), `Account`, `Date`.
    - Bottom primary gold **`Save changes`** CTA.

### Flow 06 · Chart Analytics (`06_chart_flow.png`)
- **Spec:** [chart.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/chart.spec.md)
- **Target Files:**
  - `lib/features/chart/presentation/screens/chart_screen.dart`
  - `lib/features/chart/presentation/screens/widgets/chart_filter_bar.dart`
  - `lib/features/chart/presentation/screens/widgets/chart_summary_row.dart`
  - `lib/features/chart/presentation/screens/widgets/income_expense_chart.dart`
  - `lib/features/chart/presentation/screens/widgets/expense_by_account_card.dart`
- **Key Changes:**
  - **Open Header:** `Chart` + Open Typographic `Year ▾` / `Period ▾` dropdown (replaces 4 heavy filter boxes).
  - **Open Receipt Hybrid Hero (directly on `#0E0E0F`, no box):** `NET CASHFLOW · 2026` · `34% saved` (`#2EA043`), `+Rp 57.416.000` (`23px`), subtle `#2C2C30` dashed divider, full-precision `■ Income +Rp 170.920.000` & `■ Expense -Rp 113.504.000`.
  - **Cashflow Card (`#171719`):** `■ In ■ Out` + `Line | Bar` toggle (`#FFD65A`), 1-line interactive inspect strip (`Nov 2026 · +24,8jt · -14,2jt`), single-line Y-axis labels (`30jt / 20jt / 10jt / 0`), clean X-axis (`Jul..Dec` or `W1..W4`), gold selection band/crosshair.
  - **`EXPENSE BREAKDOWN` Card (`#171719`):** Segmented **`Account | Category`** toggle + `BayerDitherBar` rows (`Track/DotRaster262` aligned pixel-for-pixel with Home).

### Flow 07 & 08 · Settings & Data Forms (`07_settings_flow.png` & `08_settings_forms.png`)
- **Spec:** [settings.spec.md](file:///Users/admin/Desktop/Connecthink/playground-space/design/projects/coinsole/screens/settings.spec.md)
- **Target Files:**
  - `lib/features/settings/presentation/screens/settings_screen.dart`
  - `lib/features/backup/presentation/screens/widgets/backup_section.dart`
  - `lib/features/accounts/presentation/screens/widgets/account_form_sheet.dart`
  - `lib/features/categories/presentation/screens/widgets/category_form_sheet.dart`
  - `lib/features/salary_period/presentation/screens/widgets/salary_period_form_sheet.dart`
  - New sub-view screens (or pushed routes): `manage_accounts_screen.dart`, `manage_categories_screen.dart`, `manage_periods_screen.dart`
- **Key Changes:**
  - **Compact 3-Card Hub (`DATA`, `BACKUP`, `SECURITY`)** — eliminates 3-screen vertical scroll and giant yellow `+ ADD ...` banners:
    - `DATA`: `Salary Periods` (`Dec 2026 active · 12 total`) › · `Categories` (`9 expense · 3 income`) › · `Accounts` (`5 active · 1 archived` + 5 color squares preview) ›.
    - `BACKUP` (`Google Sheets`): `Pixel.clouddone` `#2EA043`, email, `Synced · 2m`, `Auto-backup` `PixelToggle`, inline `Backup Now` / `Restore` buttons.
    - `SECURITY`: `Lock App` (`Pixel.lock` `#FFD65A`), `Auto-lock` (`Pixel.clock` · `After 1 min ▾` — `Immediately / 1 min / 5 min / Off`), `Reset PIN` (`Pixel.lock` `#F06464`).
  - **Uniform Pixel Square FAB across all 3 Data Sub-Views:** Clean top bar (`← Title` only) + floating **`48×48px` `#FFD65A` Pixel Square FAB** (`radius: 4px`, `1px #B8922A`, `Pixel.plus` `#0E0E0F`) at bottom-right (`right: 20, bottom: 24`); add `84px` bottom list padding so scrolled tail rows stay clear.
  - **Manage Accounts (`Settings / 2`):** Single `#171719` hairline card (`ACTIVE · 5` with `Pixel.menu` drag handles, zero double-border boxes) + quiet `ARCHIVED · 1` card (`Restore` `#FFD65A`).
  - **Manage Categories (`Settings / 3`):** Helper `Tap to edit · swipe left to delete`, segmented filter (`All (12) | Expense (9) | Income (3)`), hairline cards `EXPENSE · 9` (muted `system` tag on `Admin Fee`) & `INCOME · 3`.
  - **Manage Salary Periods (`Settings / 4`):** Gold-bordered `ACTIVE PERIOD` highlight card (`December 2026 [ACTIVE] · 25 Nov – 24 Dec · 30 days · Rp 12.500.000`), collapsible year groups (`2026 · 11 PAST` expanded showing 2-line range + optional salary amount or `—`, and `2025 · 12 periods ▾` collapsed).
  - **6 Add/Edit Form Bottom Sheets (`08_settings_forms.png`):** Unified `#0E0E0F` bottom sheet (`top radius 14px`, `1.5px #2C2C30` top border, `[×]` + title + `Pixel.trash` on Edit, gold full-width CTA):
    - `New/Edit Account`: `NAME`, `OPENING BALANCE`, 8-swatch `COLOR` (`auto-matched from name`), `Savings account` (`PixelToggle`).
    - `New/Edit Category`: `NAME`, 3-way `TYPE` (`Expense | Income | Both`), 8-swatch `COLOR`.
    - `New/Edit Salary Period`: `NAME`, side-by-side `START DATE` & `END DATE` (`Pixel.calendar` + auto day count), `SALARY AMOUNT (OPTIONAL)`.

---

## 5. Recommended Implementation Order (Phased PRs)

1. **PR 1 — Foundation & Rebrand:** Apply `coinsole_tokens.dart` (`Deep Obsidian` + `IBM Plex Mono` `tnum`), rebrand strings/splash to `Coinsole` / `~$ coinsole`, build `BayerDitherBar`, `PixelToggle`, `BentoCommandBar`, and updated `PixelConfirmDialog`.
2. **PR 2 — Unlock & Settings Hub:** Upgrade `UnlockPinScreen` + `ForgotPinScreen` (`~$_` mark, cooldown Bayer bar) and refactor `SettingsScreen` into the 3-card Hub (`DATA` sub-views + `Auto-lock` timer service + `Lock App` action).
3. **PR 3 — Home Dashboard:** Migrate `DashboardScreen` to open header (`~$ coinsole` + Open Typographic period), `BayerDitherBar` allowance/budgets, 1-line `In / Out / Saved` strip, expandable `Accounts`, and receipt-style `RECENT`.
4. **PR 4 — Quick Capture (`V3` `~$ INPUT`) & Edit Sheet:** Implement `TerminalCaptureScreen` per `2026-12-15-line-entry-design.md` + `terminal-capture.spec.md`, and upgrade `TransactionFormSheet` to Open Hero × Receipt Ledger with inline numpad/description editing.
5. **PR 5 — History & Chart:** Add 16-week `RG-2` `SpendIntensityHeatmap` + Day Mode + Search collapse + refined swipe-to-delete to `TransactionScreen`, and upgrade `ChartScreen` with Open Receipt Hybrid Hero, interactive inspect strip, and `Account | Category` Bayer breakdown.
