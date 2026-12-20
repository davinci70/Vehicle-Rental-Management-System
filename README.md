# Vehicle Rental Management System

A Windows desktop application for the front desk of a vehicle rental office. It keeps
track of the vehicles, the customers who rent them, the bookings and their returns,
maintenance work, customer documents and the staff accounts that use the system.

This is a WinForms application on .NET Framework 4.8.1 that talks to a SQL Server
database through ADO.NET and stored procedures. It is a single-office internal tool:
staff sign in, and everything else happens inside the application.

![The dashboard](screenshots/dashboard.jpg)

## Screenshots

The screens below are from the application running against the demo data that
`database/05_seed_demo_data.sql` inserts.

| Vehicles list | Bookings |
| --- | --- |
| ![Vehicles list](screenshots/vehicles-list.jpg) | ![Bookings](screenshots/bookings-list.jpg) |

| New booking | Add or edit a vehicle |
| --- | --- |
| ![New booking](screenshots/new-rental.jpg) | ![Vehicle details](screenshots/vehicle-details.jpg) |

| Sign in | |
| --- | --- |
| ![Sign in](screenshots/login.jpg) | |

## Stack

| Part | What it uses |
| --- | --- |
| Language | C# 8 |
| Runtime | .NET Framework 4.8.1 |
| User interface | Windows Forms with the Bunifu UI controls |
| Data access | ADO.NET (`System.Data.SqlClient`) calling SQL Server stored procedures |
| Database | SQL Server (any edition, including LocalDB or Express) |

The Bunifu assemblies the project references are kept in `lib/`, so no extra download
is needed to open the solution.

## Solution layout

| Project | Role |
| --- | --- |
| `VehicleRentalManagmentSystem` | The WinForms application: forms, controls and the signed-in user (`clsGlobal`) |
| `BusinessLayer` | One class per entity (`clsVehicles`, `clsBookings`, `clsUsers`, ...) holding the rules, validation and password hashing |
| `DataAccessLayer` | One class per entity (`clsVehiclesData`, `clsBookingsData`, `clsUsersData`, ...) running the SQL commands and stored procedures |

The presentation layer only talks to `BusinessLayer`, and `BusinessLayer` only talks to
`DataAccessLayer`. The connection string lives in `App.config`.

## What it does

- **Vehicles**: add, edit and delete vehicles with make, model, year, category, fuel
  type, transmission, plate number, tank size, odometer, price per day and an image.
  Vehicles can be listed, filtered and opened for details, including the bookings made
  against them.
- **Vehicle categories and fuel types**: the lists used by the vehicle form, managed
  from the settings screen.
- **Customers**: add, edit and delete customers with contact details, licence number
  and expiry, and an image. Customers can be searched and opened for details.
- **Customer documents**: upload a document against a customer, list the documents and
  open one for viewing.
- **Bookings**: a booking is created in steps (customer, vehicle, then dates, pickup and
  drop-off locations, notes and the amount due). The booking list shows the customer,
  the vehicle, the dates, the status and who created it.
- **Returns**: closing a booking records the actual return date, the rental days, the
  mileage driven, additional charges and final check notes, and settles the payment
  record for that booking.
- **Maintenance**: send a vehicle to maintenance, record the description, date and cost,
  and release the vehicle back to the fleet when the work is done.
- **Dashboard**: counts of bookings, vehicles on rent, returns and vehicles under
  maintenance, a breakdown of vehicles by category, and a chart of revenue by month.
- **Settings and users**: manage vehicle categories, fuel types, users and maintenance
  records from one screen. A user account has a full name, username, password, address,
  phone number, optional photo and an active flag.

## What it does not include

- **No online payment gateway.** There is no card processing and no external payment
  provider. The payment record attached to a booking only stores the amounts that a
  staff member types in: the amount due, the amount paid, what is still remaining and
  what was refunded.
- **No customer-facing portal.** There is no web site or self-service booking for
  customers. The application is used by staff only.
- **No reporting module.** There are no exportable or printable reports. The dashboard
  is the only summary, and it shows the counters and the two charts described above.
- No installer, no automated tests and no continuous integration.

## Database setup

The application expects a SQL Server database called `VehicleRentalDB` and reads its
connection string from `App.config`:

```xml
<add name="ConnectionString"
     connectionString="Data Source=localhost;Initial Catalog=VehicleRentalDB;Integrated Security=True;"
     providerName="System.Data.SqlClient" />
```

Change `Data Source` if your SQL Server instance is not the default local one.

1. Run `database/00_schema.sql` against a SQL Server instance. It creates
   `VehicleRentalDB` and every object the application needs: tables, keys, indexes,
   views, functions, stored procedures and the booking triggers. No backup file is
   required.
2. Run `database/05_seed_demo_data.sql`. It inserts a demo user, vehicle categories,
   fuel types, vehicles and customers so there is something to work with. It only
   inserts when a table is empty.
3. Open the solution in Visual Studio and start the application. Sign in with the demo
   user created by the seed script: `admin` / `Admin@123`.

The other scripts in `database/` are for a database that was created before these
fixes. They are safe to run more than once, and on a database built from
`00_schema.sql` most of them report that nothing needed changing:

- `01_password_hashing.sql` widens `Users.Password` to `NVARCHAR(200)`.
- `02_indexes.sql` adds the indexes the queries rely on.
- `04_fix_user_procedures.sql` widens the password parameters of the user insert and
  update procedures, and fixes the phone number assignment in the update procedure.
- `06_date_aware_availability.sql` replaces the booking triggers with versions that
  work out vehicle availability from the booking dates.
- `07_remove_legacy_password_objects.sql` drops the two objects that used to compare
  passwords in SQL.
- `03_check_objects.sql` changes nothing. It reports what the database is missing, which
  procedures lack `SET NOCOUNT ON`, duplicate user names, and unused procedures.

Passwords are stored as PBKDF2-SHA256 hashes with a random per-user salt. A password
saved by an older build of the application is still plain text: the application accepts
it once, then rewrites it as a hash on that successful sign-in. Accounts whose active
flag is cleared cannot sign in.

## Building and running in Visual Studio

Requirements: Windows, Visual Studio 2022 (or 2019) with the *.NET desktop development*
workload, the .NET Framework 4.8.1 targeting pack, and SQL Server.

1. Open `VehicleRentalManagmentSystem.sln`.
2. Set `VehicleRentalManagmentSystem` as the startup project if Visual Studio has not
   already done so.
3. Build the solution and run it. The Bunifu assemblies are referenced from `lib/`, so
   nothing has to be installed or restored first.

The forms are laid out in the WinForms designer and use Bunifu UI controls, so a full
Visual Studio installation is needed to edit them; the solution does not build with the
command line compilers alone.
