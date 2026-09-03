/*
==========================================
SellTrack V1
File : user_seed_service.dart
Module : Service
Purpose : Seed Default Users To Firestore (Matched Master Data)
Author : ChatGPT + Mr Quân
==========================================
*/

import 'package:cloud_firestore/cloud_firestore.dart';

class UserSeedService {
  UserSeedService._();
  static final UserSeedService instance = UserSeedService._();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> seedUsers() async {
    final users = <Map<String, dynamic>>[
      {
        'user_code': 'CDS007',
        'password': 'CDS007',
        'full_name': 'Quân Trần',
        'role': 'CDS',
        'store_code': '', // Admin/CDS xem toàn bộ store
        'active': true,
      },
      {
        'user_code': 'OCA004',
        'password': 'OCA004',
        'full_name': 'Thắm, Hân',
        'role': 'PG',
        'store_code': 'VNC0290067', // Aeon Binh Tan
        'active': true,
      },
      {
        'user_code': 'PG233',
        'password': 'PG233',
        'full_name': 'Nguyễn Thị Ngọc Lan',
        'role': 'PG',
        'store_code': 'VNC0268842', // Coopmart Xa Lộ Hà Nội
        'active': true,
      },
      {
        'user_code': 'PG365',
        'password': 'PG365',
        'full_name': 'Phạm Lê Ngọc Yến',
        'role': 'PG',
        'store_code': 'VNC0290099', // Emart Phan Huy Ích
        'active': true,
      },
      {
        'user_code': 'PG417',
        'password': 'PG417',
        'full_name': 'Nguyễn Lê Thùy Nhi',
        'role': 'PG',
        'store_code': 'VNC0290061', // Lotte Gò Vấp
        'active': true,
      },
      {
        'user_code': 'PG427',
        'password': 'PG427',
        'full_name': 'Nguyễn Thị Ngọc Tuyền',
        'role': 'PG',
        'store_code': 'VNC0290003', // Mega Market An Phú
        'active': true,
      },
      {
        'user_code': 'PG430',
        'password': 'PG430',
        'full_name': 'Thanh,Khánh',
        'role': 'PG',
        'store_code': 'VNC0290092', // Emart Phan Văn Trị
        'active': true,
      },
      {
        'user_code': 'PG450',
        'password': 'PG450',
        'full_name': 'Nguyễn Thị Quỳnh Như',
        'role': 'PG',
        'store_code': 'VNC0290100', // Emart Sala
        'active': true,
      },
      {
        'user_code': 'PG457',
        'password': 'PG457',
        'full_name': 'Như,Ngọc',
        'role': 'PG',
        'store_code': 'VNC0290051', // Aeon Celadon Tân Phú
        'active': true,
      },
      {
        'user_code': 'PG459',
        'password': 'PG459',
        'full_name': 'Nguyễn Trúc Đào',
        'role': 'PG',
        'store_code': 'VNC0290014', // Lotte Q7
        'active': true,
      },
    ];

    final batch = _firestore.batch();
    for (final user in users) {
      final doc = _firestore.collection('users').doc(user['user_code'] as String);
      batch.set(doc, user, SetOptions(merge: true));
    }

    await batch.commit();
  }
}