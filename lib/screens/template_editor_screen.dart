import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../providers/template_provider.dart';
import '../models/template_model.dart';

class TemplateEditorScreen extends StatefulWidget {
  const TemplateEditorScreen({super.key});

  @override
  State<TemplateEditorScreen> createState() => _TemplateEditorScreenState();
}

class _TemplateEditorScreenState extends State<TemplateEditorScreen> {
  final ImagePicker _picker = ImagePicker();
  int? _selectedSlotIndex;
  
  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final file = File(image.path);
        if (await file.exists()) {
          if (mounted) {
            context.read<TemplateProvider>().setTemplateImage(image.path);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
  
  Future<void> _saveTemplate() async {
    final provider = context.read<TemplateProvider>();
    await provider.saveTemplate();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template berhasil disimpan')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Template'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveTemplate,
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: Consumer<TemplateProvider>(
        builder: (context, provider, child) {
          final template = provider.currentTemplate;
          if (template == null) {
            return const Center(child: Text('No template selected'));
          }
          
          return Row(
            children: [
              Container(
                width: 250,
                color: Colors.grey[100],
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      color: Colors.white,
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Template', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          const SizedBox(height: 8),
                          template.templateImagePath != null
                              ? Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.file(
                                        File(template.templateImagePath!),
                                        height: 120,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: () => provider.setTemplateImage(''),
                                        child: const CircleAvatar(
                                          backgroundColor: Colors.red,
                                          radius: 12,
                                          child: Icon(Icons.close, size: 14, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : SizedBox(
                                  height: 120,
                                  child: OutlinedButton.icon(
                                    onPressed: _pickImage,
                                    icon: const Icon(Icons.upload, size: 16),
                                    label: const Text('Upload', style: TextStyle(fontSize: 11)),
                                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 40)),
                                  ),
                                ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Container(
                      padding: const EdgeInsets.all(12),
                      width: double.infinity,
                      color: Colors.blue[50],
                      child: ElevatedButton.icon(
                        onPressed: provider.addSlot,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Slot', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          minimumSize: const Size(double.infinity, 36),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(8),
                        children: [
                          const Text('Slots', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 8),
                          ...template.slots.asMap().entries.map((entry) {
                            final index = entry.key;
                            final slot = entry.value;
                            final isSelected = _selectedSlotIndex == index;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected ? Colors.blue[100] : Colors.white,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.grey[300]!,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 24,
                                    height: 24,
                                    decoration: BoxDecoration(
                                      color: isSelected ? Colors.blue : Colors.grey[400],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(child: Text('Slot', style: TextStyle(fontSize: 12))),
                                  GestureDetector(
                                    onTap: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => _buildRotationDialog(provider, slot),
                                      );
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text('${slot.rotation.toInt()}°', style: const TextStyle(fontSize: 11)),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red, size: 18),
                                    onPressed: () => provider.deleteSlot(slot.id),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Container(
                  color: Colors.white,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        color: Colors.grey[50],
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Preview', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('Tap slot to select • Drag to move • Drag corner to resize', style: TextStyle(color: Colors.grey, fontSize: 11)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _buildPreviewArea(template, provider),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRotationDialog(TemplateProvider provider, PhotoSlot slot) {
    return AlertDialog(
      title: const Text('Rotation', style: TextStyle(fontSize: 14)),
      content: SizedBox(
        width: 300,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Slider(
              value: slot.rotation,
              min: 0,
              max: 360,
              divisions: 360,
              label: '${slot.rotation.toInt()}°',
              onChanged: (value) {
                provider.updateSlot(slot.id, slot..rotation = value);
              },
            ),
            Text('${slot.rotation.toInt()}°', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
      ],
    );
  }

  Widget _buildPreviewArea(PhotoboothTemplate template, TemplateProvider provider) {
    if (template.templateImagePath == null || template.templateImagePath!.isEmpty) {
      return const Center(child: Text('Upload template image'));
    }

    final file = File(template.templateImagePath!);

    return GestureDetector(
      onTap: () => setState(() => _selectedSlotIndex = null),
      child: Container(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: FutureBuilder<Size>(
              future: _getImageSize(file),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const CircularProgressIndicator();

                final imageSize = snapshot.data!;
                final imageAspectRatio = imageSize.width / imageSize.height;

                return AspectRatio(
                  aspectRatio: imageAspectRatio,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: Image.file(
                              file,
                              fit: BoxFit.fill,
                            ),
                          ),
                          ...template.slots.asMap().entries.map((entry) {
                            final index = entry.key;
                            final slot = entry.value;
                            final isSelected = _selectedSlotIndex == index;

                            return Positioned(
                              left: (slot.x / 100) * constraints.maxWidth,
                              top: (slot.y / 100) * constraints.maxHeight,
                              width: (slot.width / 100) * constraints.maxWidth,
                              height: (slot.height / 100) * constraints.maxHeight,
                              child: GestureDetector(
                                onTapDown: (_) {
                                  setState(() => _selectedSlotIndex = index);
                                },
                                onPanUpdate: (details) {
                                  final newX = slot.x + (details.delta.dx / constraints.maxWidth * 100);
                                  final newY = slot.y + (details.delta.dy / constraints.maxHeight * 100);
                                  provider.updateSlot(
                                    slot.id,
                                    slot
                                      ..x = newX.clamp(0.0, 100.0 - slot.width)
                                      ..y = newY.clamp(0.0, 100.0 - slot.height),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: isSelected ? Colors.blue : Colors.red,
                                        width: isSelected ? 3 : 2),
                                    color: isSelected
                                        ? Colors.blue.withAlpha(51)
                                        : Colors.red.withAlpha(38),
                                  ),
                                  child: Stack(
                                    children: [
                                      Center(
                                        child: Text(
                                          'Slot ${index + 1}',
                                          style: TextStyle(
                                              color: isSelected ? Colors.blue : Colors.red,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 12),
                                        ),
                                      ),
                                      if (isSelected) ...[
                                        Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: _buildResizeHandle(slot, ResizeHandle.bottomRight, provider, constraints)),
                                        Positioned(
                                            bottom: 0,
                                            left: 0,
                                            child: _buildResizeHandle(slot, ResizeHandle.bottomLeft, provider, constraints)),
                                        Positioned(
                                            top: 0,
                                            right: 0,
                                            child: _buildResizeHandle(slot, ResizeHandle.topRight, provider, constraints)),
                                        Positioned(
                                            top: 0,
                                            left: 0,
                                            child: _buildResizeHandle(slot, ResizeHandle.topLeft, provider, constraints)),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResizeHandle(PhotoSlot slot, ResizeHandle handle, TemplateProvider provider, BoxConstraints constraints) {
    return GestureDetector(
      onPanUpdate: (details) {
        double dx = details.delta.dx / constraints.maxWidth * 100;
        double dy = details.delta.dy / constraints.maxHeight * 100;
        
        double newWidth = slot.width;
        double newHeight = slot.height;
        double newX = slot.x;
        double newY = slot.y;
        
        switch (handle) {
          case ResizeHandle.bottomRight:
            newWidth = (slot.width + dx).clamp(5.0, 100.0 - slot.x);
            newHeight = (slot.height + dy).clamp(5.0, 100.0 - slot.y);
            break;
          case ResizeHandle.bottomLeft:
            double targetWidth = slot.width - dx;
            if (targetWidth >= 5.0 && slot.x + dx >= 0) {
              newWidth = targetWidth;
              newX = slot.x + dx;
            }
            newHeight = (slot.height + dy).clamp(5.0, 100.0 - slot.y);
            break;
          case ResizeHandle.topRight:
            newWidth = (slot.width + dx).clamp(5.0, 100.0 - slot.x);
            double targetHeight = slot.height - dy;
            if (targetHeight >= 5.0 && slot.y + dy >= 0) {
              newHeight = targetHeight;
              newY = slot.y + dy;
            }
            break;
          case ResizeHandle.topLeft:
            double targetWidth = slot.width - dx;
            if (targetWidth >= 5.0 && slot.x + dx >= 0) {
              newWidth = targetWidth;
              newX = slot.x + dx;
            }
            double targetHeight = slot.height - dy;
            if (targetHeight >= 5.0 && slot.y + dy >= 0) {
              newHeight = targetHeight;
              newY = slot.y + dy;
            }
            break;
        }
        
        provider.updateSlot(
          slot.id,
          slot
            ..x = newX
            ..y = newY
            ..width = newWidth
            ..height = newHeight,
        );
      },
      child: Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Future<Size> _getImageSize(File file) async {
    final bytes = await file.readAsBytes();
    final image = await decodeImageFromList(bytes);
    return Size(image.width.toDouble(), image.height.toDouble());
  }
}

enum ResizeHandle { topLeft, topRight, bottomLeft, bottomRight }