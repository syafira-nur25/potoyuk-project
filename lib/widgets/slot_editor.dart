import 'package:flutter/material.dart';
import '../models/template_model.dart';

class SlotEditor extends StatefulWidget {
  final PhotoSlot slot;
  final int slotNumber;
  final Function(PhotoSlot) onUpdate;
  final VoidCallback onDelete;
  
  const SlotEditor({
    super.key,
    required this.slot,
    required this.slotNumber,
    required this.onUpdate,
    required this.onDelete,
  });

  @override
  State<SlotEditor> createState() => _SlotEditorState();
}

class _SlotEditorState extends State<SlotEditor> {
  late TextEditingController _xController;
  late TextEditingController _yController;
  late TextEditingController _widthController;
  late TextEditingController _heightController;
  late TextEditingController _rotationController;
  String _photoSource = 'gallery';
  
  @override
  void initState() {
    super.initState();
    _xController = TextEditingController(text: widget.slot.x.toString());
    _yController = TextEditingController(text: widget.slot.y.toString());
    _widthController = TextEditingController(text: widget.slot.width.toString());
    _heightController = TextEditingController(text: widget.slot.height.toString());
    _rotationController = TextEditingController(text: widget.slot.rotation.toString());
    _photoSource = widget.slot.photoSource;
  }
  
  @override
  void dispose() {
    _xController.dispose();
    _yController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _rotationController.dispose();
    super.dispose();
  }
  
  void _updateSlot() {
    final updatedSlot = PhotoSlot(
      id: widget.slot.id,
      x: double.tryParse(_xController.text) ?? 0,
      y: double.tryParse(_yController.text) ?? 0,
      width: double.tryParse(_widthController.text) ?? 20,
      height: double.tryParse(_heightController.text) ?? 25,
      rotation: double.tryParse(_rotationController.text) ?? 0,
      photoSource: _photoSource,
    );
    widget.onUpdate(updatedSlot);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        title: Text('Slot ${widget.slotNumber}'),
        subtitle: Text('Position: ${widget.slot.x.toStringAsFixed(1)}, ${widget.slot.y.toStringAsFixed(1)}'),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: widget.onDelete,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _xController,
                        decoration: const InputDecoration(
                          labelText: 'X (%)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _updateSlot(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _yController,
                        decoration: const InputDecoration(
                          labelText: 'Y (%)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _updateSlot(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _widthController,
                        decoration: const InputDecoration(
                          labelText: 'Width (%)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _updateSlot(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _heightController,
                        decoration: const InputDecoration(
                          labelText: 'Height (%)',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (_) => _updateSlot(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _rotationController,
                  decoration: const InputDecoration(
                    labelText: 'Rotation (degrees)',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => _updateSlot(),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _photoSource,
                  decoration: const InputDecoration(
                    labelText: 'Photo Source',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'camera', child: Text('Camera')),
                    DropdownMenuItem(value: 'gallery', child: Text('Gallery')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _photoSource = value!;
                      _updateSlot();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}