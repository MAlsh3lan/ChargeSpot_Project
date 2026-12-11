# ⚡ ChargeSpot — Electric Vehicle Charging Station Management Platform

**ChargeSpot** is a centralized, cross-platform Electric Vehicle (EV) charging station discovery, reservation, and management platform built with **Flutter**. Designed to eliminate range anxiety and station congestion, ChargeSpot connects EV drivers with real-time charger availability, seamless slot reservations, and automated energy-based billing—while equipping station administrators with live operational telemetry and revenue analytics.

---

## 📸 Application Preview

| Sign In & Demo Access | Station Discovery & Filtering |
| :---: | :---: |
| <img width="1937" height="957" alt="log" src="https://github.com/user-attachments/assets/98ee9337-3f2e-443b-a79f-cdee1c1e92cd" />| <img width="1934" height="952" alt="dr" src="https://github.com/user-attachments/assets/5873f233-261a-4edd-a376-3cbe54efbc10" />|

| Charging Session & Digital Receipt | Admin Analytics & IoT Console |
| :---: | :---: |
| <img width="1925" height="947" alt="ss" src="https://github.com/user-attachments/assets/34c34f88-6436-4b27-b437-88d69adf0342" /> |<img width="1939" height="949" alt="ad" src="https://github.com/user-attachments/assets/6c2b094c-4d46-491f-b6ed-4fcbe63e3734" /> |

---

## 🎯 Problem Statement & Vision
As electric vehicle adoption accelerates, EV drivers frequently face uncertainty regarding charger availability, plug compatibility, charging speeds, and transparent pricing—often resulting in wasted trips or long queues at public stations.

**ChargeSpot** solves this by providing a unified software ecosystem where:
- **Drivers** can locate nearby stations, verify real-time plug availability, lock in a charging slot ahead of arrival, and settle energy costs digitally.
- **Administrators** maintain full visibility and control over station infrastructure, live charger states, and platform utilization metrics from a single console.

---

## ✨ Core Features & Capabilities

### 🚗 EV Driver Experience
- **Authentication & Garage Management:** Secure driver registration and sign-in with multi-vehicle profile support, allowing drivers to register their EV models alongside supported connector standards (`CCS`, `Type 2`, `CHAdeMO`).
- **Smart Station Search & Multi-Criteria Filtering:** Real-time station lookup by name or district, paired with instant filtering by plug connector type and live charger availability.
- **Conflict-Free Slot Reservation:** Atomic booking validation prevents double-booking and time-slot overlaps (`409 Conflict` protection), guaranteeing that a reserved charger remains locked for the driver.
- **Simulated Charging & Energy-Based Billing:** End-to-end session simulation tracking energy delivered (`kWh`), automatically calculating total cost (`Energy × Station Rate`), processing simulated checkout, and issuing an itemized digital receipt.
- **Session & Reservation History:** Complete audit trail of active reservations, cancelled bookings, and paid charging receipts.

### 🛠️ System Administrator Console
- **Real-Time KPI & Revenue Analytics:** Live executive metrics tracking total platform revenue (`SAR`), cumulative energy delivered (`kWh`), completed charging sessions, and weekly station utilization visualized via interactive bar charts (`fl_chart`).
- **Station & Charger Lifecycle Management:** Dynamically onboard new charging hubs with custom location details and per-kWh pricing, and provision additional charging units on demand.
- **Simulated IoT Telemetry & Status Control:** Real-time monitoring and manual override of individual charger states (`Available`, `In Use`, `Reserved`, `Out of Service`) to simulate IoT sensor updates and maintenance workflows.

---

## 🏗️ System Architecture & Project Structure

ChargeSpot follows a clean, layered separation of concerns inspired by **Three-Tier Client–Server Architecture**, separating presentation widgets from domain models and business logic:

```text
lib/
 ├── main.dart                          # Application entry point, Material 3 dark theme & typography setup
 ├── models/
 │    └── chargespot_models.dart        # Domain entities: User, Vehicle, Station, Charger, Reservation
 ├── services/
 │    └── chargespot_service.dart       # Core business logic, conflict validation, billing & IoT state engine
 └── screens/
      ├── login_screen.dart             # Role-based authentication, driver onboarding & quick demo access
      ├── driver_home_screen.dart       # Driver hub: station search, booking modal, checkout & EV garage
      └── admin_dashboard_screen.dart   # Admin hub: KPI cards, weekly utilization chart & charger controls
```

### Domain Model Overview
- **`User` & `UserRole`:** Role-based access control distinguishing `driver` and `admin` workflows.
- **`Vehicle`:** Links EV models and connector standards to driver accounts.
- **`Station` & `Charger`:** Models physical charging hubs, pricing rates (`SAR/kWh`), power output (`kW`), and live `ChargerStatus` states.
- **`Reservation`:** Tracks time-bound slot allocations, energy consumption (`kWh`), calculated billing totals, and payment settlement status.

---

## 🧰 Tech Stack & Dependencies
- **Framework:** Flutter (Dart) — Material 3 Design System
- **Typography:** `google_fonts` (`Plus Jakarta Sans`)
- **Data Visualization:** `fl_chart` (Interactive weekly utilization bar charts)
- **Formatting & Localization:** `intl` (Date, time, and currency formatting)

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (`>= 3.0.0`)
- Chrome, Windows, macOS, Android, or iOS target environment

### Installation & Running Locally
1. **Clone the repository:**
   ```bash
   git clone [https://github.com/MAlsh3lan/ChargeSpot_Project.git](https://github.com/MAlsh3lan/ChargeSpot_Project.git)
   cd ChargeSpot_Project
   ```
2. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```
3. **Launch the application:**
   ```bash
   flutter run -d chrome
   ```

### Quick Demo Accounts
The login screen includes one-click demo access buttons, or you can sign in manually using:
- **Driver Role:** `driver@chargespot.com` / Password: `123`
- **Admin Role:** `admin@chargespot.com` / Password: `123`

---

## 👥 Contributors
- **Muhnnad Alshaalan** ([@MAlsh3lan](https://github.com/MAlsh3lan)) — Project Lead & Full-Stack Flutter Architecture
- **Abdullah Alsaggaf** — Core Logic & Data Modeling
- **Abdulaziz AlTuhami** — System Design & Quality Assurance
- **Abdulaziz Alaiban** — Project Coordination & Technical Documentation
