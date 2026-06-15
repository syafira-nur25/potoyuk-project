import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/template_provider.dart';
import '../models/template_model.dart';
import 'print_screen.dart';

class AddPhotosScreen extends StatefulWidget {
  final PhotoboothTemplate? initialTemplate;
  
  const AddPhotosScreen({super.key, this.initialTemplate});

  @override
  State<AddPhotosScreen> createState() => _AddPhotosScreenState();
}

class _AddPhotosScreenState extends State<AddPhotosScreen> {
  final ImagePicker _picker = ImagePicker();
  PhotoboothTemplate? _selectedTemplate;
  final Map<String, String> _slotImages = {};
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialTemplate != null) {
        setState(() {
          _selectedTemplate = widget.initialTemplate;
        });
      } else {
        _showTemplateSelector();
      }
    });
  }
  
  void _showTemplateSelector() {
    final provider = context.read<TemplateProvider>();
    
    if (provider.templates.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Belum Ada Template'),
          content: const Text('Silakan buat template terlebih dahulu'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Template'),
        content: SizedBox(
          width: 400,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.templates.length,
            itemBuilder: (context, index) {
              final template = provider.templates[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: template.templateImagePath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Image.file(
                            File(template.templateImagePath!),
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.image, size: 40),
                  title: Text(template.name),
                  subtitle: Text('${template.slots.length} slots'),
                  onTap: () {
                    setState(() {
                      _selectedTemplate = template;
                      _slotImages.clear();
                    });
                    Navigator.pop(ctx);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  
  Future<void> _pickImageForSlot(String slotId) async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final file = File(image.path);
        if (await file.exists()) {
          setState(() {
            _slotImages[slotId] = image.path;
          });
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
  
  void _changeTemplate() {
    setState(() {
      _selectedTemplate = null;
      _slotImages.clear();
    });
    _showTemplateSelector();
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedTemplate == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Tambah Foto ke Template'),
          backgroundColor: Theme.of(context).primaryColor,
        ),
        body: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Memuat template...'),
            ],
          ),
        ),
      );
    }
    
    final template = _selectedTemplate!;
    final allSlotsFilled = template.slots.every((slot) => _slotImages.containsKey(slot.id));
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Tambah Foto - ${template.name}'),
        backgroundColor: Theme.of(context).primaryColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.change_circle),
            onPressed: _changeTemplate,
            tooltip: 'Ganti Template',
          ),
          if (allSlotsFilled)
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PrintScreen(
                      template: template,
                      slotImages: _slotImages,
                    ),
                  ),
                );
              },
              tooltip: 'Download Gambar',
            ),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: 200,
            child: Container(
              color: Colors.grey[100],
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    color: Colors.blue[50],
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(template.name, 
                             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
                        Text('${template.slots.length} slots', 
                             style: const TextStyle(fontSize: 9, color: Colors.grey)),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(6),
                      children: [
                        ...template.slots.asMap().entries.map((entry) {
                          final slot = entry.value;
                          final hasImage = _slotImages.containsKey(slot.id);
                          final index = entry.key;
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: hasImage ? Colors.green[50] : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: hasImage ? Colors.green : Colors.grey[300]!,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: hasImage ? Colors.green : Colors.grey[400],
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 9,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        hasImage ? '✓ Slot ${index + 1}' : 'Slot ${index + 1}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                          color: hasImage ? Colors.green[700] : Colors.black,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: () => _pickImageForSlot(slot.id),
                                    icon: Icon(
                                      hasImage ? Icons.refresh : Icons.add_photo_alternate,
                                      size: 12,
                                    ),
                                    label: Text(
                                      hasImage ? 'Ganti' : 'Pilih',
                                      style: const TextStyle(fontSize: 9),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 3),
                                    ),
                                  ),
                                ),
                                if (hasImage) ...[
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: Image.file(
                                      File(_slotImages[slot.id]!),
                                      height: 50,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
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
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Container(
              color: Colors.grey[300],
              child: _buildPreviewArea(template),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewArea(PhotoboothTemplate template) {
    if (template.templateImagePath == null || template.templateImagePath!.isEmpty) {
      return const Center(child: Text('TEMPLATE TIDAK PUNYA GAMBAR'));
    }
    
    final file = File(template.templateImagePath!);
    if (!file.existsSync()) {
      return const Center(child: Text('FILE TIDAK DITEMUKAN!'));
    }
    
    return Center(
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
                      ...template.slots.map((slot) {
                        final imagePath = _slotImages[slot.id];
                        if (imagePath == null) return const SizedBox.shrink();
                        
                        return Positioned(
                          left: (slot.x / 100) * constraints.maxWidth,
                          top: (slot.y / 100) * constraints.maxHeight,
                          width: (slot.width / 100) * constraints.maxWidth,
                          height: (slot.height / 100) * constraints.maxHeight,
                          child: Transform.rotate(
                            angle: slot.rotation * 3.141592653589793 / 180,
                            child: Image.file(File(imagePath), fit: BoxFit.cover),
                          ),
                        );
                      }),
                      
                      Positioned.fill(
                        child: Image.file(
                          file,
                          fit: BoxFit.fill,
                        ),
                      ),
                      
                      ...template.slots.asMap().entries.map((entry) {
                        final index = entry.key;
                        final slot = entry.value;
                        if (_slotImages.containsKey(slot.id)) return const SizedBox.shrink();
                        
                        return Positioned(
                          left: (slot.x / 100) * constraints.maxWidth,
                          top: (slot.y / 100) * constraints.maxHeight,
                          width: (slot.width / 100) * constraints.maxWidth,
                          height: (slot.height / 100) * constraints.maxHeight,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.red, width: 2),
                              color: Colors.red.withAlpha(51),
                            ),
                            child: Center(
                              child: Text(
                                'Slot ${index + 1}',
                                style: const TextStyle(
                                  color: Colors.red, 
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12
                                ),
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
    );
  }

  Future<Size> _getImageSize(File file) async {
    final bytes = await file.readAsBytes();
    final image = await decodeImageFromList(bytes);
    return Size(image.width.toDouble(), image.height.toDouble());
  }
}