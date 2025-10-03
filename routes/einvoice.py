from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from models import Order, EInvoice, db
from datetime import datetime
import requests
import uuid
import json

einvoice_bp = Blueprint('einvoice', __name__)

# Configuration for Tax Authority API (simulated)
TAX_AUTHORITY_API_BASE = "http://localhost:3000"  # Postman mock server
TAX_AUTHORITY_API_KEY = "mock-api-key-12345"

def generate_invoice_number():
    """Generate a unique invoice number"""
    return f"INV-{datetime.now().strftime('%Y%m%d')}-{str(uuid.uuid4())[:8].upper()}"

def format_einvoice_data(order):
    """Format order data for e-invoice submission"""
    # This format should match the Tax Authority's requirements
    invoice_data = {
        "invoice_number": generate_invoice_number(),
        "invoice_date": datetime.now().strftime('%Y-%m-%d'),
        "invoice_time": datetime.now().strftime('%H:%M:%S'),
        "business_info": {
            "business_name": "Mpepo Kitchen",
            "business_tax_id": "TAX123456789",
            "business_address": "123 Main Street, Nairobi, Kenya",
            "business_phone": "+254700000000"
        },
        "customer_info": {
            "customer_name": order.customer_name or "Walk-in Customer",
            "customer_phone": order.customer_phone or "N/A",
            "customer_tax_id": "N/A"
        },
        "invoice_items": [],
        "totals": {
            "subtotal": float(order.subtotal),
            "tax_amount": float(order.tax_amount),
            "total_amount": float(order.total_amount)
        },
        "payment_info": {
            "payment_method": order.payment_method,
            "payment_status": order.payment_status
        }
    }
    
    # Add order items
    for item in order.items:
        invoice_data["invoice_items"].append({
            "product_name": item.product.name,
            "quantity": item.quantity,
            "unit_price": float(item.unit_price),
            "total_price": float(item.total_price)
        })
    
    return invoice_data

@einvoice_bp.route('/einvoice/generate/<int:order_id>', methods=['POST'])
@jwt_required()
def generate_einvoice(order_id):
    """Generate and submit e-invoice for an order"""
    try:
        # Get the order
        order = Order.query.get(order_id)
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        # Check if order is completed
        if order.status != 'completed':
            return jsonify({'error': 'Can only generate e-invoice for completed orders'}), 400
        
        # Check if e-invoice already exists
        existing_einvoice = EInvoice.query.filter_by(order_id=order_id).first()
        if existing_einvoice:
            return jsonify({'error': 'E-invoice already exists for this order'}), 409
        
        # Format invoice data
        invoice_data = format_einvoice_data(order)
        
        # Submit to Tax Authority API
        try:
            response = requests.post(
                f"{TAX_AUTHORITY_API_BASE}/api/einvoice/submit",
                headers={
                    "Authorization": f"Bearer {TAX_AUTHORITY_API_KEY}",
                    "Content-Type": "application/json"
                },
                json=invoice_data,
                timeout=30
            )
            
            if response.status_code == 200:
                # Success - create e-invoice record
                tax_response = response.json()
                
                einvoice = EInvoice(
                    order_id=order_id,
                    invoice_number=invoice_data["invoice_number"],
                    tax_authority_id=tax_response.get("tax_authority_id"),
                    submission_status="submitted",
                    submission_response=json.dumps(tax_response),
                    submitted_at=datetime.utcnow()
                )
                
                db.session.add(einvoice)
                db.session.commit()
                
                return jsonify({
                    'message': 'E-invoice generated and submitted successfully',
                    'einvoice': einvoice.to_dict(),
                    'tax_authority_response': tax_response
                }), 201
                
            else:
                # Failed submission
                error_response = response.json() if response.content else {"error": "Unknown error"}
                
                # Create e-invoice record with failed status
                einvoice = EInvoice(
                    order_id=order_id,
                    invoice_number=invoice_data["invoice_number"],
                    submission_status="failed",
                    submission_response=json.dumps(error_response),
                    submitted_at=datetime.utcnow()
                )
                
                db.session.add(einvoice)
                db.session.commit()
                
                return jsonify({
                    'error': 'Failed to submit e-invoice to Tax Authority',
                    'tax_authority_response': error_response,
                    'einvoice': einvoice.to_dict()
                }), 400
                
        except requests.exceptions.RequestException as e:
            # Network or connection error
            error_response = {"error": f"Connection error: {str(e)}"}
            
            einvoice = EInvoice(
                order_id=order_id,
                invoice_number=invoice_data["invoice_number"],
                submission_status="failed",
                submission_response=json.dumps(error_response),
                submitted_at=datetime.utcnow()
            )
            
            db.session.add(einvoice)
            db.session.commit()
            
            return jsonify({
                'error': 'Failed to connect to Tax Authority API',
                'details': str(e),
                'einvoice': einvoice.to_dict()
            }), 503
            
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@einvoice_bp.route('/einvoice/<int:order_id>', methods=['GET'])
@jwt_required()
def get_einvoice(order_id):
    """Get e-invoice for a specific order"""
    try:
        einvoice = EInvoice.query.filter_by(order_id=order_id).first()
        
        if not einvoice:
            return jsonify({'error': 'E-invoice not found for this order'}), 404
        
        return jsonify({
            'einvoice': einvoice.to_dict()
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@einvoice_bp.route('/einvoice/status/<int:order_id>', methods=['GET'])
@jwt_required()
def check_einvoice_status(order_id):
    """Check the status of e-invoice submission"""
    try:
        einvoice = EInvoice.query.filter_by(order_id=order_id).first()
        
        if not einvoice:
            return jsonify({'error': 'E-invoice not found for this order'}), 404
        
        # If status is submitted, check with Tax Authority for updates
        if einvoice.submission_status == "submitted":
            try:
                response = requests.get(
                    f"{TAX_AUTHORITY_API_BASE}/api/einvoice/status/{einvoice.tax_authority_id}",
                    headers={
                        "Authorization": f"Bearer {TAX_AUTHORITY_API_KEY}"
                    },
                    timeout=10
                )
                
                if response.status_code == 200:
                    status_response = response.json()
                    new_status = status_response.get("status")
                    
                    if new_status and new_status != einvoice.submission_status:
                        einvoice.submission_status = new_status
                        einvoice.submission_response = json.dumps(status_response)
                        db.session.commit()
                
            except requests.exceptions.RequestException:
                # If we can't check status, return current status
                pass
        
        return jsonify({
            'einvoice': einvoice.to_dict()
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500

@einvoice_bp.route('/einvoice/retry/<int:order_id>', methods=['POST'])
@jwt_required()
def retry_einvoice_submission(order_id):
    """Retry e-invoice submission for failed invoices"""
    try:
        einvoice = EInvoice.query.filter_by(order_id=order_id).first()
        
        if not einvoice:
            return jsonify({'error': 'E-invoice not found for this order'}), 404
        
        if einvoice.submission_status != "failed":
            return jsonify({'error': 'Can only retry failed e-invoices'}), 400
        
        # Get the order
        order = Order.query.get(order_id)
        if not order:
            return jsonify({'error': 'Order not found'}), 404
        
        # Format invoice data
        invoice_data = format_einvoice_data(order)
        
        # Update invoice number for retry
        new_invoice_number = generate_invoice_number()
        invoice_data["invoice_number"] = new_invoice_number
        
        # Submit to Tax Authority API
        try:
            response = requests.post(
                f"{TAX_AUTHORITY_API_BASE}/api/einvoice/submit",
                headers={
                    "Authorization": f"Bearer {TAX_AUTHORITY_API_KEY}",
                    "Content-Type": "application/json"
                },
                json=invoice_data,
                timeout=30
            )
            
            if response.status_code == 200:
                # Success - update e-invoice record
                tax_response = response.json()
                
                einvoice.invoice_number = new_invoice_number
                einvoice.tax_authority_id = tax_response.get("tax_authority_id")
                einvoice.submission_status = "submitted"
                einvoice.submission_response = json.dumps(tax_response)
                einvoice.submitted_at = datetime.utcnow()
                
                db.session.commit()
                
                return jsonify({
                    'message': 'E-invoice resubmitted successfully',
                    'einvoice': einvoice.to_dict(),
                    'tax_authority_response': tax_response
                }), 200
                
            else:
                # Failed submission
                error_response = response.json() if response.content else {"error": "Unknown error"}
                
                einvoice.invoice_number = new_invoice_number
                einvoice.submission_status = "failed"
                einvoice.submission_response = json.dumps(error_response)
                einvoice.submitted_at = datetime.utcnow()
                
                db.session.commit()
                
                return jsonify({
                    'error': 'Failed to resubmit e-invoice to Tax Authority',
                    'tax_authority_response': error_response,
                    'einvoice': einvoice.to_dict()
                }), 400
                
        except requests.exceptions.RequestException as e:
            error_response = {"error": f"Connection error: {str(e)}"}
            
            einvoice.invoice_number = new_invoice_number
            einvoice.submission_status = "failed"
            einvoice.submission_response = json.dumps(error_response)
            einvoice.submitted_at = datetime.utcnow()
            
            db.session.commit()
            
            return jsonify({
                'error': 'Failed to connect to Tax Authority API',
                'details': str(e),
                'einvoice': einvoice.to_dict()
            }), 503
            
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': 'Internal server error'}), 500

@einvoice_bp.route('/einvoice/list', methods=['GET'])
@jwt_required()
def list_einvoices():
    """List all e-invoices with optional filtering"""
    try:
        # Get query parameters
        status = request.args.get('status')
        date_from = request.args.get('date_from')
        date_to = request.args.get('date_to')
        
        # Build query
        query = EInvoice.query
        
        if status:
            query = query.filter_by(submission_status=status)
        
        if date_from:
            try:
                date_from_obj = datetime.strptime(date_from, '%Y-%m-%d')
                query = query.filter(EInvoice.created_at >= date_from_obj)
            except ValueError:
                pass
        
        if date_to:
            try:
                date_to_obj = datetime.strptime(date_to, '%Y-%m-%d')
                query = query.filter(EInvoice.created_at <= date_to_obj)
            except ValueError:
                pass
        
        # Order by creation date (newest first)
        query = query.order_by(EInvoice.created_at.desc())
        
        einvoices = query.all()
        
        return jsonify({
            'einvoices': [einvoice.to_dict() for einvoice in einvoices],
            'count': len(einvoices)
        }), 200
        
    except Exception as e:
        return jsonify({'error': 'Internal server error'}), 500
