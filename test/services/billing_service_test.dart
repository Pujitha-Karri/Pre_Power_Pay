import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prepaid_power_pay/services/billing_service.dart';

// Mock classes
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}
class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}

void main() {
  group('BillingService', () {
    late BillingService billingService;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockCollection;
    late MockDocumentReference mockDocument;
    late MockDocumentSnapshot mockDocumentSnapshot;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference();
      mockDocument = MockDocumentReference();
      mockDocumentSnapshot = MockDocumentSnapshot();

      billingService = BillingService();
    });

    group('calculateBill', () {
      test('should calculate bill correctly for domestic tariff', () async {
        // Mock tariff profile document
        when(mockFirestore.collection('tariff_profiles')).thenReturn(mockCollection);
        when(mockCollection.doc('bescom_domestic_2024')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(true);
        when(mockDocumentSnapshot.data()).thenReturn({
          'profileId': 'bescom_domestic_2024',
          'name': 'BESCOM Domestic 2024-25',
          'type': 'Domestic',
          'fixedCharge': 100.0,
          'electricityDutyPercent': 10.0,
          'slabs': [
            {'min': 0, 'max': 50, 'rate': 3.75},
            {'min': 51, 'max': 100, 'rate': 5.20},
            {'min': 101, 'max': 200, 'rate': 7.20},
            {'min': 201, 'max': 999999, 'rate': 8.50},
          ],
        });

        final result = await billingService.calculateBill(
          units: 150.0,
          tariffProfileId: 'bescom_domestic_2024',
        );

        expect(result['unitsConsumed'], 150.0);
        expect(result['fixedCharge'], 100.0);
        expect(result['totalBill'], greaterThan(0));
        expect(result['slabBreakdown'], isList);
      });

      test('should throw exception when tariff profile not found', () async {
        when(mockFirestore.collection('tariff_profiles')).thenReturn(mockCollection);
        when(mockCollection.doc('invalid_profile')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(false);

        expect(
          () => billingService.calculateBill(
            units: 100.0,
            tariffProfileId: 'invalid_profile',
          ),
          throwsA(isA<Exception>()),
        );
      });

      test('should throw exception when units is invalid', () async {
        expect(
          () => billingService.calculateBill(
            units: -10.0,
            tariffProfileId: 'bescom_domestic_2024',
          ),
          throwsA(isA<Exception>()),
        );
      });
    });

    group('generateMonthlyBill', () {
      test('should generate monthly bill successfully', () async {
        // Mock household document
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(true);
        when(mockDocumentSnapshot.data()).thenReturn({
          'lastReading': 1000.0,
        });

        // Mock tariff profile document
        final tariffCollection = MockCollectionReference();
        final tariffDocument = MockDocumentReference();
        final tariffDocumentSnapshot = MockDocumentSnapshot();
        when(mockFirestore.collection('tariff_profiles')).thenReturn(tariffCollection);
        when(tariffCollection.doc('bescom_domestic_2024')).thenReturn(tariffDocument);
        when(tariffDocument.get()).thenAnswer((_) async => tariffDocumentSnapshot);
        when(tariffDocumentSnapshot.exists).thenReturn(true);
        when(tariffDocumentSnapshot.data()).thenReturn({
          'profileId': 'bescom_domestic_2024',
          'name': 'BESCOM Domestic 2024-25',
          'type': 'Domestic',
          'fixedCharge': 100.0,
          'electricityDutyPercent': 10.0,
          'slabs': [
            {'min': 0, 'max': 50, 'rate': 3.75},
            {'min': 51, 'max': 100, 'rate': 5.20},
            {'min': 101, 'max': 200, 'rate': 7.20},
            {'min': 201, 'max': 999999, 'rate': 8.50},
          ],
        });

        // Mock monthly readings collection
        final monthlyReadingsCollection = MockCollectionReference();
        when(mockFirestore.collection('monthly_readings')).thenReturn(monthlyReadingsCollection);
        when(monthlyReadingsCollection.add(any)).thenAnswer((_) async => mockDocument);

        // Mock household update
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.update(any)).thenAnswer((_) async => {});

        await billingService.generateMonthlyBill(
          householdId: 'household123',
          userId: 'user123',
          currentReading: 1150.0,
        );

        verify(monthlyReadingsCollection.add(any)).called(1);
        verify(mockDocument.update(any)).called(1);
      });
    });
  });
}