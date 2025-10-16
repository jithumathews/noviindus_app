Noviindus Flutter App
Overview
This is a Flutter application built as part of a machine test. The app allows users to authenticate via OTP, browse feeds on a home screen, upload new feeds with videos and thumbnails, and view their own feeds. It integrates with a backend API for data handling and follows a clean architecture pattern using Provider for state management.
The design is referenced from the provided Figma link (placeholder: "Figma"). The base API URL is https://frijo.noviindus.in/api/.
Key features include:

User authentication via phone OTP.
Category-based feed browsing.
Video playback with custom controls.
Feed uploading with validation and progress tracking.
Pagination for user feeds.

The app minimizes third-party dependencies, focuses on a clean and minimally attractive UI, and is structured for production readiness.
Features
1. Login Screen

Authenticates users using the otp_verified (POST) API.
Parameters: country_code (+91) and phone (e.g., 8129466718).
Stores the access token from the response (access key) for authenticated API calls.

2. Home Screen

Displays categories horizontally at the top using category_list (GET) API (no token required).
Fetches and displays feeds using home (GET) API.
Each feed shows thumbnail, video, description, and user details.
Implements a custom video player:

Plays only one video at a time.
Includes play/pause, seekbar with progress, duration display (played/total), and fullscreen button.
Maintains original video aspect ratio.
Shows thumbnails for non-playing feeds.


Redirects to My Feeds screen on profile picture click in the app bar.

3. Add Feeds Screen

Allows uploading new feeds via my_feed (POST) API (requires access token).
Form data parameters: video (Multipart File), image (Multipart File), desc (String), category (List of integers, e.g., [23,24,25]).
Features:

Video selection from gallery (MP4 only, max 5 minutes duration).
Thumbnail image selection from gallery.
Multi-select categories (fetched from category_list).
Mandatory field validation for all inputs, video type, and duration.
Real-time upload progress bar for video uploads.



4. My Feeds Screen

Displays user's own feeds using my_feed (GET) API (requires access token).
Supports pagination for loading more feeds.
Newly uploaded feeds appear in the list.

Architecture

Clean Architecture: Separated into layers (presentation, domain, data) for maintainability and testability.

Presentation: UI screens and widgets.
Domain: Business logic, entities, use cases, repositories.
Data: API services, data sources, models.


State Management: Uses Provider for efficient, reactive state handling without heavy dependencies.
Navigation: Uses Flutter's Navigator with named routes for screen transitions.
Error Handling: Basic try-catch with user-friendly alerts for API failures.
Storage: Uses shared_preferences for token storage (minimal dependency).

Dependencies
Minimized third-party packages as per requirements:

provider: For state management.
http: For API requests (multipart for uploads).
video_player: For video playback.
chewie: For enhanced video controls (minimal addition for seekbar and fullscreen).
image_picker: For gallery selection of videos/images.
shared_preferences: For token persistence.
path_provider: For file handling.
Core Flutter packages for the rest (no additional installs needed beyond these).

Flutter SDK: 3.0+ (tested on 3.13.0).
Installation

Clone the Repository:
textgit clone https://github.com/yourusername/frijo-flutter-app.git
cd frijo-flutter-app

Install Dependencies:
textflutter pub get

Run the App:

For Android/iOS emulator: flutter run
For web: flutter run -d chrome
Ensure you have Flutter installed and configured (see Flutter docs).



Usage

Launch the app and navigate to the Login Screen.
Enter phone number (+91 country code) to receive OTP (simulated via API).
On successful login, access Home Screen.
Browse feeds, play videos.
Use the "+" button (or equivalent) to go to Add Feeds Screen and upload content.
Click profile picture in Home app bar to view My Feeds.

API Integration

Base URL: https://frijo.noviindus.in/api/
Endpoints:

otp_verified (POST): Authentication.
category_list (GET): Fetch categories.
home (GET): Fetch home feeds.
my_feed (POST): Upload feed.
my_feed (GET): Fetch user feeds.


Authentication: Bearer token in headers for protected endpoints.
Multipart uploads for files in my_feed (POST).

Version Control

Hosted on GitHub (or GitLab): Repository Link
Commits follow semantic versioning and descriptive messages.
Branches: main for production, develop for features.

Testing

Unit tests for API services and use cases (in test/ folder).
Widget tests for key UI components.
Run tests: flutter test

Production Readiness

Code is modular, readable, and commented.
Error handling and loading states implemented.
Performance optimizations: Lazy loading for feeds, efficient video caching.
Security: Token stored securely, no hard-coded secrets.
UI: Minimally attractive with responsive design (Material theme).
No unnecessary logs or debug code in release builds.

Known Issues/Limitations

OTP is API-based; no real SMS integration (as per test specs).
Video duration validation done post-selection.
Pagination in My Feeds is infinite scroll (basic implementation).