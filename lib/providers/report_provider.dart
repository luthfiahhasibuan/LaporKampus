import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/report_data.dart';
import '../models/user_model.dart';
import '../repositories/report_repository.dart';

enum ReportFilter {
  all('Semua', 'Belum ada laporan.'),
  sent('Terkirim', 'Belum ada laporan yang menunggu tanggapan.'),
  responded('Ditanggapi', 'Belum ada laporan yang ditanggapi.');

  const ReportFilter(this.label, this.emptyMessage);

  final String label;
  final String emptyMessage;

  bool matches(ReportData report) => switch (this) {
    ReportFilter.all => true,
    ReportFilter.sent => report.status == ReportStatus.sent,
    ReportFilter.responded => report.status == ReportStatus.responded,
  };
}

class ReportProvider extends ChangeNotifier {
  ReportProvider({ReportRepository? repository})
    : _repository = repository ?? ReportRepository();

  final ReportRepository _repository;
  StreamSubscription<List<ReportData>>? _subscription;

  List<ReportData> _reports = [];
  ReportFilter _filter = ReportFilter.all;
  bool _isLoading = false;
  String? _error;

  List<ReportData> get reports => List.unmodifiable(_reports);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Statistik (dipakai beranda dan dashboard admin)
  int get total => reports.length;
  int get sent => reports.length;
  int get responded => countOf(ReportFilter.responded);

  // Filter halaman daftar laporan
  ReportFilter get filter => _filter;

  List<ReportData> get filteredReports =>
      _reports.where(_filter.matches).toList();

  List<ReportData> get pendingReports =>
      _reports.where(ReportFilter.sent.matches).toList();

  int countOf(ReportFilter filter) => _reports.where(filter.matches).length;

  void setFilter(ReportFilter filter) {
    if (filter == _filter) return;
    _filter = filter;
    notifyListeners();
  }

  void start(UserModel user) {
    _subscription?.cancel();
    _reports = [];
    _filter = ReportFilter.all;
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = _repository
        .watchReports(user)
        .listen(_onReports, onError: _onError);
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
    _reports = [];
    _filter = ReportFilter.all;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  void _onReports(List<ReportData> incoming) {
    final existing = {for (final report in _reports) report.id: report};
    _reports = [for (final item in incoming) _merge(existing[item.id], item)];
    _isLoading = false;
    _error = null;
    notifyListeners();
  }

  ReportData _merge(ReportData? current, ReportData incoming) {
    if (current == null) return incoming;
    current
      ..status = incoming.status
      ..response = incoming.response
      ..respondedAt = incoming.respondedAt;
    return current;
  }

  void _onError(Object error) {
    _isLoading = false;
    _error = 'Gagal memuat laporan. Periksa koneksi internet.';
    notifyListeners();
  }

  Future<void> addReport(ReportData report, {Uint8List? imageBytes}) =>
      _repository.addReport(report, imageBytes: imageBytes);

  Future<void> updateStatus(ReportData report, String status) =>
      _repository.updateStatus(report.id, status);

  Future<void> respond(ReportData report, String response) =>
      _repository.respond(report.id, response);

  Future<Uint8List?> loadImage(String reportId) =>
      _repository.fetchImage(reportId);

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
