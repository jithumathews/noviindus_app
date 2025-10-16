// ignore_for_file: prefer_final_fields

import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

// Feeds Provider
class FeedsProvider with ChangeNotifier {
  final String baseUrl;

  List<Feed> _myFeeds = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  String? _error;
  double _uploadProgress = 0.0;
  bool _isUploading = false;

  FeedsProvider({required this.baseUrl});

  List<Feed> get myFeeds => _myFeeds;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  String? get error => _error;
  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;

  Future<String?> _getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }

  // Load My Feeds
  Future<void> loadMyFeeds({bool refresh = false}) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;

    if (refresh) {
      _myFeeds.clear();
      _currentPage = 1;
      _hasMore = true;
    }

    notifyListeners();

    try {
      final token = await _getAccessToken();
      if (token == null) {
        throw Exception('No access token found');
      }

      final uri = Uri.parse('$baseUrl/my_feed?page=$_currentPage&limit=10');
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 202) {
        final data = jsonDecode(response.body);
        final List<dynamic> feedsJson = data['feeds'] ?? data['data'] ?? data['results'] ?? [];

        final newFeeds = feedsJson.map((json) => Feed.fromJson(json)).toList();

        _myFeeds.addAll(newFeeds);
        _hasMore = newFeeds.isNotEmpty;
        _currentPage++;
      } else {
        _error = 'Failed to load feeds: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error loading feeds: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Upload Feed
  Future<bool> uploadFeed({
    required File videoFile,
    required File thumbnailFile,
    required String description,
    required List<int> categoryIds,
  }) async {
    if (_isUploading) return false;

    _isUploading = true;
    _uploadProgress = 0.0;
    _error = null;
    notifyListeners();

    try {
      final token = await _getAccessToken();
      if (token == null) {
        throw Exception('No access token found');
      }

      final dio = Dio();
      dio.options.headers['Authorization'] = 'Bearer $token';

      var formData = FormData.fromMap({
        'video':
            await MultipartFile.fromFile(videoFile.path, filename: 'video.mp4'),
        'image': await MultipartFile.fromFile(thumbnailFile.path,
            filename: 'thumbnail.jpg'),
        'desc': description,
        'category': jsonEncode(categoryIds),
      });

      final response = await dio.post(
        '$baseUrl/my_feed',
        data: formData,
        onSendProgress: (sent, total) {
          _uploadProgress = sent / total;
          notifyListeners();
        },
      );

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 202) {
        await loadMyFeeds(refresh: true);
        _isUploading = false;
        _uploadProgress = 0.0;
        notifyListeners();
        return true;
      } else {
        _error = 'Upload failed: ${response.statusCode}';
        _isUploading = false;
        _uploadProgress = 0.0;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Upload error: $e';
      _isUploading = false;
      _uploadProgress = 0.0;
      notifyListeners();
      return false;
    }
  } // Clear error

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset provider
  void reset() {
    _myFeeds.clear();
    _currentPage = 1;
    _hasMore = true;
    _isLoading = false;
    _error = null;
    _uploadProgress = 0.0;
    _isUploading = false;
    notifyListeners();
  }
}

// Categories Provider
class CategoriesProvider with ChangeNotifier {
  final String baseUrl;

  List<Category> _categories = [];
  List<int> _selectedCategoryIds = [];
  bool _isLoading = false;
  String? _error;

  CategoriesProvider({required this.baseUrl}) {
    // Initialize with default categories
    _categories = [
      Category(id: 23, name: 'Physics'),
      Category(id: 24, name: 'Artificial Intelligence'),
      Category(id: 25, name: 'Mathematics'),
      Category(id: 26, name: 'Chemistry'),
      Category(id: 27, name: 'Micro Biology'),
    ];
  }

  List<Category> get categories => _categories;
  List<int> get selectedCategoryIds => _selectedCategoryIds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool isCategorySelected(int categoryId) {
    return _selectedCategoryIds.contains(categoryId);
  }

  void toggleCategory(int categoryId) {
    if (_selectedCategoryIds.contains(categoryId)) {
      _selectedCategoryIds.remove(categoryId);
    } else {
      _selectedCategoryIds.add(categoryId);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedCategoryIds.clear();
    notifyListeners();
  }

  // Fetch categories from API (optional)
  Future<void> loadCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('access_token');

      final uri = Uri.parse('$baseUrl/categories');
      final response = await http.get(
        uri,
        headers: {
          if (token != null) 'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> categoriesJson =
            data['categories'] ?? data['data'] ?? [];

        _categories =
            categoriesJson.map((json) => Category.fromJson(json)).toList();
      } else {
        _error = 'Failed to load categories';
      }
    } catch (e) {
      _error = 'Error: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

class Feed {
  final String id;
  final String videoUrl;
  final String thumbnailUrl;
  final String description;
  final List<Category> categories;
  final User user;
  final DateTime createdAt;

  Feed({
    required this.id,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.description,
    required this.categories,
    required this.user,
    required this.createdAt,
  });

  factory Feed.fromJson(Map<String, dynamic> json) {
    return Feed(
      id: json['id']?.toString() ?? '',
      videoUrl: json['video_url'] ?? json['video'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? json['thumbnail'] ?? '',
      description: json['desc'] ?? json['description'] ?? '',
      categories: (json['categories'] as List?)
              ?.map((c) => Category.fromJson(c))
              .toList() ??
          [],
      user: User.fromJson(json['user'] ?? {}),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
    );
  }
}

class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }
}

class User {
  final String id;
  final String name;
  final String? profileImage;

  User({required this.id, required this.name, this.profileImage});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Unknown',
      profileImage: json['profile_image'],
    );
  }
}
