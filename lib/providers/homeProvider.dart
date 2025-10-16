// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:noviindus/models/categoryModel.dart';
import 'package:noviindus/models/homeModel.dart';
import 'package:noviindus/services/apiService.dart';
import 'package:video_player/video_player.dart';


class HomeProvider with ChangeNotifier {
  HomeModel? _homeData;
  CategoryModel? _categoryData;
  bool _isLoading = false;
  String? _error;
  
  // Video player management
  VideoPlayerController? _currentVideoController;
  int? _currentPlayingIndex;
  Map<int, VideoPlayerController> _videoControllers = {};
  
  HomeModel? get homeData => _homeData;
  CategoryModel? get categoryData => _categoryData;
  bool get isLoading => _isLoading;
  String? get error => _error;
  VideoPlayerController? get currentVideoController => _currentVideoController;
  int? get currentPlayingIndex => _currentPlayingIndex;

  Future<void> fetchCategories() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await ApiService.getCategories();
      _categoryData = CategoryModel.fromJson(response);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchHomeFeeds() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await ApiService.getHomeFeeds();
      _homeData = HomeModel.fromJson(response);
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> initializeVideoController(int index, String videoUrl) async {
    if (_videoControllers.containsKey(index)) {
      return;
    }

    final controller = VideoPlayerController.network(videoUrl);
    await controller.initialize();
    _videoControllers[index] = controller;
    notifyListeners();
  }

  Future<void> playVideo(int index) async {
    if (_currentVideoController != null && _currentPlayingIndex != null) {
      await _currentVideoController!.pause();
    }

    _currentPlayingIndex = index;
    _currentVideoController = _videoControllers[index];
    
    if (_currentVideoController != null) {
      await _currentVideoController!.play();
      notifyListeners();
    }
  }

  Future<void> pauseVideo() async {
    if (_currentVideoController != null) {
      await _currentVideoController!.pause();
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (_currentVideoController != null) {
      if (_currentVideoController!.value.isPlaying) {
        await _currentVideoController!.pause();
      } else {
        await _currentVideoController!.play();
      }
      notifyListeners();
    }
  }

  void seekTo(Duration position) {
    _currentVideoController?.seekTo(position);
  }

  VideoPlayerController? getVideoController(int index) {
    return _videoControllers[index];
  }

  @override
  void dispose() {
    _videoControllers.forEach((key, controller) {
      controller.dispose();
    });
    _videoControllers.clear();
    super.dispose();
  }
}