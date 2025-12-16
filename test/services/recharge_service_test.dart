import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:prepaid_power_pay/services/recharge_service.dart';

// Mock classes
class MockFirebaseFirestore extends Mock implements FirebaseFirestore {}
class MockCollectionReference extends Mock implements CollectionReference<Map<String, dynamic>> {}
class MockDocumentReference extends Mock implements DocumentReference<Map<String, dynamic>> {}
class MockDocumentSnapshot extends Mock implements DocumentSnapshot<Map<String, dynamic>> {}
class MockQuery extends Mock implements Query<Map<String, dynamic>> {}
class MockQuerySnapshot extends Mock implements QuerySnapshot<Map<String, dynamic>> {}
class MockUuid extends Mock implements Uuid {}

void main() {
  group('RechargeService', () {
    late RechargeService rechargeService;
    late MockFirebaseFirestore mockFirestore;
    late MockCollectionReference mockCollection;
    late MockDocumentReference mockDocument;
    late MockDocumentSnapshot mockDocumentSnapshot;
    late MockQuery mockQuery;
    late MockQuerySnapshot mockQuerySnapshot;

    setUp(() {
      mockFirestore = MockFirebaseFirestore();
      mockCollection = MockCollectionReference();
      mockDocument = MockDocumentReference();
      mockDocumentSnapshot = MockDocumentSnapshot();
      mockQuery = MockQuery();
      mockQuerySnapshot = MockQuerySnapshot();

      rechargeService = RechargeService();
    });

    group('getRechargePacks', () {
      test('should return list of recharge packs', () async {
        when(mockFirestore.collection('recharge_packs')).thenReturn(mockCollection);
        when(mockCollection.where('isActive', isEqualTo: true)).thenReturn(mockQuery);
        when(mockQuery.orderBy('displayOrder')).thenReturn(mockQuery);
        when(mockQuery.get()).thenAnswer((_) async => mockQuerySnapshot);
        
        final doc1 = MockDocumentSnapshot();
        final doc2 = MockDocumentSnapshot();
        when(mockQuerySnapshot.docs).thenReturn([doc1, doc2]);
        when(doc1.id).thenReturn('pack1');
        when(doc2.id).thenReturn('pack2');
        when(doc1.data()).thenReturn({
          'name': 'Small Pack',
          'units': 50.0,
          'pricePerUnit': 4.0,
          'totalPrice': 200.0,
          'discount': 0.0,
          'isActive': true,
          'displayOrder': 1,
        });
        when(doc2.data()).thenReturn({
          'name': 'Medium Pack',
          'units': 100.0,
          'pricePerUnit': 3.8,
          'totalPrice': 380.0,
          'discount': 5.0,
          'isActive': true,
          'displayOrder': 2,
        });
        
        final result = await rechargeService.getRechargePacks();
        expect(result, isList);
        expect(result.length, 2);
        expect(result[0]['id'], 'pack1');
        expect(result[1]['id'], 'pack2');
      });
    });

    group('processRecharge', () {
      test('should process recharge successfully', () async {
        // Mock household document
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(true);
        when(mockDocumentSnapshot.data()).thenReturn({
          'currentBalance': 100.0,
          'currentBalanceKWh': 20.0,
        });
        
        // Mock transaction document
        final transactionCollection = MockCollectionReference();
        when(mockFirestore.collection('transactions')).thenReturn(transactionCollection);
        when(transactionCollection.doc(any)).thenReturn(mockDocument);
        when(mockDocument.set(any)).thenAnswer((_) async => {});
        
        // Mock household update
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.update(any)).thenAnswer((_) async => {});
        
        // Mock notification
        final notificationCollection = MockCollectionReference();
        when(mockFirestore.collection('notifications')).thenReturn(notificationCollection);
        when(notificationCollection.add(any)).thenAnswer((_) async => mockDocument);
        
        final result = await rechargeService.processRecharge(
          householdId: 'household123',
          userId: 'user123',
          amount: 200.0,
          units: 50.0,
          paymentMethod: 'upi',
          paymentId: 'payment123',
        );
        
        expect(result, isNotEmpty);
        verify(mockDocument.set(any)).called(1);
        verify(mockDocument.update(any)).called(1);
        verify(notificationCollection.add(any)).called(1);
      });

      test('should throw exception when household not found', () async {
        when(mockFirestore.collection('households')).thenReturn(mockCollection);
        when(mockCollection.doc('household123')).thenReturn(mockDocument);
        when(mockDocument.get()).thenAnswer((_) async => mockDocumentSnapshot);
        when(mockDocumentSnapshot.exists).thenReturn(false);
        
        expect(
          () => rechargeService.processRecharge(
            householdId: 'household123',
            userId: 'user123',
            amount: 200.0,
            units: 50.0,
            paymentMethod: 'upi',
            paymentId: 'payment123',
          ),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}