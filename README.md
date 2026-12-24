# DoNow – Productivity & Task Management App

\<p align="center">   \<b>Plan • Focus • Complete\</b> \</p>

DoNow adalah aplikasi mobile berbasis Flutter yang dirancang untuk membantu pengguna mengatur aktivitas, mengelola tugas, menyusun prioritas, dan meningkatkan produktivitas sehari-hari.

Aplikasi ini menggunakan Firebase sebagai backend untuk autentikasi pengguna dan penyimpanan data tugas secara online.

## ✨ Features

- **User Authentication** – Registrasi, login, dan logout menggunakan Firebase Authentication.
- **Dashboard** – Menampilkan ringkasan tugas dan progres produktivitas.
- **Task Management (CRUD)** – Menambahkan, melihat, mengedit, dan menghapus tugas.
- **Today's Task** – Menampilkan daftar tugas berdasarkan tanggal.
- **Weekly Task** – Melihat jadwal tugas mingguan.
- **Priority List** – Mengelompokkan tugas berdasarkan tingkat prioritas.
- **On-going Task** – Memantau tugas yang sedang dikerjakan.
- **Checklist** – Mengelola status penyelesaian tugas.
- **Profile** – Menampilkan informasi akun pengguna.
- **Cloud Database** – Menyimpan data tugas menggunakan Cloud Firestore.

## 🛠️ Technologies

| Technology              | Usage                        |
| ----------------------- | ---------------------------- |
| Flutter                 | Mobile application framework |
| Dart                    | Programming language         |
| Firebase Authentication | User authentication          |
| Cloud Firestore         | Cloud database               |
| Firebase Core           | Firebase initialization      |
| Visual Studio Code      | Code editor                  |
| Android Studio          | Android emulator and SDK     |
| Git & GitHub            | Version control              |

## 📁 Project Structure

```text
lib/
├── core/
│   ├── database/
│   └── theme/
├── models/
├── pages/
│   ├── auth/
│   ├── home/
│   ├── tasks/
│   ├── priority/
│   ├── checklist/
│   └── profile/
├── repositories/
├── services/
├── widgets/
├── firebase_options.dart
└── main.dart
```

## ⚙️ Installation

### 1. Clone Repository

```bash
git clone https://github.com/YOUR_USERNAME/donow.git
```

### 2. Open Project Directory

```bash
cd donow
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

DoNow requires a Firebase project with the following services:

- Firebase Authentication (Email/Password)
- Cloud Firestore

Install FlutterFire CLI if it is not already installed:

```bash
dart pub global activate flutterfire_cli
```

Connect the project to Firebase:

```bash
flutterfire configure
```

Follow the configuration instructions and select the appropriate Firebase project and platforms.

**Important:** Do not upload private keys, service account JSON files, passwords, or other sensitive credentials to GitHub.

### 5. Run Application

```bash
flutter run
```

## 🔥 Firebase Database Structure

DoNow uses Cloud Firestore to store task data separately for each authenticated user.

```text
users/
└── {userId}/
    └── tasks/
        └── {taskId}/
            ├── id
            ├── title
            ├── description
            ├── category
            ├── priority
            ├── task_date
            ├── start_time
            ├── end_time
            ├── status
            └── created_at
```

Each user accesses their own task collection based on their Firebase Authentication UID.

## 🔐 Security

- Authentication is handled by Firebase Authentication.
- Firestore Security Rules restrict task access to the authenticated owner.
- Private credentials and service account keys must not be committed to the repository.

## 🚀 Development

This project is developed as part of a Mobile Programming course project.

Development includes application interface implementation, Firebase integration, task management functionality, and testing of the application workflow.

## 👨‍💻 Developer

**Name:** [Your Name]
**Project:** DoNow – Productivity & Task Management App
**Platform:** Android / Flutter

## 📌 Project Status

DoNow is under development. Features and improvements may be added as development progresses.
