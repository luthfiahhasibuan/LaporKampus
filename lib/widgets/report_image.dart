import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/report_provider.dart';
import '../utils/app_theme.dart';

class ReportImage extends StatefulWidget {
  const ReportImage({super.key, required this.reportId, required this.height});

  final String reportId;
  final double height;

  @override
  State<ReportImage> createState() => _ReportImageState();
}

class _ReportImageState extends State<ReportImage> {
  late final Future<Uint8List?> _image;

  @override
  void initState() {
    super.initState();
    _image = context.read<ReportProvider>().loadImage(widget.reportId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _image,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return _placeholder(const CircularProgressIndicator());
        }
        final bytes = snapshot.data;
        if (snapshot.hasError || bytes == null) {
          return _placeholder(
            const Icon(Icons.broken_image_outlined, color: AppColors.textGrey),
          );
        }
        return Image.memory(
          bytes,
          width: double.infinity,
          height: widget.height,
          fit: BoxFit.cover,
        );
      },
    );
  }

  Widget _placeholder(Widget child) {
    return Container(
      width: double.infinity,
      height: widget.height,
      color: AppColors.surfaceMuted,
      alignment: Alignment.center,
      child: child,
    );
  }
}
