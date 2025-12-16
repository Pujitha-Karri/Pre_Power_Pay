import '../models/user.dart' as model;
import 'mock_data_service.dart';

class MockAuthService {
  model.User? _currentUser;
  
  // Get current user
  model.User? get currentUser => _currentUser;

  // Sign in with email and password
  Future<model.User?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Check if user exists in mock data
      final user = MockDataService.getUserByEmailAndPassword(email, password);
      
      if (user != null) {
        _currentUser = user;
        return user;
      } else {
        throw Exception('No user found with this email address.');
      }
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  // Sign up with email and password
  Future<model.User?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Check if user already exists
      try {
        final existingUser = MockDataService.mockUsers
            .firstWhere((user) => user.email == email);
        // If we reach here, user already exists
        throw Exception('This email is already registered. Please use a different email or login instead.');
      } catch (e) {
        // If firstWhere throws StateError, it means user doesn't exist, which is what we want
        if (e is StateError) {
          // User doesn't exist, continue with registration
        } else {
          // Some other error, rethrow
          rethrow;
        }
      }
      
      // Create new user
      final newUser = model.User(
        uid: 'user_${MockDataService.mockUsers.length + 1}',
        email: email,
        name: name,
        role: 'user',
        phoneNumber: '9999999999',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      // Add to mock users
      MockDataService.mockUsers.add(newUser);
      _currentUser = newUser;
      
      return newUser;
    } catch (e) {
      if (e is Exception) {
        rethrow;
      } else {
        throw Exception('Registration failed: ${e.toString()}');
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    _currentUser = null;
  }

  // Check if user is authenticated
  bool get isAuthenticated => _currentUser != null;
}