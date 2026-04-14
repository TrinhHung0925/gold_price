import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../resource/app_colors.dart';
import '../../resource/app_text.dart';
import 'chart_detail_controller.dart';

class ChartDetailView extends StatefulWidget {
  ChartDetailView({super.key}) {
    if (!Get.isRegistered<ChartDetailController>()) {
      Get.put(ChartDetailController());
    }
  }

  @override
  State<ChartDetailView> createState() => _ChartDetailViewState();
}

class _ChartDetailViewState extends State<ChartDetailView> {
  final controller = Get.find<ChartDetailController>();
  final _priceFormat = NumberFormat('#,##0.00', 'en_US');
  final _dateFormat = DateFormat('dd/MM');
  final _fullDateFormat = DateFormat('dd/MM/yyyy');

  String _weekdayVi(int weekday) {
    const days = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'CN'];
    return days[(weekday - 1).clamp(0, 6)];
  }

  @override
  void dispose() {
    Get.delete<ChartDetailController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: Obx(() {
                if (controller.isLoading.value && controller.allData.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  );
                }
                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 12.h),
                      _buildSummaryRow(),
                      SizedBox(height: 16.h),
                      _buildRangeSelector(),
                      SizedBox(height: 16.h),
                      _buildChart(),
                      SizedBox(height: 16.h),
                      _buildDayDetail(),
                      SizedBox(height: 20.h),
                      _buildDayList(),
                      SizedBox(height: 24.h),
                    ],
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.textPrimary, size: 20.sp),
            onPressed: () => Get.back(),
          ),
          Expanded(
            child: Text('Biểu Đồ Chi Tiết', style: AppText.heading),
          ),
          Obx(() => controller.isLoading.value
              ? Padding(
                  padding: EdgeInsets.all(14.w),
                  child: SizedBox(
                    width: 18.w,
                    height: 18.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppColors.gold),
                    ),
                  ),
                )
              : const SizedBox()),
        ],
      ),
    );
  }

  Widget _buildSummaryRow() {
    return Obx(() {
      final data = controller.allData;
      if (data.isEmpty) return const SizedBox();

      final last = data.last;
      final change = controller.overallChange;
      final percent = controller.overallChangePercent;
      final isPos = change >= 0;
      final color = isPos ? AppColors.green : AppColors.red;

      return Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.gold.withOpacity(0.25)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('XAU/USD (GC=F)', style: AppText.small),
                  SizedBox(height: 4.h),
                  Text('\$${_priceFormat.format(last.price)}',
                      style: AppText.heading.copyWith(color: AppColors.gold)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '${isPos ? '+' : ''}${percent.toStringAsFixed(2)}%',
                    style: AppText.bodyBold.copyWith(color: color),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${isPos ? '+' : ''}\$${_priceFormat.format(change)}',
                  style: AppText.small.copyWith(color: color),
                ),
                SizedBox(height: 2.h),
                Text(
                  'trong ${controller.selectedRange.value.label}',
                  style: AppText.small,
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  Widget _buildRangeSelector() {
    return Obx(() {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: ChartRange.values.map((range) {
            final isSelected = controller.selectedRange.value == range;
            return GestureDetector(
              onTap: () => controller.fetchRange(range),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: EdgeInsets.only(right: 8.w),
                padding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.gold : AppColors.card,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.gold
                        : AppColors.divider,
                  ),
                ),
                child: Text(
                  range.label,
                  style: AppText.small.copyWith(
                    color: isSelected
                        ? AppColors.background
                        : AppColors.textSecondary,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      );
    });
  }

  Widget _buildChart() {
    return Obx(() {
      final data = controller.allData;
      if (data.length < 2) {
        return Container(
          height: 260.h,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Center(
              child: Text('Chưa đủ dữ liệu', style: AppText.small)),
        );
      }

      final minP = controller.minPrice;
      final maxP = controller.maxPrice;
      final pad = (maxP - minP) * 0.12;
      final selectedIdx = controller.selectedIndex.value;

      final spots = data.asMap().entries.map((e) {
        return FlSpot(e.key.toDouble(), e.value.price);
      }).toList();

      // Vertical line for selected index
      final extraLines = selectedIdx != null
          ? ExtraLinesData(verticalLines: [
              VerticalLine(
                x: selectedIdx.toDouble(),
                color: AppColors.gold.withOpacity(0.5),
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ])
          : null;

      return Container(
        padding: EdgeInsets.fromLTRB(4.w, 16.h, 12.w, 8.h),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: SizedBox(
          height: 260.h,
          child: LineChart(
            LineChartData(
              minY: minP - pad,
              maxY: maxP + pad,
              extraLinesData: extraLines,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: (maxP - minP) / 4,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: AppColors.divider, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 62.w,
                    getTitlesWidget: (value, _) => Text(
                      '\$${(value / 1000).toStringAsFixed(1)}k',
                      style: AppText.small,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22.h,
                    interval: (data.length / 4).ceilToDouble(),
                    getTitlesWidget: (value, _) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= data.length) return const SizedBox();
                      return Text(
                        _dateFormat.format(data[idx].date),
                        style: AppText.small,
                      );
                    },
                  ),
                ),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false)),
              ),
              lineTouchData: LineTouchData(
                handleBuiltInTouches: false,
                touchCallback:
                    (FlTouchEvent event, LineTouchResponse? response) {
                  if (event is FlTapUpEvent ||
                      event is FlPanUpdateEvent ||
                      event is FlLongPressStart ||
                      event is FlLongPressMoveUpdate) {
                    final spots = response?.lineBarSpots;
                    if (spots != null && spots.isNotEmpty) {
                      controller.selectIndex(spots[0].x.toInt());
                    }
                  }
                },
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.3,
                  color: AppColors.gold,
                  barWidth: 2,
                  dotData: FlDotData(
                    show: true,
                    checkToShowDot: (spot, _) =>
                        spot.x.toInt() == (selectedIdx ?? -1),
                    getDotPainter: (spot, percent, bar, index) =>
                        FlDotCirclePainter(
                      radius: 6,
                      color: AppColors.gold,
                      strokeWidth: 2.5,
                      strokeColor: AppColors.background,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.gold.withOpacity(0.18),
                        AppColors.gold.withOpacity(0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  Widget _buildDayDetail() {
    return Obx(() {
      final day = controller.selectedDay;
      if (day == null) {
        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 12.h),
          child: Text(
            'Chạm vào biểu đồ để xem chi tiết từng ngày',
            style: AppText.small,
            textAlign: TextAlign.center,
          ),
        );
      }

      final prev = controller.selectedDayPrev;
      final changeVal = prev != null ? day.price - prev.price : 0.0;
      final changePercent = (prev != null && prev.price != 0)
          ? (changeVal / prev.price) * 100
          : 0.0;
      final isPos = changeVal >= 0;
      final color = isPos ? AppColors.green : AppColors.red;

      return GestureDetector(
        onTap: controller.clearSelection,
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(14.r),
            border:
                Border.all(color: AppColors.gold.withOpacity(0.5), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 13.sp, color: AppColors.gold),
                    SizedBox(width: 6.w),
                    Text(
                      '${_weekdayVi(day.date.weekday)}, ${_fullDateFormat.format(day.date)}',
                      style: AppText.body.copyWith(color: AppColors.gold),
                    ),
                  ]),
                  Icon(Icons.close_rounded,
                      size: 16.sp, color: AppColors.textSecondary),
                ],
              ),
              Divider(color: AppColors.divider, height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: _detailCell(
                      label: 'Giá đóng cửa',
                      value: '\$${_priceFormat.format(day.price)}',
                      valueColor: AppColors.textPrimary,
                      large: true,
                    ),
                  ),
                  if (prev != null) ...[
                    Container(
                        width: 1, height: 48.h, color: AppColors.divider),
                    Expanded(
                      child: Column(
                        children: [
                          _detailCell(
                            label: 'Thay đổi (\$)',
                            value:
                                '${isPos ? '+' : ''}\$${_priceFormat.format(changeVal)}',
                            valueColor: color,
                          ),
                          SizedBox(height: 8.h),
                          _detailCell(
                            label: 'Thay đổi (%)',
                            value:
                                '${isPos ? '+' : ''}${changePercent.toStringAsFixed(3)}%',
                            valueColor: color,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              if (prev != null) ...[
                Divider(color: AppColors.divider, height: 20.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Ngày trước (${_fullDateFormat.format(prev.date)})',
                        style: AppText.small),
                    Text('\$${_priceFormat.format(prev.price)}',
                        style: AppText.small
                            .copyWith(color: AppColors.textPrimary)),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _detailCell({
    required String label,
    required String value,
    required Color valueColor,
    bool large = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.small),
          SizedBox(height: 4.h),
          Text(
            value,
            style: large
                ? AppText.heading.copyWith(color: valueColor)
                : AppText.bodyBold.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }

  Widget _buildDayList() {
    return Obx(() {
      final data = controller.allData.reversed.toList();
      if (data.isEmpty) return const SizedBox();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Danh Sách Ngày', style: AppText.bodyBold),
          SizedBox(height: 10.h),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: data.length,
              separatorBuilder: (_, __) =>
                  Divider(color: AppColors.divider, height: 1),
              itemBuilder: (context, index) {
                final item = data[index];
                // prev in reversed list = next in original (earlier date)
                final originalIdx = data.length - 1 - index;
                final prevItem = originalIdx > 0
                    ? controller.allData[originalIdx - 1]
                    : null;
                final isPos = prevItem == null || item.price >= prevItem.price;
                final color = isPos ? AppColors.green : AppColors.red;
                final changeVal =
                    prevItem != null ? item.price - prevItem.price : 0.0;
                final isSelected =
                    controller.selectedIndex.value == originalIdx;

                return GestureDetector(
                  onTap: () => controller.selectIndex(originalIdx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    color: isSelected
                        ? AppColors.gold.withOpacity(0.08)
                        : Colors.transparent,
                    padding: EdgeInsets.symmetric(
                        horizontal: 16.w, vertical: 12.h),
                    child: Row(
                      children: [
                        Container(
                          width: 34.w,
                          height: 34.w,
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Icon(
                            isPos
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            color: color,
                            size: 16.sp,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_weekdayVi(item.date.weekday)}, ${_fullDateFormat.format(item.date)}',
                                style: AppText.body,
                              ),
                              if (prevItem != null)
                                Text(
                                  '${isPos ? '+' : ''}\$${_priceFormat.format(changeVal)}',
                                  style: AppText.small.copyWith(color: color),
                                ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('\$${_priceFormat.format(item.price)}',
                                style: AppText.bodyBold),
                            if (isSelected)
                              Container(
                                margin: EdgeInsets.only(top: 2.h),
                                padding: EdgeInsets.symmetric(
                                    horizontal: 6.w, vertical: 2.h),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                child: Text('Đang chọn',
                                    style: AppText.small.copyWith(
                                        color: AppColors.gold,
                                        fontSize: 10.sp)),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
