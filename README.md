# ChargeSpot – Electric Vehicle Charging Station Management System

**Course:** Software Engineering 1 (CS 1350)  
**Institution:** Imam Mohammad Ibn Saud Islamic University — College of Computer and Information Sciences (CCIS)  
**Semester:** First Semester, 2027  
**Group:** Group 4  

---

## Project Overview
**ChargeSpot** is a centralized EV charging station management platform built with **Flutter**. It enables electric vehicle drivers to locate nearby stations, filter chargers by connector type and availability, reserve time slots without double-booking conflicts, and complete simulated charging sessions with digital receipts. Administrators manage stations, monitor real-time simulated IoT charger statuses, and track usage and revenue reports through an integrated analytics dashboard.

---

## Application Screenshots

| Login & Demo Access | Driver Station Search & Booking |
| :---: | :---: |
| ![Login Screen](screenshots/login.png) | ![Driver Stations](screenshots/driver_stations.png) |

| Charging Session & Receipt | Admin Analytics & IoT Control |
| :---: | :---: |
| ![Session & Receipt](screenshots/driver_sessions.png) | ![Admin Dashboard](screenshots/admin_dashboard.png) |

---

## Key Features (Phase 3 First Release)

### EV Driver Module
- **Authentication & Registration:** Sign in or register a new driver profile with vehicle details.
- **Station Discovery & Filtering:** Search stations by name or district and filter by plug type (`CCS`, `Type 2`, `CHAdeMO`) or real-time availability.
- **Conflict-Free Slot Reservation:** Book specific chargers for selected time intervals with atomic conflict validation (`409 Conflict` protection).
- **Simulated Charging & Digital Receipts:** Simulate kWh energy consumption, process mock payments, and generate instant digital receipts.
- **Garage Management:** Register and manage multiple electric vehicles per driver account.

### System Admin Module
- **Analytics & KPI Dashboard:** Live tracking of total revenue (SAR), energy delivered (kWh), completed sessions, and weekly utilization charts.
- **Station & Charger Management:** Add new charging stations and register additional chargers dynamically.
- **Simulated IoT Status Control:** Override or update individual charger states (`Available`, `In Use`, `Reserved`, `Out of Service`).

---

## Project Architecture & Structure

```text
lib/
 ├── main.dart                          # Application entry point & custom dark theme configuration
 ├── models/
 │    └── chargespot_models.dart        # Core domain entities (User, Vehicle, Station, Charger, Reservation)
 ├── services/
 │    └── chargespot_service.dart       # Business logic, conflict validation, mock IoT & payment engine
 └── screens/
      ├── login_screen.dart             # Authentication, registration & quick demo access
      ├── driver_home_screen.dart       # Driver search, booking, charging checkout & garage UI
      └── admin_dashboard_screen.dart   # Admin KPI reports, utilization chart & station controls
```

---

## Getting Started

### Prerequisites
- Flutter SDK installed (`>= 3.0.0`)
- Chrome or any supported desktop/mobile target

### Installation & Run
1. Clone the repository:
   ```bash
   git clone [https://github.com/MAlsh3lan/ChargeSpot_Project.git](https://github.com/MAlsh3lan/ChargeSpot_Project.git)
   cd ChargeSpot_Project
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run -d chrome
   ```

### Demo Credentials
- **Driver Account:** `driver@chargespot.com` | Password: `123` (or click **Driver App** on the login screen)
- **Admin Account:** `admin@chargespot.com` | Password: `123` (or click **Admin Panel** on the login screen)

---

## Team Members (Group 4)
| Name | Student ID | Role |
| :--- | :--- | :--- |
| **Muhnnad Alshaalan** | 445019381 | Team Leader / Full-Stack Flutter & Architecture |
| **Abdullah Alsaggaf** | 445018499 | Backend Logic & Database Design |
| **Abdulaziz AlTuhami** | 445007829 | System Modeling (UML) & Testing |
| **Abdulaziz Alaiban** | 447014786 | Scrum Management & Documentation |
