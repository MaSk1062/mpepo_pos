import 'package:flutter/foundation.dart';
import '../models/einvoice.dart';
import '../services/api_service.dart';

class EInvoiceProvider with ChangeNotifier {
  final ApiService _apiService;

  List<EInvoice> _invoices = [];
  bool _isLoading = false;
  String? _error;

  EInvoiceProvider(this._apiService);

  List<EInvoice> get invoices => _invoices;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<EInvoice?> generateEInvoice(int orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.generateEInvoice(orderId);
      final invoice = EInvoice.fromJson(response['invoice']);
      
      _invoices.insert(0, invoice);
      _isLoading = false;
      notifyListeners();
      return invoice;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> submitEInvoice(int invoiceId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.submitEInvoice(invoiceId);
      
      // Update local invoice status
      final invoiceIndex = _invoices.indexWhere((i) => i.id == invoiceId);
      if (invoiceIndex != -1) {
        final updatedInvoice = _invoices[invoiceIndex];
        _invoices[invoiceIndex] = EInvoice(
          id: updatedInvoice.id,
          orderId: updatedInvoice.orderId,
          invoiceNumber: updatedInvoice.invoiceNumber,
          status: 'submitted',
          taxAuthorityId: updatedInvoice.taxAuthorityId,
          submittedAt: DateTime.now(),
          createdAt: updatedInvoice.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<EInvoice?> getEInvoiceStatus(int invoiceId) async {
    try {
      final response = await _apiService.getEInvoiceStatus(invoiceId);
      final invoice = EInvoice.fromJson(response['invoice']);
      
      // Update local invoice
      final invoiceIndex = _invoices.indexWhere((i) => i.id == invoiceId);
      if (invoiceIndex != -1) {
        _invoices[invoiceIndex] = invoice;
        notifyListeners();
      }
      
      return invoice;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> retryEInvoiceSubmission(int invoiceId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.retryEInvoiceSubmission(invoiceId);
      
      // Update local invoice status
      final invoiceIndex = _invoices.indexWhere((i) => i.id == invoiceId);
      if (invoiceIndex != -1) {
        final updatedInvoice = _invoices[invoiceIndex];
        _invoices[invoiceIndex] = EInvoice(
          id: updatedInvoice.id,
          orderId: updatedInvoice.orderId,
          invoiceNumber: updatedInvoice.invoiceNumber,
          status: 'submitted',
          taxAuthorityId: updatedInvoice.taxAuthorityId,
          submittedAt: DateTime.now(),
          createdAt: updatedInvoice.createdAt,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> loadInvoices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getEInvoices();
      _invoices = (response['invoices'] as List<dynamic>)
          .map((json) => EInvoice.fromJson(json))
          .toList();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
