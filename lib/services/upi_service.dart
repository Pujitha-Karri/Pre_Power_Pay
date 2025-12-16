// Mock UPI service for demo purposes

class UpiService {
  // Check if UPI app is available (mock implementation)
  Future<bool> isUpiAppAvailable() async {
    // For demo, we'll always return true
    return true;
  }

  // Get all available UPI apps (mock implementation)
  Future<List<String>> getAvailableUpiApps() async {
    // For demo, return a list of mock UPI apps
    return ['Google Pay', 'PhonePe', 'Paytm'];
  }

  // Validate UPI ID format
  bool isValidUpiId(String upiId) {
    // Basic UPI ID validation pattern
    if (upiId.isEmpty) return false;
    
    final RegExp upiIdPattern = RegExp(r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$');
    return upiIdPattern.hasMatch(upiId);
  }
}