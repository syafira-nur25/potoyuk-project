import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import '../models/template_model.dart';

class PrintScreen extends StatefulWidget {
  final PhotoboothTemplate template;
  final Map<String, String>? slotImages;
  
  const PrintScreen({
    super.key, 
    required this.template,
    this.slotImages,
  });

  @override
  State<PrintScreen> createState() => _PrintScreenState();
}

class _PrintScreenState extends State<PrintScreen> {
  bool _isDownloading = false;
  String _downloadStatus = '';

  Future<void> _downloadCompositeImage() async {
    if (widget.template.templateImagePath == null || widget.template.templateImagePath!.isEmpty) {
      _showSnackBar('Gambar template tidak ditemukan');
      return;
    }

    setState(() {
      _isDownloading = true;
      _downloadStatus = 'Membaca template bingkai...';
    });

    try {
      final templateFile = File(widget.template.templateImagePath!);
      final templateBytes = await templateFile.readAsBytes();
      final img.Image? baseTemplate = img.decodeImage(templateBytes);

      if (baseTemplate == null) {
        throw Exception('Gagal memproses gambar latar template');
      }

      final int canvasWidth = baseTemplate.width;
      final int canvasHeight = baseTemplate.height;
      final img.Image compositeCanvas = img.Image(width: canvasWidth, height: canvasHeight);

      if (widget.slotImages != null) {
        for (var slot in widget.template.slots) {
          final String? imagePath = widget.slotImages![slot.id];
          if (imagePath == null || imagePath.isEmpty) continue;

          setState(() {
            _downloadStatus = 'Memproses foto komponen slot...';
          });

          final userImgFile = File(imagePath);
          final userImgBytes = await userImgFile.readAsBytes();
          img.Image? userImage = img.decodeImage(userImgBytes);

          if (userImage != null) {
            final int targetX = ((slot.x / 100) * canvasWidth).round();
            final int targetY = ((slot.y / 100) * canvasHeight).round();
            final int targetW = ((slot.width / 100) * canvasWidth).round();
            final int targetH = ((slot.height / 100) * canvasHeight).round();

            img.Image resizedUserImg = img.copyResizeCropSquare(userImage, size: targetW);
            resizedUserImg = img.copyResize(resizedUserImg, width: targetW, height: targetH);

            if (slot.rotation != 0) {
              resizedUserImg = img.copyRotate(resizedUserImg, angle: slot.rotation.toInt());
            }

            img.compositeImage(
              compositeCanvas, 
              resizedUserImg, 
              dstX: targetX, 
              dstY: targetY,
            );
          }
        }
      }

      setState(() {
        _downloadStatus = 'Menyatukan bingkai strip...';
      });

      img.compositeImage(compositeCanvas, baseTemplate);
      final List<int> finalPngBytes = img.encodePng(compositeCanvas);

      String finalPath = '';
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String fileName = 'Photobooth_$timestamp.png';

      if (Platform.isAndroid) {
        final defaultDownloadDir = Directory('/storage/emulated/0/Download');
        if (await defaultDownloadDir.exists()) {
          finalPath = '${defaultDownloadDir.path}/$fileName';
        } else {
          finalPath = '/sdcard/Download/$fileName';
        }
      } else {
        finalPath = '${(await getTemporaryDirectory()).path}/$fileName';
      }
      
      final File outputFile = File(finalPath);
      await outputFile.writeAsBytes(finalPngBytes);

      setState(() {
        _isDownloading = false;
      });

      _showSnackBar('Gambar berhasil disimpan ke folder Download!\nFile: $fileName');
    } catch (e) {
      setState(() {
        _isDownloading = false;
      });
      _showSnackBar('Gagal mengunduh gambar: $e');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Download Gambar'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.template.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 4),
                Text('${widget.template.slots.length} photo slots aktif'),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: _isDownloading
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          _downloadStatus,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_search, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        const Text(
                          'Gambar siap untuk disatukan dan diunduh.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(25),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isDownloading ? null : _downloadCompositeImage,
                    icon: const Icon(Icons.download),
                    label: const Text('DOWNLOAD SEKARANG'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).primaryColor,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}