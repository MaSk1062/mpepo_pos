# Mpepo Kitchen Smart POS System

A comprehensive Point of Sale (POS) system built with Flutter frontend and Flask backend, designed specifically for Zambian businesses with tax compliance features.

## 🚀 Features Implemented

### ✅ **Backend (Flask)**
- **User Authentication**: JWT-based authentication with secure password hashing
- **Product Management**: CRUD operations for products and categories
- **Order Management**: Complete order lifecycle with status tracking
- **Sales Reporting**: Daily, weekly, and summary reports with analytics
- **E-Invoice Integration**: Tax Authority API integration for compliance
- **Database**: SQLAlchemy ORM with SQLite (development) / PostgreSQL (production)
- **API Documentation**: RESTful API with comprehensive endpoints

### ✅ **Frontend (Flutter)**
- **Modern UI**: Material Design with glassmorphism effects and responsive layout
- **State Management**: Provider pattern for reactive state management
- **Navigation**: GoRouter for seamless navigation
- **Authentication**: Secure login/logout with token management
- **Product Catalog**: Search, filter, and category management
- **Shopping Cart**: Add/remove items with quantity management
- **Order Management**: Create, view, and update orders
- **Reports Dashboard**: Visual analytics and data visualization
- **E-Invoice Management**: Generate and track tax invoices
- **Error Handling**: Comprehensive error handling and loading states

## 🏗️ Architecture

### Backend Structure
```
├── app.py                 # Flask application entry point
├── config.py             # Configuration management
├── database.py           # Database instance
├── models.py             # SQLAlchemy models
├── routes/
│   ├── auth.py          # Authentication endpoints
│   ├── products.py       # Product management
│   ├── orders.py         # Order management
│   ├── reports.py        # Sales reporting
│   └── einvoice.py       # E-invoice integration
├── requirements.txt      # Python dependencies
└── init_db.py           # Database initialization
```

### Frontend Structure
```
├── lib/
│   ├── main.dart                    # App entry point
│   ├── models/                      # Data models
│   ├── providers/                   # State management
│   ├── services/                    # API services
│   ├── screens/                     # UI screens
│   ├── widgets/                     # Reusable components
│   ├── router/                      # Navigation
│   └── theme/                       # App theming
├── pubspec.yaml                     # Flutter dependencies
└── README.md                        # Documentation
```

## 🛠️ Technology Stack

### Backend
- **Framework**: Flask 2.3.3
- **Database**: SQLAlchemy 3.0.5
- **Authentication**: Flask-JWT-Extended 4.5.3
- **CORS**: Flask-CORS 4.0.0
- **Migrations**: Flask-Migrate 4.0.5
- **Environment**: python-dotenv 1.0.0
- **HTTP Client**: requests 2.31.0
- **Security**: Werkzeug 2.3.7

### Frontend
- **Framework**: Flutter 3.x
- **State Management**: Provider
- **Navigation**: GoRouter
- **HTTP Client**: http
- **Storage**: shared_preferences, flutter_secure_storage
- **UI**: Material Design 3

## 🚀 Quick Start

### Backend Setup
```bash
# Install dependencies
pip install -r requirements.txt

# Initialize database
python init_db.py

# Run development server
python app.py
```

### Frontend Setup
```bash
# Install dependencies
flutter pub get

# Run on web
flutter run -d chrome --web-port=8080

# Run on mobile
flutter run
```

## 📱 Screens & Features

### 1. **Authentication**
- Secure login with JWT tokens
- Automatic token refresh
- Logout functionality

### 2. **Dashboard**
- Real-time sales summary
- Quick stats cards
- Recent orders list
- Navigation to all features

### 3. **Product Management**
- Product catalog with search
- Category filtering
- Product details view
- Add to cart functionality

### 4. **Order Management**
- Shopping cart with quantity controls
- Customer information collection
- Payment method selection
- Order creation and tracking

### 5. **Reports & Analytics**
- Daily sales reports
- Weekly analytics
- Summary statistics
- Visual data representation

### 6. **E-Invoice Integration**
- Generate tax invoices
- Submit to Tax Authority
- Track submission status
- Retry failed submissions

## 🔧 API Endpoints

### Authentication
- `POST /api/login` - User login
- `POST /api/logout` - User logout
- `GET /api/profile` - User profile

### Products
- `GET /api/products` - List products
- `GET /api/products/{id}` - Get product details
- `GET /api/categories` - List categories

### Orders
- `POST /api/orders` - Create order
- `GET /api/orders` - List orders
- `GET /api/orders/{id}` - Get order details
- `PUT /api/orders/{id}/status` - Update order status

### Reports
- `GET /api/reports/summary` - Summary report
- `GET /api/reports/daily` - Daily report
- `GET /api/reports/weekly` - Weekly report

### E-Invoices
- `POST /api/einvoice/generate` - Generate invoice
- `POST /api/einvoice/{id}/submit` - Submit invoice
- `GET /api/einvoice/{id}/status` - Check status

## 🎨 UI/UX Features

### Design System
- **Color Scheme**: Modern gradient backgrounds
- **Typography**: Clean, readable fonts
- **Icons**: Material Design icons
- **Layout**: Responsive grid system
- **Animations**: Smooth transitions

### User Experience
- **Loading States**: Visual feedback during operations
- **Error Handling**: User-friendly error messages
- **Navigation**: Intuitive bottom navigation
- **Search**: Real-time product search
- **Filters**: Category and status filtering

## 🔒 Security Features

### Authentication
- JWT token-based authentication
- Secure password hashing with Werkzeug
- Token expiration handling
- Automatic logout on token expiry

### Data Protection
- Input validation and sanitization
- SQL injection prevention
- CORS configuration
- Environment variable management

## 📊 Business Logic

### Order Processing
1. **Add to Cart**: Products added with quantity
2. **Customer Info**: Name and phone collection
3. **Payment Method**: Cash, card, or mobile money
4. **Order Creation**: Automatic order number generation
5. **Status Tracking**: Pending → Confirmed → Paid → Completed

### Tax Compliance
- **VAT Calculation**: 16% VAT on all sales
- **E-Invoice Generation**: Automatic invoice creation
- **Tax Authority Integration**: API submission
- **Compliance Tracking**: Status monitoring

### Reporting
- **Real-time Data**: Live sales tracking
- **Historical Analysis**: Daily and weekly trends
- **Performance Metrics**: Order completion rates
- **Financial Summary**: Revenue and tax calculations

## 🚀 Deployment

### Backend Deployment
```bash
# Production environment
export FLASK_ENV=production
export SECRET_KEY=your-secret-key
export JWT_SECRET_KEY=your-jwt-secret
export DATABASE_URL=postgresql://user:pass@host/db

# Run with production server
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```

### Frontend Deployment
```bash
# Build for web
flutter build web

# Deploy to hosting service
# Files in build/web/ directory
```

## 🧪 Testing

### Backend Testing
```bash
# Run API tests
python test_api.py
```

### Frontend Testing
```bash
# Run Flutter tests
flutter test

# Run integration tests
flutter test integration_test/
```

## 📈 Performance

### Optimizations
- **Database Indexing**: Optimized queries
- **Caching**: Provider state caching
- **Lazy Loading**: On-demand data loading
- **Image Optimization**: Compressed assets

### Monitoring
- **Error Tracking**: Comprehensive logging
- **Performance Metrics**: Response time monitoring
- **User Analytics**: Usage tracking

## 🔮 Future Enhancements

### Planned Features
- **Multi-location Support**: Multiple store management
- **Inventory Management**: Stock tracking
- **Customer Management**: Customer database
- **Advanced Analytics**: Machine learning insights
- **Mobile App**: Native mobile application
- **Offline Support**: Offline transaction capability

### Technical Improvements
- **Microservices**: Service-oriented architecture
- **Real-time Updates**: WebSocket integration
- **Advanced Security**: OAuth 2.0 implementation
- **Performance**: Caching and optimization

## 📞 Support

### Documentation
- **API Documentation**: Available in `/docs` directory
- **User Manual**: Complete user guide
- **Developer Guide**: Technical documentation

### Contact
- **Email**: support@mpepo-kitchen.com
- **Phone**: +260 XXX XXX XXX
- **Website**: https://mpepo-kitchen.com

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

---

**Mpepo Kitchen Smart POS System** - Empowering Zambian businesses with modern technology and tax compliance.
