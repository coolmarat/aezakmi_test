import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../models/image_model.dart';
import '../../../widgets/gradient_background.dart';
import '../../../widgets/loading_overlay.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/editor_provider.dart';
import '../widgets/drawing_canvas.dart';

class EditorScreen extends StatefulWidget {
  final ImageModel? existingImage;

  const EditorScreen({super.key, this.existingImage});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  late EditorProvider _editorProvider;

  @override
  void initState() {
    super.initState();
    _editorProvider = EditorProvider();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.existingImage != null) {
        _editorProvider.initExistingImage(widget.existingImage!);
      } else {
        _editorProvider.initNewImage();
      }
    });
  }

  @override
  void dispose() {
    _editorProvider.dispose();
    super.dispose();
  }

  Future<Uint8List?> _captureCanvas() async {
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return null;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }

  Future<void> _saveImage() async {
    final authProvider = context.read<AuthProvider>();
    final title = widget.existingImage?.title ??
        'Image_${DateTime.now().millisecondsSinceEpoch}';

    final imageBytes = await _captureCanvas();
    if (imageBytes == null) {
      _showError(AppStrings.saveError);
      return;
    }

    final success = await _editorProvider.saveImage(
      userId: authProvider.user!.uid,
      authorName: authProvider.userName,
      title: title,
      imageBytes: imageBytes,
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.saveSuccess),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop();
    } else if (mounted) {
      _showError(_editorProvider.error ?? AppStrings.saveError);
    }
  }

  Future<void> _shareImage() async {
    final imageBytes = await _captureCanvas();
    if (imageBytes == null) {
      _showError(AppStrings.saveError);
      return;
    }

    final title = widget.existingImage?.title ?? 'Artiva_Image';
    await _editorProvider.shareImage(imageBytes, title);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Выберите цвет',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: _editorProvider.brushColor,
            onColorChanged: (color) {
              _editorProvider.setBrushColor(color);
            },
            enableAlpha: false,
            displayThumbColor: true,
            pickerAreaHeightPercent: 0.8,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.ok),
          ),
        ],
      ),
    );
  }

  void _showBrushSizeSlider() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => ListenableBuilder(
        listenable: _editorProvider,
        builder: (context, child) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Размер кисти',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Slider(
                  value: _editorProvider.brushSize,
                  min: AppConstants.minBrushSize,
                  max: AppConstants.maxBrushSize,
                  activeColor: AppColors.primary,
                  onChanged: (value) {
                    _editorProvider.setBrushSize(value);
                  },
                ),
                Text(
                  '${_editorProvider.brushSize.toInt()} px',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _editorProvider,
      builder: (context, child) {
        return LoadingOverlay(
          isLoading: _editorProvider.isSaving,
          message: AppStrings.saving,
          child: GradientBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              appBar: AppBar(
                backgroundColor: Colors.transparent,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios),
                  onPressed: () => Navigator.pop(context),
                ),
                title: Text(
                  widget.existingImage != null
                      ? AppStrings.editing
                      : AppStrings.newImage,
                ),
                centerTitle: true,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.check, color: AppColors.textPrimary),
                    onPressed: _saveImage,
                  ),
                ],
              ),
              body: Column(
                children: [
                  _buildToolbar(),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: DrawingCanvas(
                        repaintKey: _canvasKey,
                        strokes: _editorProvider.strokes,
                        currentStroke: _editorProvider.currentStroke,
                        backgroundImage: _editorProvider.backgroundImage,
                        onPanStart: _editorProvider.startStroke,
                        onPanUpdate: _editorProvider.updateStroke,
                        onPanEnd: _editorProvider.endStroke,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildToolbar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildToolButton(
            icon: Icons.download,
            isSelected: false,
            onTap: _saveImage,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.share,
            isSelected: false,
            onTap: _shareImage,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.brush,
            isSelected: _editorProvider.currentTool == EditorTool.brush,
            onTap: () => _editorProvider.setTool(EditorTool.brush),
            onLongPress: _showBrushSizeSlider,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.auto_fix_high,
            isSelected: _editorProvider.currentTool == EditorTool.eraser,
            onTap: () => _editorProvider.setTool(EditorTool.eraser),
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.palette,
            isSelected: false,
            onTap: _showColorPicker,
            color: _editorProvider.brushColor,
          ),
          const SizedBox(width: 8),
          _buildToolButton(
            icon: Icons.photo_library,
            isSelected: false,
            onTap: _editorProvider.importFromGallery,
          ),
        ],
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    VoidCallback? onLongPress,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary.withValues(alpha: 0.3)
              : AppColors.surface.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 2)
              : null,
        ),
        child: Icon(
          icon,
          color:
              color ?? (isSelected ? AppColors.primary : AppColors.textPrimary),
          size: 24,
        ),
      ),
    );
  }
}
