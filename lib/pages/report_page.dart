import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/dummy_data.dart';
import '../models/report_data.dart';
import '../providers/report_provider.dart';
import '../utils/app_theme.dart';
import '../utils/report_category.dart';
import '../utils/responsive.dart';
import '../widgets/app_card.dart';
import '../widgets/app_header.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/gradient_card_header.dart';
import '../widgets/section_label.dart';
import '../utils/input_decoration.dart';
import '../repositories/report_repository.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _facultyController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();

  static const List<String> _allowedExtensions = ['jpg', 'jpeg', 'png'];
  static const int _maxImageBytes = 600 * 1024;
  bool _sending = false;

  String _selectedCategory = 'Lainnya';
  XFile? _image;
  Uint8List? _imageBytes;

  String? _validatePhoto() {
    if (_imageBytes == null) {
      return 'Foto wajib diunggah';
    }

    return null;
  }

  @override
  void dispose() {
    _facultyController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showMessage(String text, {Color? color}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  void _showPickerSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            // Kamera tidak tersedia di Flutter Web
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil foto'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pickImage(ImageSource.camera);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 60,
    );
    if (file == null) return; //batal

    final extension = file.name.split('.').last.toLowerCase();
    final bytes = await file.readAsBytes();
    if (!mounted) return;

    if (!_allowedExtensions.contains(extension)) {
      _showMessage('Format foto harus JPG atau PNG');
      return;
    }
    if (bytes.length > _maxImageBytes) {
      _showMessage('Foto terlalu besar, pilih foto lain (maks. 600 KB)');
      return;
    }

    setState(() {
      _image = file;
      _imageBytes = bytes;
    });
  }

  void _removeImage() {
    setState(() {
      _image = null;
      _imageBytes = null;
    });
  }

  String _formatSize(int bytes) {
    if (bytes >= 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / 1024).round()} KB';
  }

  Future<void> _submitReport() async {
    final faculty = _facultyController.text.trim();
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final photoError = _validatePhoto();

    if (title.isEmpty || faculty.isEmpty || description.isEmpty) {
      _showMessage('Lokasi, fakultas/prodi, dan isi laporan wajib diisi!');
      return;
    }

    if (photoError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(photoError)));
      return;
    }
    setState(() => _sending = true);
    try {
      await context.read<ReportProvider>().addReport(
        ReportData(
          faculty: faculty,
          title: title,
          category: _selectedCategory,
          description: description,
          reporter: currentUser!,
        ),
        imageBytes: _imageBytes,
      );
      if (!mounted) return;
      _showMessage('Laporan berhasil dikirim!', color: Colors.green);
      Navigator.pop(context);
    } on ReportException catch (e) {
      if (!mounted) return;
      _showMessage(e.message, color: AppColors.error);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Widget _label(Responsive r, IconData icon, String text) =>
      SectionLabel(icon: icon, text: text);

  @override
  Widget build(BuildContext context) {
    final r = context.r;

    return AppScaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(r.pad, r.pad, r.pad, r.bottom),
                // Batasi lebar kartu & tengahkan di layar lebar
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: r.maxWidth),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [_buildCardHeader(), _buildForm(r)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader() {
    return const GradientCardHeader(
      icon: Icons.edit_square,
      title: 'Tulis Laporan Baru',
      subtitle: 'Sampaikan masalah dengan jelas agar cepat ditangani.',
    );
  }

  Widget _buildForm(Responsive r) {
    return Padding(
      padding: EdgeInsets.all(r.pad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //fakultas
          _label(r, Icons.school_outlined, 'Fakultas / Program Studi'),
          TextField(
            controller: _facultyController,
            style: AppTextStyles.regular(r.font(4)),
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.words,
            decoration: appInputDecoration(
              r,
              hint: 'Contoh: Fakultas Teknik / Teknik Informatika',
              icon: Icons.account_balance_outlined,
            ),
          ),
          SizedBox(height: r.pad),

          // Lokasi
          _label(r, Icons.place_outlined, 'Lokasi Laporan'),
          TextField(
            controller: _titleController,
            style: AppTextStyles.regular(r.font(4)),
            keyboardType: TextInputType.text,
            decoration: appInputDecoration(
              r,
              hint: 'Isi Lokasi kerusakan',
              icon: Icons.location_on_outlined,
            ),
          ),

          SizedBox(height: r.pad),

          // Kategori
          _label(r, Icons.category_outlined, 'Kategori'),
          _buildCategoryChips(r),

          SizedBox(height: r.pad),

          // Isi laporan
          _label(r, Icons.notes_outlined, 'Isi Laporan'),
          TextField(
            controller: _descriptionController,
            style: AppTextStyles.regular(r.font(4)),
            keyboardType: TextInputType.multiline,
            minLines: r.lines,
            maxLines: r.lines,
            decoration: appInputDecoration(
              r,
              hint: 'Jelaskan laporan Anda secara detail...',
            ),
          ),

          SizedBox(height: r.pad),

          // Lampiran foto
          _label(r, Icons.image_outlined, 'Lampiran Foto'),
          _buildPhotoPicker(r),

          SizedBox(height: r.pad),

          _buildButtons(r),
        ],
      ),
    );
  }

  Widget _buildCategoryChips(Responsive r) {
    return Wrap(
      spacing: r.gapS,
      runSpacing: r.gapS,
      children: [
        for (final entry in reportCategories.entries)
          _buildCategoryChip(r, entry.key, entry.value),
      ],
    );
  }

  Widget _buildCategoryChip(Responsive r, String name, IconData icon) {
    final selected = _selectedCategory == name;
    final color = selected ? AppColors.white : AppColors.primary;

    return ChoiceChip(
      avatar: Icon(icon, size: r.gap, color: color),
      label: Text(
        name,
        style: AppTextStyles.regular(r.font(4))
            .copyWith(color: selected ? AppColors.white : null),
      ),
      selected: selected,
      showCheckmark: false,
      backgroundColor: AppColors.white,
      selectedColor: AppColors.primary,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.border,
          width: r.stroke,
        ),
      ),
      onSelected: (_) => setState(() => _selectedCategory = name),
    );
  }

  Widget _buildPhotoPicker(Responsive r) {
    final bytes = _imageBytes;

    // Belum ada foto: area ketuk untuk memilih
    if (bytes == null) {
      return InkWell(
        borderRadius: BorderRadius.circular(r.radiusS),
        onTap: _showPickerSheet,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(r.pad),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(r.radiusS),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.4),
              width: r.stroke,
            ),
          ),
          child: Column(
            children: [
              Icon(
                Icons.add_photo_alternate_outlined,
                size: r.icon,
                color: AppColors.primary,
              ),
              SizedBox(height: r.gapS),
              Text(
                'Ketuk untuk memilih foto',
                style: AppTextStyles.bold(r.font(3.8)),
              ),
              SizedBox(height: r.gapS),
              Text(
                'Format: JPG/PNG. Maks. 600 KB',
                style: AppTextStyles.regular(
                  r.font(3.6),
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Sudah ada foto: tampilkan pratinjau
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(r.radiusS),
              child: Image.memory(
                bytes,
                width: double.infinity,
                height: r.sp(50),
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: r.gapS,
              right: r.gapS,
              child: Row(
                children: [
                  _photoAction(Icons.edit_outlined, _showPickerSheet),
                  SizedBox(width: r.gapS),
                  _photoAction(Icons.delete_outline, _removeImage),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: r.gapS),
        Text(
          '${_image!.name} · ${_formatSize(bytes.length)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.regular(r.font(3.6), color: AppColors.textGrey),
        ),
      ],
    );
  }

  Widget _photoAction(IconData icon, VoidCallback onPressed) {
    return IconButton.filled(
      onPressed: onPressed,
      icon: Icon(icon),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black54,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildButtons(Responsive r) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: _sending ? null : _submitReport,
            icon: _sending
                ? SizedBox(
                    width: r.gap,
                    height: r.gap,
                    child: CircularProgressIndicator(
                      strokeWidth: r.stroke,
                      color: AppColors.white,
                    ),
                  )
                : Icon(Icons.send, size: r.gap),
            label: Text(_sending ? 'Mengirim...' : 'Kirim'),
            // style tetap
          ),
        ),
        SizedBox(width: r.gap),
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              minimumSize: Size.fromHeight(r.button),
              side: BorderSide(color: AppColors.primary, width: r.strokeThick),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(r.radiusS),
              ),
            ),
            child: const Text('Batal'),
          ),
        ),
      ],
    );
  }
}
