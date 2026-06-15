import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/template_model.dart';
import 'package:uuid/uuid.dart';

class TemplateProvider with ChangeNotifier {
  List<PhotoboothTemplate> _templates = [];
  PhotoboothTemplate? _currentTemplate;
  bool _isEditing = false;
  
  List<PhotoboothTemplate> get templates => _templates;
  PhotoboothTemplate? get currentTemplate => _currentTemplate;
  bool get isEditing => _isEditing;
  
  Future<void> loadTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesJson = prefs.getStringList('templates') ?? [];
    _templates = templatesJson
        .map((json) => PhotoboothTemplate.fromJson(jsonDecode(json)))
        .toList();
    notifyListeners();
  }
  
  Future<void> _saveTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templatesJson = _templates
        .map((t) => jsonEncode(t.toJson()))
        .toList();
    await prefs.setStringList('templates', templatesJson);
  }
  
  void createTemplate(String name) {
    _currentTemplate = PhotoboothTemplate(
      id: const Uuid().v4(),
      name: name,
    );
    _isEditing = true;
    notifyListeners();
  }
  
  void addSlot() {
    if (_currentTemplate != null) {
      final slot = PhotoSlot(id: const Uuid().v4());
      _currentTemplate!.slots.add(slot);
      notifyListeners();
    }
  }
  
  void updateSlot(String slotId, PhotoSlot updatedSlot) {
    if (_currentTemplate != null) {
      final index = _currentTemplate!.slots.indexWhere((s) => s.id == slotId);
      if (index != -1) {
        _currentTemplate!.slots[index] = updatedSlot;
        notifyListeners();
      }
    }
  }
  
  void deleteSlot(String slotId) {
    if (_currentTemplate != null) {
      _currentTemplate!.slots.removeWhere((s) => s.id == slotId);
      notifyListeners();
    }
  }
  
  void setTemplateImage(String imagePath) {
    if (_currentTemplate != null) {
      _currentTemplate!.templateImagePath = imagePath;
      notifyListeners();
    }
  }
  
  void updateCopies(int copies) {
    if (_currentTemplate != null) {
      _currentTemplate!.copies = copies;
      notifyListeners();
    }
  }
  
  Future<void> saveTemplate() async {
    if (_currentTemplate != null) {
      final existingIndex = _templates.indexWhere((t) => t.id == _currentTemplate!.id);
      if (existingIndex != -1) {
        _templates[existingIndex] = _currentTemplate!;
      } else {
        _templates.add(_currentTemplate!);
      }
      await _saveTemplates();
      _currentTemplate = null;
      _isEditing = false;
      notifyListeners();
    }
  }
  
  Future<void> deleteTemplate(String templateId) async {
    _templates.removeWhere((t) => t.id == templateId);
    await _saveTemplates();
    notifyListeners();
  }
  
  void loadTemplateForEditing(PhotoboothTemplate template) {
    _currentTemplate = template;
    _isEditing = true;
    notifyListeners();
  }
  
  void cancelEditing() {
    _currentTemplate = null;
    _isEditing = false;
    notifyListeners();
  }
}