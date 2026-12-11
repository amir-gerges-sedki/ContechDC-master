# Contech DC - Flutter & Dart (Clean Architecture + Cubit)

A multi-platform Flutter application for **Contech DC Document Control Workspace**, built with strict **Clean Architecture** and **Cubit** (`flutter_bloc`) state management.

---

## Architecture Overview

The codebase is organized according to **Uncle Bob's Clean Architecture** principles, separating concerns into distinct layers:

```
contech_dc_flutter/
├── lib/
│   ├── core/                           # Shared foundational code
│   │   ├── constants/                  # Colors, Strings, Endpoints
│   │   ├── error/                      # Exceptions & Failures (Equatable)
│   │   ├── network/                    # Dio ApiClient with auth interceptors & cookies
│   │   ├── theme/                      # Contech UI Theme (Inter typography & palette)
│   │   ├── utils/                      # Date formatting & Result<T> functional monad
│   │   └── widgets/                    # Core widgets (ContechBadge, ContechButton, ContechCard, ContechDrawer, etc.)
│   │
│   ├── features/
│   │   ├── auth/                       # Authentication & Session Management
│   │   │   ├── data/                   # UserModel, AuthRemoteDataSource, AuthRepositoryImpl
│   │   │   ├── domain/                 # UserEntity, AuthRepository, Login/Logout/CheckSession UseCases
│   │   │   └── presentation/           # AuthCubit, AuthState, LoginPage
│   │   │
│   │   ├── documents/                  # Document Control, Submittals, Actions & Reports
│   │   │   ├── data/                   # DocumentItemModel, ProjectModel, DocumentRemoteDataSource, DocumentRepositoryImpl
│   │   │   ├── domain/                 # Entities (DocumentItem, Project, Summary), DocumentRepository
│   │   │   └── presentation/
│   │   │       ├── cubit/
│   │   │       │   ├── engineer/       # EngineerCubit & EngineerState (Submissions & Records)
│   │   │       │   ├── dc_queue/       # DcQueueCubit & DcQueueState (Queue, Actions A/B/C/D, Mark Done)
│   │   │       │   └── archive/        # DcArchiveCubit & DcArchiveState (Archived records & restoration)
│   │   │       ├── pages/              # EngineerDashboard, CreateInspection, CreateShopDrawing, EngineerRecords, DcWorkspace, DcArchive, DcReports
│   │   │       └── widgets/            # SummaryCardsRow, ActionSelectorDialog, DocumentDetailDialog
│   │   │
│   │   └── admin/                      # Super Admin Panel
│   │       ├── data/                   # AdminRemoteDataSource, AdminRepositoryImpl
│   │       ├── domain/                 # AdminRepository
│   │       └── presentation/           # AdminCubit, AdminState, SuperAdminPanelPage
│   │
│   ├── di/
│   │   └── injection_container.dart    # ServiceLocator for dependency injection
│   ├── app_shell.dart                  # Responsive desktop sidebar / mobile drawer layout
│   └── main.dart                       # MultiBlocProvider and App Entrypoint
```

---

## State Management with Cubit

- **`AuthCubit`**: Manages session verification, login, logout, and token retention.
- **`EngineerCubit`**: Manages project/location catalogs, inspection creation (IR, CPR, TR), shop drawing creation (SD), and engineer records history.
- **`DcQueueCubit`**: Manages Document Controller active queue, pagination, filters, assigning consultant actions (Action A, B, C, D), marking submittals done, and archiving.
- **`DcArchiveCubit`**: Manages browsing archived submittals and restoring them to the active queue.
- **`AdminCubit`**: Manages system health info, user accounts provisioning, and project catalog management.

---

## Running the Application

### 1. Ensure the Backend Server is running
From the repository root:
```powershell
node backend/server.js
```
The API will be available at `http://127.0.0.1:5055/api`.

### 2. Run the Flutter App
Navigate to the Flutter project:
```powershell
cd contech_dc_flutter
```

To run on **Windows Desktop**:
```powershell
flutter run -d windows
```

To run in **Chrome (Web)**:
```powershell
flutter run -d chrome
```

To run on an **Android Emulator / Device**:
```powershell
flutter run -d <device_id>
```
*(On Android emulators, the app automatically connects to `http://10.0.2.2:5055/api`).*

---

## Built-In Features

1. **Role-Based Navigation**:
   - **Engineer / Head**: Create IR, CPR, SD; view historical personal records with today-only toggle.
   - **Document Controller (DC)**: Full workspace queue, quick action selector (A/B/C/D), completion marker, docx links, archive register, and reports.
   - **Super Admin**: System dashboard, user account provisioning, and project settings.
2. **Dynamic Server Base URL Config**:
   - Change the API URL directly from the login page without rebuilding.
3. **Responsive UI**:
   - Adaptive sidebar for wide screens (desktop/tablet) and drawer for mobile screens.
