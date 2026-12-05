import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/report_data.dart';
import '../utils/app_theme.dart';
import '../utils/date_format.dart';
import '../utils/responsive.dart';
import 'app_card.dart';
import 'gradient_card_header.dart';
import 'report_status_chip.dart';

class RecentReportsCard extends StatelessWidget {
  const RecentReportsCard({
    super.key,
    required this.reports,
    required this.onReportTap,
  });

  final List<ReportData> reports;
  final ValueChanged<ReportData> onReportTap;

  static const int _maxItems = 5;

  @override
  Widget build(BuildContext context) {
    final r = context.r;
    final items = reports.take(_maxItems).toList();

    return AppCard(
      child: Column(
        children: [
          const GradientCardHeader(
            icon: Icons.history,
            title: 'Laporan Terbaru',
            subtitle: 'Ketuk laporan untuk melihat detail',
          ),
          if (items.isEmpty) _buildEmpty(r) else _buildTable(r, items),
        ],
      ),
    );
  }

  Widget _buildEmpty(Responsive r) {
    return Padding(
      padding: EdgeInsets.all(r.pad),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: r.icon * 2, color: AppColors.muted),
          SizedBox(height: r.gap),
          Text(
            'Belum ada laporan',
            style: AppTextStyles.regular(
              r.font(3.8),
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(Responsive r, List<ReportData> items) {
    final widths = _ColumnWidths(r);

    return LayoutBuilder(
      builder: (context, constraints) {
        final requiredWidth = widths.total + (r.gap * 6);
        final tableWidth = math
            .max(constraints.maxWidth, requiredWidth)
            .toDouble();

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                _buildColumnTitles(r, widths),

                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: r.stroke,
                      color: AppColors.muted.withValues(alpha: 0.4),
                    ),
                  _buildRow(r, widths, items[i]),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildColumnTitles(Responsive r, _ColumnWidths widths) {
    Text title(String text) {
      return Text(text, style: AppTextStyles.bold(r.font(3.4)));
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(r.gap, r.gap, r.gap, r.gapS),
      child: _RowLayout(
        widths: widths,
        title: title('Lokasi'),
        category: title('Kategori'),
        status: title('Status'),
        date: title('Tanggal'),
      ),
    );
  }

  Widget _buildRow(Responsive r, _ColumnWidths widths, ReportData report) {
    return InkWell(
      onTap: () => onReportTap(report),
      child: Padding(
        padding: EdgeInsets.all(r.gap),
        child: _RowLayout(
          widths: widths,
          title: Text(
            report.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bold(r.font(3.6)),
          ),
          category: Text(
            report.category,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.medium(r.font(3.2), color: AppColors.textGrey),
          ),
          status: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: ReportStatusChip(status: report.status),
          ),
          date: Text(
            formatDate(report.createdAt),
            style: AppTextStyles.regular(
              r.font(3.2),
              color: AppColors.textGrey,
            ),
          ),
        ),
      ),
    );
  }
}

class _ColumnWidths {
  _ColumnWidths(Responsive r)
    : title = r.sp(42),
      category = r.sp(28),
      status = r.sp(45),
      date = r.sp(30);

  final double title;
  final double category;
  final double status;
  final double date;

  double get total => title + category + status + date;
}

class _RowLayout extends StatelessWidget {
  const _RowLayout({
    required this.widths,
    required this.title,
    required this.category,
    required this.status,
    required this.date,
  });

  final _ColumnWidths widths;
  final Widget title;
  final Widget category;
  final Widget status;
  final Widget date;

  @override
  Widget build(BuildContext context) {
    final gap = context.r.gap;

    Widget cell(Widget child) {
      return Padding(
        padding: EdgeInsets.only(right: gap),
        child: Align(alignment: Alignment.centerLeft, child: child),
      );
    }

    return Row(
      children: [
        SizedBox(width: widths.title, child: cell(title)),
        SizedBox(width: widths.category, child: cell(category)),
        SizedBox(width: widths.status, child: cell(status)),
        SizedBox(width: widths.date, child: cell(date)),
      ],
    );
  }
}
