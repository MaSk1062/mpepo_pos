# Mpepo Kitchen Smart POS Backend

A comprehensive Point of Sale (POS) system backend built with Python Flask, designed specifically for restaurant management with e-invoicing capabilities.

## Features

- **User Authentication**: Secure JWT-based authentication system
- **Product Management**: Complete product catalog with categories
- **Order Management**: Full order lifecycle from creation to completion
- **E-Invoicing**: Integration with Tax Authority API for compliant invoicing
- **Sales Reporting**: Daily and weekly sales analytics
- **RESTful API**: Clean, well-documented API endpoints

## Tech Stack

- **Backend**: Python 3.8+
- **Framework**: Flask 2.3.3
- **Database**: SQLite (development) / PostgreSQL/MySQL (production)
- **Authentication**: JWT (JSON Web Tokens)
- **ORM**: SQLAlchemy with Flask-SQLAlchemy
- **API Documentation**: OpenAPI/Swagger ready

## Project Structure

```
mpepo_pos/
├── app.py                 # Main Flask application
├── models.py             # Database models
├── requirements.txt      # Python dependencies
├── init_db.py           # Database initialization script
├── routes/              # API route modules
│   ├── __init__.py
│   ├── auth.py         # Authentication endpoints
│   ├── products.py     # Product management
│   ├── orders.py       # Order management
│   ├── reports.py      # Sales reporting
│   └── einvoice.py     # E-invoicing integration
└── docs/               # Documentation
    └── mpepo pos.md    # Project requirements
```

## Installation & Setup

### Prerequisites

- Python 3.8 or higher
- pip (Python package installer)

### 1. Clone the Repository

```bash
git clone <repository-url>
cd mpepo_pos
```

### 2. Create Virtual Environment

```bash
python -m venv venv

# On Windows
venv\Scripts\activate

# On macOS/Linux
source venv/bin/activate
```

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

### 4. Initialize Database

```bash
python init_db.py
```

This will:
- Create all database tables
- Create an admin user (username: `admin`, password: `admin123`)
- Populate sample categories and products

### 5. Run the Application

```bash
python app.py
```

The server will start on `http://localhost:5000`

## API Endpoints

### Authentication

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/login` | User login |
| POST | `/api/logout` | User logout |
| GET | `/api/profile` | Get user profile |
| POST | `/api/users` | Create new user (admin only) |
| GET | `/api/users` | Get all users (admin only) |

### Products

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/products` | Get all products |
| GET | `/api/products/<id>` | Get specific product |
| POST | `/api/products` | Create new product |
| PUT | `/api/products/<id>` | Update product |
| DELETE | `/api/products/<id>` | Delete product |
| GET | `/api/categories` | Get all categories |
| POST | `/api/categories` | Create new category |

### Orders

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/orders` | Create new order |
| GET | `/api/orders` | Get all orders |
| GET | `/api/orders/<id>` | Get specific order |
| PUT | `/api/orders/<id>` | Update order status |
| POST | `/api/orders/<id>/items` | Add item to order |
| DELETE | `/api/orders/<id>/items/<item_id>` | Remove item from order |

### Reports

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/reports/daily` | Daily sales report |
| GET | `/api/reports/weekly` | Weekly sales report |
| GET | `/api/reports/summary` | Today's summary |

### E-Invoicing

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/einvoice/generate/<order_id>` | Generate e-invoice |
| GET | `/api/einvoice/<order_id>` | Get e-invoice |
| GET | `/api/einvoice/status/<order_id>` | Check e-invoice status |
| POST | `/api/einvoice/retry/<order_id>` | Retry failed submission |
| GET | `/api/einvoice/list` | List all e-invoices |

## Sample API Usage

### 1. User Login

```bash
curl -X POST http://localhost:5000/api/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'
```

### 2. Get Products

```bash
curl -X GET http://localhost:5000/api/products \
  -H "Authorization: Bearer <your-jwt-token>"
```

### 3. Create Order

```bash
curl -X POST http://localhost:5000/api/orders \
  -H "Authorization: Bearer <your-jwt-token>" \
  -H "Content-Type: application/json" \
  -d '{
    "items": [
      {
        "product_id": 1,
        "quantity": 2
      }
    ],
    "customer_name": "John Doe",
    "customer_phone": "+254700000000",
    "payment_method": "cash"
  }'
```

### 4. Generate E-Invoice

```bash
curl -X POST http://localhost:5000/api/einvoice/generate/1 \
  -H "Authorization: Bearer <your-jwt-token>"
```

## Database Schema

### Users
- Staff and admin user management
- JWT authentication
- Role-based access control

### Categories
- Product categorization
- Hierarchical organization

### Products
- Product information
- Pricing and availability
- Stock management

### Orders
- Order lifecycle management
- Customer information
- Payment tracking

### Order Items
- Individual items in orders
- Quantity and pricing

### E-Invoices
- Tax Authority integration
- Submission status tracking
- Compliance management

## Configuration

### Environment Variables

Create a `.env` file in the root directory:

```env
SECRET_KEY=your-secret-key-here
JWT_SECRET_KEY=your-jwt-secret-here
DATABASE_URL=sqlite:///mpepo_pos.db
TAX_AUTHORITY_API_BASE=http://localhost:3000
TAX_AUTHORITY_API_KEY=your-api-key
```

### Tax Authority API Configuration

The system is configured to work with a simulated Tax Authority API. In production:

1. Update `TAX_AUTHORITY_API_BASE` to the actual API endpoint
2. Update `TAX_AUTHORITY_API_KEY` with your production API key
3. Modify the `format_einvoice_data()` function to match the actual API requirements

## Development

### Running Tests

```bash
# Install test dependencies
pip install pytest pytest-flask

# Run tests
pytest
```

### Code Style

The project follows PEP 8 style guidelines. Use a linter like `flake8`:

```bash
pip install flake8
flake8 .
```

### Database Migrations

```bash
# Initialize migrations
flask db init

# Create migration
flask db migrate -m "Description of changes"

# Apply migration
flask db upgrade
```

## Production Deployment

### 1. Environment Setup

- Use a production WSGI server (Gunicorn, uWSGI)
- Set up environment variables
- Use a production database (PostgreSQL/MySQL)

### 2. Security Considerations

- Change default admin credentials
- Use strong secret keys
- Enable HTTPS
- Implement rate limiting
- Set up proper logging

### 3. Monitoring

- Set up application monitoring
- Database performance monitoring
- API endpoint monitoring
- Error tracking and alerting

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

## Roadmap

- [ ] Mobile app integration
- [ ] Real-time notifications
- [ ] Advanced analytics
- [ ] Multi-location support
- [ ] Inventory management
- [ ] Customer loyalty program
- [ ] Payment gateway integration
- [ ] Advanced reporting dashboard
