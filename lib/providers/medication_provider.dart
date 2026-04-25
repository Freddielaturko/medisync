import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/medication.dart';
import '../services/notification_service.dart';

class MedicationProvider extends ChangeNotifier {

  final FirebaseFirestore _db   = FirebaseFirestore.instance;
  final FirebaseAuth      _auth = FirebaseAuth.instance;
  final NotificationService _notifications = NotificationService();

  List<Medication> _medications = [];
  bool             _isLoading   = false;
  String?          _errorMessage;

  List<Medication> get medications       => _medications;
  bool             get isLoading         => _isLoading;
  String?          get errorMessage      => _errorMessage;
  List<Medication> get activeMedications =>
      _medications.where((m) => m.isActive).toList();

  Future<void> loadMedications() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('medications')
          .orderBy('createdAt', descending: true)
          .get();

      _medications = snapshot.docs
          .map((doc) => Medication.fromMap(doc.data()))
          .toList();
    } catch (e) {
      _errorMessage = 'İlaçlar yüklenemedi: $e';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addMedication(Medication med) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('medications')
          .doc(med.id)
          .set(med.toMap());

      _medications.insert(0, med);

      // Bildirimleri kur
      for (int i = 0; i < med.times.length; i++) {
        await _notifications.scheduleMedicationReminder(
          id: med.id.hashCode + i,
          medicationName: med.name,
          dosage: med.dosage,
          time: med.times[i],
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'İlaç eklenemedi: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteMedication(String id) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('medications')
          .doc(id)
          .delete();

      // Bildirimleri iptal et
      final med = _medications.firstWhere((m) => m.id == id);
      final ids = List.generate(
        med.times.length,
        (i) => med.id.hashCode + i,
      );
      await _notifications.cancelMedicationReminders(ids);

      _medications.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'İlaç silinemedi: $e';
      notifyListeners();
    }
  }
}