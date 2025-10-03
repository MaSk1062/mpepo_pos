import os
from datetime import timedelta

class Config:
    """Base configuration class"""
    SECRET_KEY = os.environ.get('SECRET_KEY') or 'dev-secret-key-change-in-production'
    JWT_SECRET_KEY = os.environ.get('JWT_SECRET_KEY') or 'jwt-secret-string-change-in-production'
    JWT_ACCESS_TOKEN_EXPIRES = timedelta(hours=8)
    
    # Database configuration
    SQLALCHEMY_DATABASE_URI = os.environ.get('DATABASE_URL') or 'sqlite:///mpepo_pos.db'
    SQLALCHEMY_TRACK_MODIFICATIONS = False
    
    # Tax Authority API configuration
    TAX_AUTHORITY_API_BASE = os.environ.get('TAX_AUTHORITY_API_BASE') or 'http://localhost:3000'
    TAX_AUTHORITY_API_KEY = os.environ.get('TAX_AUTHORITY_API_KEY') or 'mock-api-key-12345'
    
    # CORS configuration
    CORS_ORIGINS = os.environ.get('CORS_ORIGINS', '*').split(',')
    
    # Pagination
    ITEMS_PER_PAGE = 20

class DevelopmentConfig(Config):
    """Development configuration"""
    DEBUG = True
    TESTING = False

class ProductionConfig(Config):
    """Production configuration"""
    DEBUG = False
    TESTING = False
    
    def __init__(self):
        # Production database (PostgreSQL recommended)
        self.SQLALCHEMY_DATABASE_URI = os.environ.get('DATABASE_URL') or 'postgresql://user:pass@localhost/mpepo_pos'
        
        # Production security
        secret_key = os.environ.get('SECRET_KEY')
        jwt_secret_key = os.environ.get('JWT_SECRET_KEY')
        
        if not secret_key or not jwt_secret_key:
            raise ValueError("SECRET_KEY and JWT_SECRET_KEY must be set in production")
        
        self.SECRET_KEY = secret_key
        self.JWT_SECRET_KEY = jwt_secret_key

class TestingConfig(Config):
    """Testing configuration"""
    TESTING = True
    DEBUG = True
    SQLALCHEMY_DATABASE_URI = 'sqlite:///:memory:'
    WTF_CSRF_ENABLED = False

# Configuration dictionary
config = {
    'development': DevelopmentConfig,
    'production': ProductionConfig,
    'testing': TestingConfig,
    'default': DevelopmentConfig
}
