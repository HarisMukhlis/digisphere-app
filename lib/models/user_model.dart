// lib/models/user_model.dart
// import 'package:cloud_firestore/cloud_firestore.dart'; // Hanya jika benar-benar menggunakan Firebase nantinya

class UserModel {
  final String uid;
  final String name; // Nama lengkap pengguna/kreator
  final String username; // Username unik, e.g., @designpro (WAJIB ADA)
  final String email;
  final String role; // 'user' atau 'creator'
  final String? avatarUrl;
  final String? bio;
  // final String? storeName;
  final DateTime? memberSince;
  final int followers; // Dibuat non-nullable dengan default 0 jika perlu

  UserModel({
    required this.uid,
    required this.name,
    required this.username, // Sekarang required
    required this.email,
    required this.role,
    this.avatarUrl,
    this.bio,
    // this.storeName,
    this.memberSince,
    this.followers = 0, // Default value jika tidak ada
  });

  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      name: data['name'] ?? '',
      // Pastikan username selalu ada, bisa diambil dari email jika null
      username: data['username'] ?? (data['email'] as String?)?.split('@')[0] ?? 'unknown_user',
      email: data['email'] ?? '',
      role: data['role'] ?? 'user',
      avatarUrl: data['avatarUrl'],
      bio: data['bio'],
      // storeName: data['storeName'],
      memberSince: data['memberSince'] != null ? DateTime.tryParse(data['memberSince']) : null,
      followers: data['followers'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'username': username,
      'email': email,
      'role': role,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (bio != null) 'bio': bio,
      // if (storeName != null) 'storeName': storeName,
      // if (memberSince != null) 'memberSince': Timestamp.fromDate(memberSince!),
      'followers': followers,
    };
  }
}

// Contoh data dummy untuk kreator (diperbarui dengan username dan followers)
final Map<String, UserModel> dummyCreatorsData = {
  "@designpro": UserModel(
    uid: "dummy_creator_1",
    name: "Design Pro",
    username: "@designpro", // Pastikan ini ada
    email: "designpro@example.com",
    role: "creator",
    avatarUrl: "https://placehold.co/80x80/FF9A9E/FFFFFF?text=DP",
    bio: "Crafting beautiful digital experiences.",
    // storeName: "DesignPro Assets",
    memberSince: DateTime(2022, 1, 15),
    followers: 1250,
  ),
  "@soundwaves": UserModel(
    uid: "dummy_creator_2",
    name: "Sound Waves",
    username: "@soundwaves", // Pastikan ini ada
    email: "soundwaves@example.com",
    role: "creator",
    avatarUrl: "https://placehold.co/80x80/FBCFE8/FFFFFF?text=SW",
    bio: "Immersive soundscapes and music.",
    // storeName: "SoundWaves Studio",
    memberSince: DateTime(2022, 3, 10),
    followers: 850,
  ),
  "@devtools": UserModel(
    uid: "dummy_creator_3",
    name: "Dev Tools",
    username: "@devtools", // Pastikan ini ada
    email: "devtools@example.com",
    role: "creator",
    avatarUrl: "https://placehold.co/80x80/A5F3FC/0E7490?text=DT",
    bio: "Functional web templates.",
    // storeName: "DevTools Hub",
    memberSince: DateTime(2023, 2, 20),
    followers: 980,
  ),
};
