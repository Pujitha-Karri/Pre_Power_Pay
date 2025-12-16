# P3 - Pre Power Pay

A Flutter application for prepaid electricity payments for BESCOM consumers.

## Features

- User authentication (login/registration)
- BESCOM account management with CA Number and Meter Number
- Electricity recharge functionality
- Transaction history
- Bill management
- Usage analytics
- Profile management

## Example Credentials

### Predefined Test Accounts:
1. **Email**: test@example.com
   **Password**: password123

2. **Email**: jane@example.com
   **Password**: password123

### Registration:
During registration, users must provide:
- Full Name
- Email
- BESCOM CA Number (Consumer Account Number)
- Meter Number
- Password

After registration, users can login with their chosen email and password.

## Design Decisions

### Logo and Theme
The application uses the provided P3 logo (`assets/images/logo/p3_logo.jpg`) consistently across all screens to maintain brand identity. The color scheme is based on blue tones to represent trust and reliability in utility services.

### BESCOM Account Fields
The registration form includes required fields for:
- **BESCOM CA Number**: Unique Consumer Account Number assigned by BESCOM
- **Meter Number**: Individual Meter Number for each household

These fields are essential for linking the user account to their actual electricity service.

### Splash Screen
The splash screen displays the P3 logo with a loading indicator while the app initializes, providing a smooth user experience during startup.

## Technical Implementation

### Dependencies
- `shared_preferences`: For local data storage
- `fl_chart`: For usage analytics visualization

### Architecture
- Clean separation of UI (screens) and business logic (services)
- Mock data service for offline functionality demonstration
- Responsive design that works on various screen sizes

### Data Models
- `BescomAccount`: Represents a BESCOM consumer account with all required fields
- `MockUser`: Represents a user in the mock authentication system

## Running the Application

1. Ensure Flutter is installed and configured
2. Run `flutter pub get` to install dependencies
3. Run `flutter run` to start the application

The application is designed to run on Android emulators and devices, with all functionality working with static/mock data.