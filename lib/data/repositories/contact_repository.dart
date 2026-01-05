import 'package:drowsiness_detection_app/data/services/api_service.dart';
import 'package:drowsiness_detection_app/data/models/contact_model.dart';

/// Contact repository
class ContactRepository {
  final ApiService _apiService;

  ContactRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<List<ContactModel>> getContacts() async {
    return await _apiService.getContacts();
  }

  Future<ContactModel> createContact(ContactRequest request) async {
    return await _apiService.createContact(request);
  }

  Future<ContactModel> updateContact(int contactId, ContactRequest request) async {
    return await _apiService.updateContact(contactId, request);
  }

  Future<void> deleteContact(int contactId) async {
    await _apiService.deleteContact(contactId);
  }
}
