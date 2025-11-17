// lib/models/category_model.dart
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CategoryModel {
  final String id;
  final String name;
  final IconData icon;
  final Color backgroundColor; // Will be set in Flutter based on category type
  final Color iconColor;       // Will be set in Flutter

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  // Factory constructor to create from API data (which sends iconName as string)
  factory CategoryModel.fromApi(Map<String, dynamic> data) {
    String id = data['id'] ?? 'unknown';
    String name = data['name'] ?? 'Unnamed Category';
    String iconName = data['iconName'] ?? 'questionCircle'; // Default icon

    IconData selectedIcon;
    Color bgColor;
    Color fgColor;

    // Map iconName string to actual IconData and set colors
    // This logic can be expanded or made more dynamic
    switch (id) {
      case 'graphics':
        selectedIcon = FontAwesomeIcons.image;
        bgColor = Colors.blue.shade50;
        fgColor = Colors.blue.shade600;
        break;
      case 'music':
        selectedIcon = FontAwesomeIcons.music;
        bgColor = Colors.purple.shade50;
        fgColor = Colors.purple.shade600;
        break;
      case 'videos':
        selectedIcon = FontAwesomeIcons.video;
        bgColor = Colors.green.shade50;
        fgColor = Colors.green.shade600;
        break;
      case 'templates':
        selectedIcon = FontAwesomeIcons.fileCode;
        bgColor = Colors.orange.shade50;
        fgColor = Colors.orange.shade700;
        break;
      case 'photos':
        selectedIcon = FontAwesomeIcons.cameraRetro;
        bgColor = Colors.red.shade50;
        fgColor = Colors.red.shade600;
        break;
      case '3dmodels':
        selectedIcon = FontAwesomeIcons.cube;
        bgColor = Colors.teal.shade50;
        fgColor = Colors.teal.shade600;
        break;
      default:
        selectedIcon = FontAwesomeIcons.questionCircle; // Default for unknown
        bgColor = Colors.grey.shade200;
        fgColor = Colors.grey.shade700;
    }

    return CategoryModel(
      id: id,
      name: name,
      icon: selectedIcon,
      backgroundColor: bgColor,
      iconColor: fgColor,
    );
  }
}

// dummyCategories can be removed from here if HomeScreen fetches from API
// final List<CategoryModel> dummyCategories = [ ... ];
    