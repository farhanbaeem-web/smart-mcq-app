# 📘 Smart MCQ Practice App (Flutter + Web Admin Dashboard)

A high-performance **MCQ (Multiple Choice Questions) practice application** built with **Flutter** and **Firebase Realtime Database**.  
The app uses a controlled **Spaced Repetition** strategy to help users focus on weak areas and master concepts efficiently.

🔗 **Live Web App & Admin Dashboard:**  
https://smart-mcq-app.web.app/

---

## 🚀 Features

### 👨‍🎓 User Features
- **Practice Mode**: Solve MCQs with instant correctness feedback.
- **Smart Repetition Logic**:
  - ❌ **Wrong answers** reappear after **3 hours**.
  - ✅ **Correct answers** are marked as *mastered* and never shown again.
- **Progress Tracking**:
  - Total attempts
  - Correct vs incorrect answers
  - Accuracy percentage
- **Persistent Storage**: User progress is saved and restored automatically.
- **Cross-Platform Support**: Works on **Android** and **Web**.

---

### 🧑‍💼 Admin Dashboard (Web)
- **Secure Role-Based Access** (Admin-only).
- **MCQ Management (CRUD)**:
  - Add, edit, and delete MCQs.
- **Bulk MCQ Import**:
  - Paste JSON to upload hundreds of MCQs at once.
- **Analytics Dashboard**:
  - Most attempted questions
  - Most missed questions
- **User Performance Monitoring**:
  - View user-wise attempts
  - Correct vs incorrect counts
  - Accuracy percentage per user

---

## 🧠 Spaced Repetition Logic (Implementation)

The application applies a simplified but effective repetition strategy:

1. When a user answers an MCQ **incorrectly**, it is scheduled to reappear **after 3 hours**.
2. Until the 3-hour window passes, the question is hidden from the practice queue.
3. When a user answers an MCQ **correctly**, it is marked as `mastered` and permanently removed for that user.

This approach ensures:
- Focus on weak questions
- No unnecessary repetition
- Personalized learning experience

---

## 🛠️ Tech Stack

- **Flutter (Dart)** – Android & Web frontend
- **Firebase Authentication** – User login & role management
- **Firebase Realtime Database** – MCQs, attempts, progress, analytics
- **Firebase Hosting** – Web & admin dashboard deployment
- **Firebase Spark Plan** – 100% free-tier compatible

---

## 📊 Database Schema (Simplified)

```json
{
  "mcqs": {
    "mcqId": {
      "question": "Example Question?",
      "options": ["A", "B", "C", "D"],
      "correctIndex": 0,
      "explanation": "Explanation here",
      "topic": "CS Basics"
    }
  },
  "users": {
    "UID": {
      "email": "user@example.com",
      "role": "admin"
    }
  },
  "attempts": {
    "UID": {
      "attemptId": {
        "mcqId": "mcqId",
        "isCorrect": false,
        "attemptedAt": 1735030000000
      }
    }
  },
  "progress": {
    "UID": {
      "mcqId": {
        "mastered": false,
        "nextDueAt": 1735040000000
      }
    }
  }
}
📂 Project Structure
bash
Copy code
lib/
├── app/              # App routes & navigation
├── core/             # Theme, constants, Firebase config
├── features/
│   ├── admin/        # Admin dashboard & analytics
│   ├── auth/         # Login & registration
│   ├── practice/     # MCQ engine & repetition logic
│   └── home/         # Profile & progress screens
└── shared/           # Reusable UI components
📦 Installation & Setup
Clone the Repository
bash
Copy code
git clone https://github.com/farhanbaeem-web/smart-mcq-app.git
cd smart-mcq-app
Install Dependencies
bash
Copy code
flutter pub get
Run the App
bash
Copy code
flutter run
🌐 Web Deployment
The web version is deployed using Firebase Hosting.

Build and deploy:

bash
Copy code
flutter build web --release
firebase deploy --only hosting
🔐 Admin Setup
Register an account in the app.

Open Firebase Console → Realtime Database.

Set the following:

bash
Copy code
users/YOUR_UID/role = "admin"
Re-login and open Profile → Admin Dashboard.

📌 Key Highlights (For Evaluation)
Fully functional MCQ practice system

Admin-controlled question management

User-wise and global performance analytics

Custom spaced repetition logic

Uses only free Firebase services

Deployed and publicly accessible web app

✨ Author
Farhan Ullah
Computer Science Graduate
GitHub: https://github.com/farhanbaeem-web