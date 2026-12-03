import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:rentr/core/core.dart';

class BoardingHouse {
  const BoardingHouse({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.address,
    this.description = '',
    this.contactNumber = '',
    this.curfew = '',
    this.rules = '',
    this.amenities = const [],
    this.photoUrls = const [],
    this.isPublished = true,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String address;
  final String description;
  final String contactNumber;
  final String curfew;

  /// One rule per line.
  final String rules;
  final List<String> amenities;

  /// First photo is the cover.
  final List<String> photoUrls;

  /// When false the house is hidden from tenants in Browse.
  final bool isPublished;
  final DateTime? createdAt;

  String? get coverUrl => photoUrls.isEmpty ? null : photoUrls.first;
  bool get hasMultiplePhotos => photoUrls.length > 1;
  List<String> get ruleLines =>
      rules.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  factory BoardingHouse.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final m = doc.data() ?? const <String, dynamic>{};
    return BoardingHouse(
      id: doc.id,
      ownerId: FirestoreConverters.string(m['ownerId']),
      name: FirestoreConverters.string(m['name']),
      address: FirestoreConverters.string(m['address']),
      description: FirestoreConverters.string(m['description']),
      contactNumber: FirestoreConverters.string(m['contactNumber']),
      curfew: FirestoreConverters.string(m['curfew']),
      rules: FirestoreConverters.string(m['rules']),
      amenities: FirestoreConverters.stringList(m['amenities']),
      photoUrls: FirestoreConverters.stringList(m['photoUrls']),
      isPublished: m['isPublished'] as bool? ?? true,
      createdAt: FirestoreConverters.date(m['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'ownerId': ownerId,
        'name': name,
        'address': address,
        'description': description,
        'contactNumber': contactNumber,
        'curfew': curfew,
        'rules': rules,
        'amenities': amenities,
        'photoUrls': photoUrls,
        'isPublished': isPublished,
      };

  BoardingHouse copyWith({
    String? name,
    String? address,
    String? description,
    String? contactNumber,
    String? curfew,
    String? rules,
    List<String>? amenities,
    List<String>? photoUrls,
    bool? isPublished,
  }) =>
      BoardingHouse(
        id: id,
        ownerId: ownerId,
        name: name ?? this.name,
        address: address ?? this.address,
        description: description ?? this.description,
        contactNumber: contactNumber ?? this.contactNumber,
        curfew: curfew ?? this.curfew,
        rules: rules ?? this.rules,
        amenities: amenities ?? this.amenities,
        photoUrls: photoUrls ?? this.photoUrls,
        isPublished: isPublished ?? this.isPublished,
        createdAt: createdAt,
      );
}
