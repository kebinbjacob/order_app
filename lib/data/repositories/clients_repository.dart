import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/client.dart';

class ClientsRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<Client>> getClients() {
    final user = _auth.currentUser;
    if (user == null) {
      return Stream.value([]);
    }
    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('clients')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Client.fromFirestore(doc)).toList();
    });
  }

  Future<void> addClient(Client client) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('User not logged in');
    }
    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('clients')
        .add(client.toMap());
  }
}
