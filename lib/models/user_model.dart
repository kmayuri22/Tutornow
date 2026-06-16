enum UserRole { student, tutor, admin }

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String avatarUrl;
  final UserRole role;
  
  // GPS Coordinates (for live tracking and matching)
  final double? latitude;
  final double? longitude;

  // Student specific fields
  final List<String> favoriteTutors;

  // Tutor specific fields
  final String bio;
  final List<String> subjects;
  final int experienceYears;
  final double hourlyRate;
  final double rating;
  final int reviewCount;
  final bool isVerified;
  final String verificationDocsUrl;
  final bool isAvailable;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    required this.avatarUrl,
    required this.role,
    this.latitude,
    this.longitude,
    this.favoriteTutors = const [],
    this.bio = '',
    this.subjects = const [],
    this.experienceYears = 0,
    this.hourlyRate = 0.0,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isVerified = false,
    this.verificationDocsUrl = '',
    this.isAvailable = false,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    // Parse role safely
    UserRole parsedRole = UserRole.student;
    if (map['role'] == 'tutor') parsedRole = UserRole.tutor;
    if (map['role'] == 'admin') parsedRole = UserRole.admin;

    return UserModel(
      uid: id,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      avatarUrl: map['avatarUrl'] ?? 'https://api.dicebear.com/7.x/adventurer/svg?seed=${map['name'] ?? 'default'}',
      role: parsedRole,
      latitude: map['latitude'] != null ? (map['latitude'] as num).toDouble() : null,
      longitude: map['longitude'] != null ? (map['longitude'] as num).toDouble() : null,
      favoriteTutors: List<String>.from(map['favoriteTutors'] ?? []),
      bio: map['bio'] ?? '',
      subjects: List<String>.from(map['subjects'] ?? []),
      experienceYears: map['experienceYears'] ?? 0,
      hourlyRate: map['hourlyRate'] != null ? (map['hourlyRate'] as num).toDouble() : 0.0,
      rating: map['rating'] != null ? (map['rating'] as num).toDouble() : 0.0,
      reviewCount: map['reviewCount'] ?? 0,
      isVerified: map['isVerified'] ?? false,
      verificationDocsUrl: map['verificationDocsUrl'] ?? '',
      isAvailable: map['isAvailable'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'avatarUrl': avatarUrl,
      'role': role.name,
      'latitude': latitude,
      'longitude': longitude,
      'favoriteTutors': favoriteTutors,
      'bio': bio,
      'subjects': subjects,
      'experienceYears': experienceYears,
      'hourlyRate': hourlyRate,
      'rating': rating,
      'reviewCount': reviewCount,
      'isVerified': isVerified,
      'verificationDocsUrl': verificationDocsUrl,
      'isAvailable': isAvailable,
    };
  }

  UserModel copyWith({
    String? name,
    String? avatarUrl,
    double? latitude,
    double? longitude,
    List<String>? favoriteTutors,
    String? bio,
    List<String>? subjects,
    int? experienceYears,
    double? hourlyRate,
    double? rating,
    int? reviewCount,
    bool? isVerified,
    String? verificationDocsUrl,
    bool? isAvailable,
  }) {
    return UserModel(
      uid: uid,
      email: email,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      role: role,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      favoriteTutors: favoriteTutors ?? this.favoriteTutors,
      bio: bio ?? this.bio,
      subjects: subjects ?? this.subjects,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isVerified: isVerified ?? this.isVerified,
      verificationDocsUrl: verificationDocsUrl ?? this.verificationDocsUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
