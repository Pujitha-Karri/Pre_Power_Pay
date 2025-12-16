import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:prepaid_power_pay/services/household_service.dart';
import 'package:prepaid_power_pay/models/household.dart';

// Mock classes
class MockFirebaseAuth extends Mock implements FirebaseAuth {}
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}
class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}
class MockQuery extends Mock implements Query<Map<String, dynamic>> {}
class MockQuerySnapshot extends Mock implements QuerySnapshot<Map<String, dynamic>> {}

void main() {
  group('HouseholdService', () {
    late HouseholdService householdService;
    late MockFirebaseAuth mockAuth;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockCollection;
    late MockDocumentReference mockDocument;
    late MockDocumentSnapshot mockDocumentSnapshot;
    late MockQuery mockQuery;
    late MockQuerySnapshot mockQuerySnapshot;

    setUp(() {
      mockAuth = MockFirebaseAuth();
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference();
      mockDocument = MockDocumentReference();
      mockDocumentSnapshot = MockDocumentSnapshot();
      mockQuery = MockQuery();
      mockQuerySnapshot = MockQuerySnapshot();

      householdService = HouseholdService();
    });

    group('getUserHousehold', () {
      test('should return null when user is not authenticated', () async {
        when(mockAuth.currentUser).thenReturn(null);
        
        final result = await householdService.getUserHousehold();
        expect(result, isNull);
      });

      test('should return null when no household found', () async {
        final mockUser = MockUser();
        when(mockAuth.currentUser).thenReturn(mockUser);
        when(mockUser.uid).thenReturn('user123');
        
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.where('userId', isEqualTo: 'user123')).thenReturn(mockQuery);
        when(mockQuery.limit(1)).thenReturn(mockQuery);
        when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);
        when(mockQuerySnapshot.docs).thenReturn([]);
        
        final result = await householdService.getUserHousehold();
        expect(result, isNull);
      });
    });

    group('saveHousehold', () {
      test('should create new household when id is empty', () async {
        final household = Household(
          id: '',
          userId: 'user123',
          buildingId: 'building123',
          flatNumber: 'A101',
          meterNumber: 'M123456',
          caNumber: 'CA123456',
          connectedLoadKW: 2.0,
          tariffType: 'Domestic',
          currentBalance: 100.0,
          currentBalanceKWh: 20.0,
          lastReading: 1000.0,
          isActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.add(any)).thenAnswer((_) async => mockDocument);
        
        await householdService.saveHousehold(household);
        verify(mockCollection.add(any)).called(1);
      });

      test('should update existing household when id is provided', () async {
        final household = Household(
          id: 'household123',
          userId: 'user123',
          buildingId: 'building123',
          flatNumber: 'A101',
          meterNumber: 'M123456',
          caNumber: 'CA123456',
          connectedLoadKW: 2.0,
          tariffType: 'Domestic',
          currentBalance: 100.0,
          currentBalanceKWh: 20.0,
          lastReading: 1000.0,
          isActive: true,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.update(any)).thenAnswer((_) async => {});
        
        await householdService.saveHousehold(household);
        verify(mockDocument.update(any)).called(1);
      });
    });

    group('updateHouseholdBalance', () {
      test('should update household balance with increment operations', () async {
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.update(any)).thenAnswer((_) async => {});
        
        await householdService.updateHouseholdBalance('household123', 50.0, 10.0);
        verify(mockDocument.update(any)).called(1);
      });
    });

    group('getHouseholdById', () {
      test('should return null when household does not exist', () async {
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(false);
        
        final result = await householdService.getHouseholdById('household123');
        expect(result, isNull);
      });
    });
  });
}

// Mock User class
class MockUser extends Mock implements User {}