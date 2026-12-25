import 'package:cloud_firestore/cloud_firestore.dart';

class CloudStore {
  CloudStore(this.uid);
  final String uid;
  CollectionReference<Map<String, dynamic>> get records =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('records');
  Stream<QuerySnapshot<Map<String, dynamic>>> watch() =>
      records.snapshots(includeMetadataChanges: true);
  Future<Map<String, dynamic>> push(
      String key, Map<String, dynamic> data) async {
    final ref = records.doc(key);
    // Compare revisions at server; an older offline edit cannot overwrite a newer one.
    return FirebaseFirestore.instance
        .runTransaction<Map<String, dynamic>>((tx) async {
      final previous = await tx.get(ref);
      final revision = (previous.data()?['revision'] as num?)?.toInt() ?? -1;
      if (revision <= (data['revision'] as num).toInt()) {
        tx.set(ref, data);
        return data;
      }
      return previous.data()!;
    }).timeout(const Duration(seconds: 12));
  }
}
