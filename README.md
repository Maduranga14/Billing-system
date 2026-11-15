# 🛠️ Industrial Hardware POS & Billing System

[![Flutter](https://img.shields.io/badge/Flutter-3.13+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Riverpod](https://img.shields.io/badge/State-Riverpod%203.0-2B3A42?style=for-the-badge)](https://riverpod.dev)
[![Tests](https://img.shields.io/badge/Tests-50%20Passing-brightgreen?style=for-the-badge&logo=checkmarx)](https://github.com/Maduranga14/Billing-system)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Desktop%20%7C%20Web-4A90E2?style=for-the-badge)](https://flutter.dev/desktop)
[![License](https://img.shields.io/badge/License-MIT-orange?style=for-the-badge)](LICENSE)

An enterprise-grade, high-throughput Point of Sale (POS), Inventory Control, Customer Credit, and Analytics platform tailored for industrial suppliers, hardware merchants, and building material distributors. Built with **Flutter**, **Riverpod 3.0**, and **Material 3**.

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Key Features](#-key-features)
  - [1. Sales & Fast Checkout](#1-sales--fast-checkout-two-pane-pos)
  - [2. Flexible Payment Processing](#2-flexible-payment-processing)
  - [3. Product & Multi-Unit Inventory](#3-product--multi-unit-inventory)
  - [4. Customer Accounts & Credit Limits](#4-customer-accounts--credit-limits)
  - [5. Manager Analytics & Dashboard](#5-manager-analytics--dashboard)
  - [6. Security & Shift Reconciliation](#6-security--shift-reconciliation)
- [Keyboard Shortcuts (POS Hotkeys)](#-keyboard-shortcuts-pos-hotkeys)
- [Design & Theme System](#-design--theme-system)
- [Architecture & Tech Stack](#-architecture--tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
  - [Prerequisites](#prerequisites)
  - [Installation](#installation)
  - [Running the App](#running-the-app)
- [Testing & Quality Verification](#-testing--quality-verification)
- [Contributing](#-contributing)
- [License](#-license)

---

## 🌟 Overview

Operating a hardware and building supply retail counter requires handling complex operational scenarios: contractor trade pricing, dynamic unit conversions (e.g., selling bolts by individual pieces, boxes, or cartons), credit accounts with strict credit limits, split payment tenders, and fast keyboard-only checkout workflows.

This POS system is designed to provide maximum ergonomics, zero UI latency, dual Light/Dark industrial aesthetics, and robust shift management.

---

## 🚀 Key Features

### 1. Sales & Fast Checkout (Two-Pane POS)
* **Left Pane (65% width)**:
  * Persistent auto-focused barcode / SKU search bar (`F2`).
  * Horizontal category pills (*All, Fasteners, Power Tools, Hand Tools, Plumbing, Electrical, Paint, Safety, Building Materials*).
  * Responsive product card grid displaying live stock badges, variant pills, and instant-add shortcuts.
  * **Variant & Unit Selection Modal**: Select size, grade, and unit (pcs, box, carton) with automatic price recalculation.
* **Right Pane (35% width)**:
  * Customer selector (`F4`) with immediate Retail vs. Contractor tier repricing.
  * Cart line items featuring unit selector, numeric quantity stepper, line discounts, and custom item notes.
  * Real-time calculation of subtotal, discounts, GST (9%), and grand total.
  * Cart suspension (**Hold Sale** / `F9`), Quotation conversion, and **Pay Now** (`F8`).

### 2. Flexible Payment Processing
* **Multi-Tender Support**: Split payments across multiple methods for a single order.
* **Payment Methods**:
  * **Cash**: Interactive on-screen & physical numpad, quick amount chips (`$10`, `$20`, `$50`, `$100`, `Exact`), and live change due calculation.
  * **Card & Bank Transfer**: Transaction reference capture.
  * **PayNow QR**: Dynamic QR code generation for digital merchant scanning.
  * **On Account**: Customer credit verification with safety warnings preventing sales exceeding available credit.
* **Receipt & Invoice Generation**: Printable and shareable receipt summaries.

### 3. Product & Multi-Unit Inventory
* Searchable and filterable inventory table (by category, supplier, low-stock threshold).
* Multi-attribute drawer:
  * **Basic Info**: Name, SKU, Barcode, Brand, Category, Tax eligibility.
  * **Variants**: Size, grade, finish, and custom SKU mappings.
  * **Units & Conversions**: Base units (pcs) to composite packages (1 box = 100 pcs).
  * **Tiered Pricing**: Retail, Trade Contractor, and bulk quantity breaks.
  * **Stock & Alerts**: Reorder points and safety stock levels.
* Instant stock adjustment modal with audit reasoning and barcode label printing preview.

### 4. Customer Accounts & Credit Limits
* Two-pane customer CRM with filter tabs (*All, Active, Overdue*).
* Visual Credit Card utilization bar (transitions smoothly to amber and danger-red as limits are reached).
* Customer account history sub-tabs:
  * **Purchase History**: Line-item transaction records.
  * **Ledger / Statement**: Running balance debit and credit accounting.
  * **Quotations**: Pending and accepted contractor estimates.
  * **Payments**: Audit log of historical collections.
* **Receive Payment Dialog**: Collect balances with real-time credit restoration.

### 5. Manager Analytics & Dashboard
* Real-time financial summary KPI cards: *Today's Sales, Transactions Count, Gross Profit Margin, Outstanding Receivables*.
* Interactive charts powered by `fl_chart`:
  * Hourly vs. Daily sales trend line charts with interactive touch points.
  * Category revenue distribution donut chart.
* Top 10 products revenue ranking bar chart.
* Low-stock replenishment alerts with **1-Click Purchase Order (PO)** creation.
* Chronological recent transactions audit table.

### 6. Security & Shift Reconciliation
* **PIN Authentication**: Fast switch between staff profiles via avatar selector and numeric keypad.
* **Role-Based Access Control**:
  * `Cashier`: Checkout, hold sales, customer payments.
  * `Manager`: Access to Analytics, Pricing changes, Settings, and Stock adjustments.
* **Shift Management**:
  * **Open Shift**: Starting cash float declaration.
  * **Close Shift**: Blind count reconciliation comparing expected cash, card, and digital totals with discrepancy / variance highlights.

---

## ⌨️ Keyboard Shortcuts (POS Hotkeys)

Optimized for high-throughput environments where cashiers operate primarily through barcode scanners and physical keyboards. Press **`F1`** anywhere in the application to summon the cheat sheet:

| Key | Action |
| :---: | :--- |
| **`F1`** | Open Keyboard Shortcuts Cheat Sheet |
| **`F2`** | Focus Barcode / SKU Product Search Field |
| **`F4`** | Open Customer Selector Dialog |
| **`F8`** | Proceed to Pay / Payment Modal |
| **`F9`** | Hold Current Cart Sale |
| **`0` - `9`** | Numeric Keypad Input (PIN & Cash Tender) |
| **`Backspace`** | Delete last digit in PIN / Payment Tender |
| **`Enter`** | Confirm Action / Submit Barcode Search |
| **`Esc`** | Close Active Dialog / Drawer / Modal |

---

## 🎨 Design & Theme System

* **Industrial Color Palette**:
  * **Safety Orange** (`#F57C00`): Primary actions, active highlights, checkout trigger.
  * **Slate Charcoal** (`#1E252B`): Shell navigation, typography, high-contrast framing.
  * **Status Colors**: Success Green (`#2E7D32`), Warning Amber (`#ED6C02`), Danger Red (`#D32F2F`).
* **Dual Theme Engine**: Seamless switching between Light and Dark mode using custom semantic theme extensions (`appColors`).
* **Zero Overflow Guarantee**: Tested across 720p (`1280x720`) up to 1080p (`1920x1080`) display resolutions.

---

## 🏗️ Architecture & Tech Stack

```
pos_system/
├── lib/
│   ├── core/                  # Theme tokens, formatters, keyboard shortcuts
│   │   ├── constants/         # App keyboard shortcuts & key intents
│   │   ├── theme/             # Material 3 light/dark palette & extensions
│   │   └── utils/             # Currency, date, and percentage formatters
│   ├── data/                  # In-memory repositories & mock datasets
│   │   ├── mock/              # Products, customers, categories, users data
│   │   └── repositories/      # Repository contracts & Riverpod providers
│   ├── features/              # Feature modules (Domain-driven structure)
│   │   ├── auth/              # PIN login, staff selection, shift open/close
│   │   ├── customers/         # Customer CRM, credit limits, ledger tabs
│   │   ├── pos/               # Two-pane checkout, cart logic, payment modal
│   │   ├── products/          # Inventory table, product edit drawer, adjustments
│   │   ├── reports/           # Analytics dashboard, charts, PO dialogs
│   │   ├── settings/          # Application preferences & theme toggles
│   │   └── shell/             # Navigation rail, top bar, role-based routing
│   ├── models/                # Immutable domain models (Product, Cart, Sale, Shift)
│   ├── router/                # GoRouter with authentication & role guards
│   └── shared/widgets/        # Reusable UI components (buttons, numpad, chips)
├── test/                      # Comprehensive widget, unit, and viewport tests
└── tool/                      # Code quality scripts (<300 line enforcer)
```

### Clean Code Standards
* **Strict File Length**: All Dart source files in `lib/` are strictly kept under **300 lines** for modularity and readability.
* **State Management**: Built on Riverpod 3 with unidirectional data flow and family providers.

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`^3.13.0` or higher)
- [Dart SDK](https://dart.dev/get-dart) (`^3.0.0` or higher)
- Recommended IDE: [VS Code](https://code.visualstudio.com/) with Flutter extension or [Android Studio](https://developer.android.com/studio)
- C++ build tools for Windows desktop (Visual Studio Build Tools) if compiling desktop target

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/Maduranga14/Billing-system.git
   cd Billing-system/pos_system
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Verify Flutter setup:
   ```bash
   flutter doctor
   ```

### Running the App

* **Windows Desktop (Recommended for POS layout)**:
  ```bash
  flutter run -d windows
  ```

* **Web Browser**:
  ```bash
  flutter run -d chrome
  ```

* **Demo Accounts**:
  * **Manager**: PIN `1234` (Full access to Sales, Products, Customers, Analytics, Settings)
  * **Cashier**: PIN `5678` (Access restricted to Sales and Checkout)

---

## 🧪 Testing & Quality Verification

The project includes an automated test suite containing **50 comprehensive unit and widget tests** validating:
* Viewport adaptability at `1280x720` and `1920x1080` without layout overflow.
* Light and Dark theme switching and high-contrast color validation.
* Empty, Loading, and Error states for all tabs, tables, and charts.
* Hardware keyboard numpad events and POS shortcut bindings.

Run all tests:
```bash
flutter test
```

Run static analysis:
```bash
flutter analyze
```

Verify line count constraints (<300 lines per file):
```bash
dart run tool/check_lines.dart
```

---

## 🤝 Contributing

Contributions, issues, and feature requests are welcome!

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
