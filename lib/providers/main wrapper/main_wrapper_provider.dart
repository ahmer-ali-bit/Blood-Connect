import 'package:flutter/material.dart';

class MainWrapperProvider extends ChangeNotifier {
  int _currentIndex = 0;
  final PageController pageController = PageController(initialPage: 0);

  int get currentIndex => _currentIndex;

  void changeTab(int index) {
    _currentIndex = index;
    pageController.jumpToPage(index);
    notifyListeners();
  }

  void onPageChanged(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }
}
