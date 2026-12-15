# Abrovia (Abroad + Via) — AI-Powered Study Abroad Platform

**Abrovia** is a Flutter-based mobile application designed to guide Pakistani students through international university admissions, scholarships, HEC/MOFA document attestation, and visa preparation—powered by Firebase and three lightweight pretrained AI models.

---

## 1. Key Features Implemented

### A. Authentication & User Profile Flow
* **Custom Brand Splash Screen**: Navy-and-blue launch screen (`3.5s`) with custom Abrovia graduation-cap + flight-path branding and adaptive launcher icon.
* **Email/Password & Google Sign-In**: Integrated with **Firebase Authentication** (`firebase_auth` & `google_sign_in`), supporting account registration (`Sign Up -> Sign In`), Google OAuth login, and Guest demo access.
* **3-Step Onboarding & Academic Profile Setup**: Post-login onboarding slides followed by student profile configuration (**Full Name**, **BS / MS / PhD Degree**, **Field of Study**, **CGPA**, **IELTS / PTE / MOI**, and **Preferred Study Destinations**).
* **Real-Time Cloud Sync**: Automatically saves and streams student profile details in **Cloud Firestore** (`students` collection) across the **Home Dashboard**, **AI Counsellor**, and **Profile & Settings** (with **Logout** support).

### B. Pretrained AI Models Integrated
1. **Model 1 — On-Device Pretrained ML Kit OCR (`OcrService` / `google_mlkit_text_recognition`)**:
    * Scans university transcripts, degrees, and IELTS Test Report Forms via Camera or Gallery offline on-device.
    * Automatically detects document type, extracts **CGPA** and **IELTS Band**, and updates the student's Firestore profile.
2. **Model 2 — Multi-Feature Weighted Eligibility & Cosine-Similarity Match Engine (`AiMatchingService`)**:
    * Evaluates student CGPA, IELTS/PTE proficiency, and preferred countries against university and scholarship criteria.
    * Dynamically calculates live **Readiness %** on the Home Dashboard and **Match % Badges** across universities and scholarships.
3. **Model 3 — Pretrained Gemini LLM Counsellor (`GeminiService` / `gemini-2.5-flash`)**:
    * Context-aware study-abroad advisor personalized with the student's Firestore academic profile.
    * Includes quick-prompt chips and a built-in Pakistan study-abroad offline fallback when no API key is configured or offline.

### C. Official Portals, Visa Guides & In-App Browser
* **In-App WebView Browser (`InAppBrowserScreen` / `webview_flutter`)**: Opens all official scholarship, embassy, and university websites directly inside the mobile app with a progress indicator and reload button.
* **Official Scholarship Websites**:
    * **DAAD Germany Scholarship Database** (`daad.de`)
    * **HEC Pakistan Foreign Scholarships** (`hec.gov.pk`)
    * **Erasmus Mundus Joint Masters (EMJM)** (`europa.eu`)
    * **CSC China Government Scholarship** (`campuschina.org`)
    * **Türkiye Bursları** (`turkiyeburslari.gov.tr`)
    * **UK Chevening & GREAT Scholarships** (`chevening.org`)
* **Visa & HEC Attestation Portals**:
    * **HEC Degree Attestation & Equivalence** (`hec.gov.pk`)
    * **MOFA Apostille & Document Legalization** (`mofa.gov.pk`)
    * **Germany Student Visa & Blocked Account (€11,904/yr)** (`diplo.de`)
    * **UK Student Visa (CAS & IHS Guide)** (`gov.uk`)
* **Application & Deadline Tracker**: Visual progress bars and next-step checklists for active university applications.

---

## 2. Project Folder Structure

* `android/app/build.gradle.kts` — Android Gradle configuration (`minSdk 23`, JVM 17 target, R8 ProGuard rules)
* `android/app/google-services.json` — Firebase Android configuration
* `android/app/proguard-rules.pro` — ML Kit R8 keep/dontwarn rules
* `android/app/src/main/AndroidManifest.xml` — Camera, Storage & Skia renderer config
* `assets/icon/app_icon.png` — Custom Abrovia adaptive launcher icon
* `lib/core/theme/app_theme.dart` — Material 3 blue-and-white theme & typography
* `lib/data/mock_data.dart` — Curated universities, scholarships & checklists
* `lib/models/app_models.dart` — University, Scholarship, Application & Document models
* `lib/screens/ai/ai_counsellor_screen.dart` — Gemini AI Counsellor chat UI
* `lib/screens/applications/applications_screen.dart` — Application & deadline tracker
* `lib/screens/auth/splash_onboarding_screen.dart` — Splash & 3-slide onboarding
* `lib/screens/auth/login_signup_screen.dart` — Email/Password & Google Sign-In
* `lib/screens/auth/profile_setup_screen.dart` — Degree, CGPA, IELTS & country setup
* `lib/screens/explore/explore_screen.dart` — Searchable AI university & grant matcher
* `lib/screens/explore/detail_screens.dart` — University & scholarship detail views
* `lib/screens/explore/official_portals_screen.dart` — Official scholarships & Visa/HEC portals
* `lib/screens/home/main_navigation_screen.dart` — 5-tab Material 3 bottom navigation
* `lib/screens/home/home_dashboard_screen.dart` — Personalized dashboard & quick actions
* `lib/screens/profile/profile_screen.dart` — Student profile, settings & logout
* `lib/screens/profile/document_vault_screen.dart` — ML Kit OCR document scanner & vault
* `lib/services/ai_matching_service.dart` — Model 2: Cosine-similarity eligibility scorer
* `lib/services/firebase_service.dart` — Firebase Auth, Google Sign-In & Firestore service
* `lib/services/gemini_service.dart` — Model 3: Gemini 2.5 Flash counsellor service
* `lib/services/ocr_service.dart` — Model 1: Google ML Kit text recognition service
* `lib/widgets/abrovia_widgets.dart` — AbroviaLogo, MatchBadge & SectionHeader
* `lib/widgets/in_app_browser_screen.dart` — Embedded WebView browser
* `lib/firebase_options.dart` — Generated FlutterFire options
* `lib/main.dart` — Firebase initialization & root app widget

---

## 3. Target Device Optimization

* **Device Tested**: Vivo V2043_21 (Android 11, Funtouch OS 11 Global, 4 GB RAM, `360 × 800 dp` logical screen).
* **Optimizations Applied**:
    * Disabled Impeller (`EnableImpeller = false`) in `AndroidManifest.xml` to ensure reliable rendering on PowerVR Android 11 GPUs.
    * Responsive `SafeArea`, `SingleChildScrollView`, and bounded flex layouts to prevent horizontal/vertical overflows.
    * Configured R8 ProGuard rules (`proguard-rules.pro`) for `google_mlkit_text_recognition` release builds.

---

## 4. Setup & Run Commands

1. Install dependencies: `flutter pub get`
2. *(Optional)* Add your free Gemini API key in `lib/services/gemini_service.dart` (`_apiKey`)
3. Build and run in Release mode on your Android device: `flutter run --release`




A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
