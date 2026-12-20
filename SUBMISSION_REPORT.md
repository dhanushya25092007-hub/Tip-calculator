# Tip Calculator Using Flutter — Final Submission Report

## Project Overview

- **Project Title:** Tip Calculator Using Flutter
- **Project Description:** A Flutter-based interactive application for calculating tips and splitting bills among multiple people.
- **Primary Source File:** `main.dart` (single-file, DartPad Flutter mode compatible, no external packages)
- **Technologies Used:**
  - Flutter
  - Dart
  - Material Design 3
  - DartPad

---

## Features Implemented

1. **Bill Amount Input**
   - `TextField` with numeric decimal keyboard (`TextInputType.numberWithOptions(decimal: true)`).
   - Floating label `"Enter Bill Amount"` and Indian Rupee symbol (`₹`).
   - Safe parsing via `double.tryParse()`; empty, non-numeric, negative, `NaN`, or infinite values are treated as `0.00` without crashing.
   - Displays a subtle warning notice when non-empty invalid text is entered, plus a quick clear button.
2. **Tip Percentage Slider**
   - Material 3 `Slider` ranging from `0%` to `30%` with `30` discrete divisions.
   - Defaults to `10%`.
   - Displays the currently selected percentage in a highlighted pill badge alongside `0%` and `30%` endpoint labels.
3. **Split Between People**
   - Section titled `"Split Between People"`.
   - Circular minus (`Icons.remove_rounded`) and plus (`Icons.add_rounded`) `IconButton`s.
   - Defaults to `1` person and never allows the count to go below `1` (button disabled and guarded in state logic).
4. **Live Calculations Using Getters**
   - `Tip Amount = Bill Amount × Tip Percentage / 100`
   - `Total Bill = Bill Amount + Tip Amount`
   - `Tip Per Person = Tip Amount / Number of People` (with division-by-zero guard `safePeople`)
   - `Total Per Person = Total Bill / Number of People` (with division-by-zero guard `safePeople`)
   - Instant updates via `setState()`.
5. **Calculation Results Card**
   - Displays all 6 required values formatted with `toStringAsFixed(2)` and `₹`:
     1. Bill Amount
     2. Tip Amount
     3. Total Bill
     4. Number of People
     5. Tip Per Person
     6. Total Per Person (highlighted banner with large bold typography and deep teal gradient background)
6. **Responsive UI**
   - Material Design 3 styling with rounded cards, subtle shadows, and consistent spacing.
   - Single-column scrollable layout on mobile/narrow screens and balanced two-column dashboard layout on desktop/wide screens (`>= 780px`).

---

## Verified Test Case Results

All 5 required test cases were verified via automated Flutter widget tests (`flutter test`, Flutter 3.50.3 / Dart 3.14.3):

| Test Case | Bill Amount | Tip % | People | Expected Tip Amount | Actual Tip Amount | Expected Total Bill | Actual Total Bill | Expected Tip / Person | Actual Tip / Person | Expected Total / Person | Actual Total / Person | Status |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Test Case 1** | ₹1000 | 10% | 4 | ₹100.00 | ₹100.00 | ₹1100.00 | ₹1100.00 | ₹25.00 | ₹25.00 | ₹275.00 | ₹275.00 | PASS |
| **Test Case 2** | ₹2000 | 15% | 2 | ₹300.00 | ₹300.00 | ₹2300.00 | ₹2300.00 | ₹150.00 | ₹150.00 | ₹1150.00 | ₹1150.00 | PASS |
| **Test Case 3** | ₹500 | 0% | 5 | ₹0.00 | ₹0.00 | ₹500.00 | ₹500.00 | ₹0.00 | ₹0.00 | ₹100.00 | ₹100.00 | PASS |
| **Test Case 4** | Empty / `abc` / `-250` | 10% | 1 | ₹0.00 | ₹0.00 | ₹0.00 | ₹0.00 | ₹0.00 | ₹0.00 | ₹0.00 | ₹0.00 | PASS |
| **Test Case 5** | ₹1000 | 30% | 1 | ₹300.00 | ₹300.00 | ₹1300.00 | ₹1300.00 | ₹300.00 | ₹300.00 | ₹1300.00 | ₹1300.00 | PASS |

**Additional Automated Checks Verified:**
- People counter minus button is disabled at `1` and never drops below `1`; Reset restores defaults (`10%`, `1` person, `₹0.00`). — **PASS**
- No layout overflow exceptions on narrow mobile (`320 × 700`) or desktop (`1024 × 768`). — **PASS**
- Web build (`flutter build web --no-pub`) compiled cleanly with Wasm dry run passing. — **PASS**

---

## What I Learned

- `StatefulWidget` and `setState()` for reactive UI updates.
- Reading user input safely with `double.tryParse()` and handling empty, invalid, and negative inputs gracefully.
- Using `TextField` with a numeric keyboard, floating label, prefix symbol (`₹`), and `TextEditingController`.
- Working with `Slider` (min, max, divisions, live value display).
- Using circular `IconButton` controls with disabled states and validation guards.
- Performing live calculation logic using Dart getters and preventing division by zero.
- Formatting currency values consistently with `toStringAsFixed(2)`.
- Building responsive Material Design 3 Flutter UIs with `LayoutBuilder`, `SingleChildScrollView`, and rounded card layouts.

---

## What to Submit

1. **DartPad project link:** _(Paste your real shared link here after saving in DartPad — see instructions below.)_
2. **Screenshot showing the sample calculation:** Bill `₹1000`, Tip `10%`, People `4` → Tip Amount `₹100.00`, Total Bill `₹1100.00`, Tip Per Person `₹25.00`, Total Per Person **`₹275.00`**.
3. **Five test case results:** Included in the table above.
4. **Project title and description:** Included in the Project Overview section above.

---

## Final Submission Checklist

- [x] Complete, single-file `main.dart` created with no external packages
- [x] All 5 required test cases executed and verified via automated `flutter test`
- [x] Minimum-people guard, reset button, and 320px/1024px overflow checks verified
- [x] Flutter web build compiled cleanly (`flutter build web`)
- [ ] Code pasted into DartPad (Flutter mode) and run to confirm live preview
- [ ] All 5 test cases spot-checked visually in DartPad
- [ ] Screenshot captured showing `₹1000`, `10%`, `4` people, and highlighted **`₹275.00`**
- [ ] Project saved and shared in DartPad; link verified in an incognito/private window
- [ ] Actual DartPad share link added to submission report before submitting
