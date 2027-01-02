# RepairOS

RepairOS is a portfolio demo for **FixPoint Phone Repairs**, a phone repair shop. It shows how a small repair business can track jobs from intake to collection, with different views for the owner, front desk, and technicians.

**Live demo:** https://brightfk.github.io/repair_os/

## Screenshots

### Dashboard
![RepairOS dashboard](docs/screenshots/dashboard.png)

### Jobs
![RepairOS jobs](docs/screenshots/jobs.png)

### Job detail
![RepairOS job detail](docs/screenshots/job-detail.png)

### Payments
![RepairOS payments](docs/screenshots/payments.png)

### Mobile

| Dashboard | Jobs | Job detail | Payments |
| --- | --- | --- | --- |
| <img src="docs/screenshots/mobile-dashboard.png" width="220" alt="RepairOS mobile dashboard"> | <img src="docs/screenshots/mobile-jobs.png" width="220" alt="RepairOS mobile jobs"> | <img src="docs/screenshots/mobile-job-detail.png" width="220" alt="RepairOS mobile job detail"> | <img src="docs/screenshots/mobile-payments.png" width="220" alt="RepairOS mobile payments"> |

## Roles

| Role | What they can do |
| --- | --- |
| Owner | See all jobs, money, payments, and phone PINs |
| Front Desk | Create jobs, manage intake, collect deposits and balances |
| Technician | See only assigned jobs, update repair progress, part, and notes |

Technicians do not see money panels. Phone PINs are only shown to the owner and the assigned technician.

## Repair workflow

Received -> Diagnosing -> Waiting Approval -> Repairing -> Ready -> Collected

A repairing job can also move to **Waiting Part**, then resume repairing when the part arrives.

## Features

- Dashboard with active jobs, ready jobs, approvals, balances, attention list, and recent jobs
- Jobs list with search, status filter, and sorting
- New job intake for customer, phone, device, IMEI/serial, fault, condition, accessories, PIN, estimate, deposit, deposit method, and technician assignment
- Customer reuse by normalized Nigerian phone number
- Job detail with customer, device, fault, assignment, part, status, payment progress, payment history, PIN visibility, and notes
- Update final price, part needed/used, and notes after diagnosis
- Deposit and balance payments by cash, transfer, or POS
- Role switcher to demo permissions quickly
- Responsive layout with desktop sidebar and mobile top pill tabs
- Browser persistence with one-click demo reset

## Demo notes

This is a portfolio demo, not a production system. The shop, customers, staff, jobs, and payments are seeded fictional data. There is no backend or login. Changes are saved in the browser, and **Reset demo** restores the original seed data.

## Tech stack

- Flutter Web and Dart
- go_router for routing
- provider for state
- shared_preferences for browser persistence
- fl_chart for dashboard charts
- google_fonts, lucide_icons_flutter, flutter_animate, animated_flip_counter, dropdown_button2, and toastification for UI polish

## Run locally

Install packages with `flutter pub get`, then run with `flutter run -d chrome`.