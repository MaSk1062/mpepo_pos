# Mpepo Kitchen Smart POS - Flutter Mobile App

A comprehensive Flutter mobile application for the Mpepo Kitchen Smart POS system, designed to work seamlessly with the Python Flask backend.

## 🚀 Features

### ✅ **Completed Features**
- **User Authentication** - Secure login/logout with JWT tokens
- **Product Catalog** - Browse products by category with search functionality
- **Shopping Cart** - Add/remove items, quantity management, real-time totals
- **Order Management** - Create, view, and manage customer orders
- **Sales Reporting** - Daily and weekly sales analytics with charts
- **Profile Management** - User profile and account information
- **Responsive UI** - Modern Material Design 3 interface

### 🔄 **In Progress**
- **E-Invoicing Integration** - Tax Authority API integration for compliant invoicing

## 📱 Screenshots

The app includes the following main screens:
- **Splash Screen** - App initialization and loading
- **Login Screen** - User authentication with demo credentials
- **Home Dashboard** - Quick stats, recent orders, and navigation
- **Product Catalog** - Browse and search products by category
- **Shopping Cart** - Manage cart items and checkout
- **Orders** - View and manage all orders with filtering
- **Order Details** - Detailed order view with status management
- **Reports** - Daily and weekly sales analytics
- **Profile** - User account information and settings

## 🛠 Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: Provider
- **Navigation**: GoRouter
- **HTTP Client**: Dio
- **Local Storage**: SharedPreferences + Flutter Secure Storage
- **UI**: Material Design 3
- **Charts**: FL Chart
- **Forms**: Flutter Form Builder

## 📦 Dependencies

Key dependencies included in `pubspec.yaml`:

```yaml
dependencies:
  # State Management
  provider: ^6.1.1
  
  # HTTP & API
  http: ^1.1.0
  dio: ^5.3.2
  
  # Local Storage
  shared_preferences: ^2.2.2
  flutter_secure_storage: ^9.0.0
  
  # Navigation
  go_router: ^12.1.3
  
  # Forms & Validation
  flutter_form_builder: ^9.1.1
  form_builder_validators: ^9.1.0
  
  # Charts & Analytics
  fl_chart: ^0.65.0
  
  # Utilities
  intl: ^0.19.0
  uuid: ^4.2.1
```

## 🏗 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                  # Data models
│   ├── user.dart
│   ├── product.dart
│   ├── category.dart
│   ├── order.dart
│   └── order_item.dart
├── providers/               # State management
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   ├── order_provider.dart
│   └── report_provider.dart
├── services/                # API and storage services
│   ├── api_service.dart
│   └── storage_service.dart
├── screens/                 # UI screens
│   ├── splash_screen.dart
│   ├── auth/
│   │   └── login_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── products/
│   │   ├── product_catalog_screen.dart
│   │   └── product_detail_screen.dart
│   ├── orders/
│   │   ├── order_screen.dart
│   │   ├── order_detail_screen.dart
│   │   └── cart_screen.dart
│   ├── reports/
│   │   ├── reports_screen.dart
│   │   ├── daily_report_screen.dart
│   │   └── weekly_report_screen.dart
│   └── profile/
│       └── profile_screen.dart
├── widgets/                 # Reusable UI components
│   ├── home/
│   ├── products/
│   ├── orders/
│   └── reports/
├── router/                  # Navigation configuration
│   └── app_router.dart
└── theme/                   # App theming
    └── app_theme.dart
```

## 🚀 Getting Started

### Prerequisites

- Flutter 3.0 or higher
- Dart 3.0 or higher
- Android Studio / VS Code
- Backend API running on `http://localhost:5000`

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd mpepo_pos
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Start the backend server**
   ```bash
   # In the backend directory
   python app.py
   ```

4. **Run the Flutter app**
   ```bash
   flutter run
   ```

### Demo Credentials

- **Username**: `admin`
- **Password**: `admin123`

## 🔧 Configuration

### API Configuration

The app is configured to connect to the backend API at `http://localhost:5000`. To change this:

1. Open `lib/services/api_service.dart`
2. Update the `baseUrl` constant:
   ```dart
   static const String baseUrl = 'http://your-api-url:port/api';
   ```

### Environment Setup

For production deployment, update the API configuration in `lib/services/api_service.dart`:

```dart
class ApiService {
  static const String baseUrl = 'https://your-production-api.com/api';
  // ... rest of the configuration
}
```

## 📱 Features Overview

### Authentication
- Secure JWT-based authentication
- Automatic token refresh
- Persistent login sessions
- User profile management

### Product Management
- Browse products by category
- Search functionality
- Product details with images
- Stock quantity tracking
- Add to cart functionality

### Order Management
- Shopping cart with real-time totals
- Customer information collection
- Payment method selection
- Order status tracking
- Order history and filtering

### Sales Reporting
- Today's summary with key metrics
- Daily sales reports with breakdowns
- Weekly analytics with trends
- Top products and categories
- Payment method analysis

### User Experience
- Material Design 3 interface
- Dark/Light theme support
- Responsive design
- Offline capability (with cached data)
- Error handling and loading states

## 🔄 State Management

The app uses Provider for state management with the following providers:

- **AuthProvider**: User authentication and session management
- **ProductProvider**: Product catalog and search functionality
- **OrderProvider**: Shopping cart and order management
- **ReportProvider**: Sales analytics and reporting

## 🎨 UI/UX Design

### Design Principles
- **Material Design 3**: Modern, clean interface
- **Consistent Theming**: Unified color scheme and typography
- **Accessibility**: Screen reader support and high contrast
- **Responsive**: Adapts to different screen sizes
- **Intuitive Navigation**: Clear information hierarchy

### Color Scheme
- **Primary**: Green (#2E7D32) - Restaurant/food theme
- **Accent**: Orange (#FF9800) - Call-to-action elements
- **Success**: Green (#388E3C) - Positive actions
- **Error**: Red (#D32F2F) - Error states
- **Warning**: Orange (#F57C00) - Warning states

## 🔒 Security Features

- **JWT Authentication**: Secure token-based authentication
- **Secure Storage**: Sensitive data encrypted locally
- **API Security**: HTTPS communication with backend
- **Input Validation**: Form validation and sanitization
- **Session Management**: Automatic token refresh

## 📊 Performance Optimizations

- **Lazy Loading**: Images and data loaded on demand
- **Caching**: Local storage for frequently accessed data
- **Efficient State Management**: Minimal rebuilds with Provider
- **Memory Management**: Proper disposal of controllers and streams
- **Network Optimization**: Efficient API calls with Dio

## 🧪 Testing

### Running Tests
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/
```

### Test Coverage
- Unit tests for business logic
- Widget tests for UI components
- Integration tests for user flows
- API service tests

## 🚀 Deployment

### Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

### iOS
```bash
# Build iOS app
flutter build ios --release
```

## 🔧 Development

### Code Style
- Follow Flutter/Dart style guidelines
- Use meaningful variable and function names
- Add comments for complex logic
- Maintain consistent formatting

### Git Workflow
1. Create feature branches
2. Write descriptive commit messages
3. Test thoroughly before merging
4. Use pull requests for code review

## 🐛 Troubleshooting

### Common Issues

1. **API Connection Failed**
   - Ensure backend server is running
   - Check network connectivity
   - Verify API URL configuration

2. **Authentication Issues**
   - Clear app data and re-login
   - Check token expiration
   - Verify backend authentication

3. **Build Errors**
   - Run `flutter clean`
   - Run `flutter pub get`
   - Check Flutter version compatibility

## 📈 Future Enhancements

- [ ] **E-Invoicing Integration** - Complete Tax Authority API integration
- [ ] **Offline Mode** - Full offline functionality with sync
- [ ] **Push Notifications** - Real-time order updates
- [ ] **Multi-language Support** - Internationalization
- [ ] **Advanced Analytics** - More detailed reporting
- [ ] **Inventory Management** - Stock tracking and alerts
- [ ] **Customer Management** - Customer database and loyalty
- [ ] **Payment Integration** - Mobile money and card payments

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🆘 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## 🔗 Related Projects

- **Backend API**: Python Flask REST API
- **Database**: SQLite/PostgreSQL
- **Documentation**: Comprehensive API docs

---

**Built with ❤️ for Mpepo Kitchen**
