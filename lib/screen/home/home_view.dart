import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../model/gold_price_model.dart';
import '../../resource/app_colors.dart';
import '../../resource/app_text.dart';
import 'home_controller.dart';
import '../../route.dart';

class HomeView extends StatefulWidget {
  HomeView({super.key}) {
    if (!Get.isRegistered<HomeController>()) {
      Get.put(HomeController());
    }
  }

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final controller = Get.find<HomeController>();
  final _priceFormat = NumberFormat('#,##0.00', 'en_US');
  final _dateFormat = DateFormat('dd/MM');
  final _fullDateFormat = DateFormat('dd/MM/yyyy');

  String _weekdayVi(int weekday) {
    const days = ['Thứ 2', 'Thứ 3', 'Thứ 4', 'Thứ 5', 'Thứ 6', 'Thứ 7', 'CN'];
    return days[(weekday - 1).clamp(0, 6)];
  }

  @override
  void dispose() {
    Get.delete<HomeController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.historyData.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: controller.loadData,
            color: AppColors.gold,
            backgroundColor: AppColors.card,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8.h),
                        _buildPriceCard(),
                        SizedBox(height: 20.h),
                        _buildChartSection(),
                        SizedBox(height: 20.h),
                        _buildHistorySection(),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      backgroundColor: AppColors.background,
      automaticallyImplyLeading: false,
      floating: true,
      snap: true,
      elevation: 0,
      title: Row(
        children: [

          Text('Gold Tracker', style: AppText.heading),
        ],
      ),
      actions: [
        Obx(() => controller.isLoading.value
            ? Padding(
                padding: EdgeInsets.all(14.w),
                child: SizedBox(
                  width: 20.w,
                  height: 20.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.gold),
                  ),
                ),
              )
            : IconButton(
                icon: Icon(Icons.refresh_rounded,
                    color: AppColors.textSecondary, size: 22.sp),
                onPressed: controller.loadData,
              )),
      ],
    );
  }

  Widget _buildPriceCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.gold.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Obx(() {
        final isPos = controller.isPositive;
        final changeColor = isPos ? AppColors.green : AppColors.red;
        final changeIcon =
            isPos ? Icons.arrow_drop_up : Icons.arrow_drop_down;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Giá Vàng Quốc Tế', style: AppText.label),
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: changeColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(changeIcon, color: changeColor, size: 16.sp),
                      Text(
                        '${controller.changePercent.value.abs().toStringAsFixed(2)}%',
                        style: AppText.label.copyWith(color: changeColor),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${_priceFormat.format(controller.currentPrice.value)}',
                  style: AppText.priceHero,
                ),
                SizedBox(width: 8.w),
                Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: Text('/ oz', style: AppText.label),
                ),
              ],
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Icon(changeIcon, color: changeColor, size: 18.sp),
                Text(
                  '\$${_priceFormat.format(controller.change.value.abs())} so với hôm qua',
                  style: AppText.small.copyWith(color: changeColor),
                ),
              ],
            ),
            if (controller.lastUpdated.value.isNotEmpty) ...[
              SizedBox(height: 12.h),
              Divider(color: AppColors.divider, height: 1),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Icon(Icons.access_time,
                      size: 12.sp, color: AppColors.textSecondary),
                  SizedBox(width: 4.w),
                  Text('Cập nhật lúc ${controller.lastUpdated.value}',
                      style: AppText.small),
                  SizedBox(width: 8.w),
                  Text('• XAU/USD (GC=F)', style: AppText.small),
                ],
              ),
            ],
          ],
        );
      }),
    );
  }

  Widget _buildChartSection() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Biểu Đồ 30 Ngày', style: AppText.bodyBold),
              GestureDetector(
                onTap: () => Get.toNamed(AppPage.chartDetail.routeName),
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('1 tháng',
                          style: AppText.small.copyWith(color: AppColors.gold)),
                      SizedBox(width: 4.w),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 10.sp, color: AppColors.gold),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          Obx(() {
            final data = controller.chartData;
            if (data.length < 2) {
              return SizedBox(
                height: 180.h,
                child: Center(
                    child: Text('Chưa đủ dữ liệu', style: AppText.small)),
              );
            }
            return Column(
              children: [
                SizedBox(
                  height: 180.h,
                  child: _buildLineChart(data),
                ),
                if (controller.selectedDayIndex.value != null) ...[
                  SizedBox(height: 12.h),
                  _buildDayDetailCard(),
                ],
                if (controller.selectedDayIndex.value == null) ...[
                  SizedBox(height: 8.h),
                  Text(
                    'Chạm vào biểu đồ để xem chi tiết từng ngày',
                    style: AppText.small,
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDayDetailCard() {
    final day = controller.selectedDay;
    final prev = controller.selectedDayPrev;
    if (day == null) return const SizedBox();

    final changeVal = prev != null ? day.price - prev.price : 0.0;
    final changePercent = (prev != null && prev.price != 0)
        ? (changeVal / prev.price) * 100
        : 0.0;
    final isPos = changeVal >= 0;
    final changeColor = isPos ? AppColors.green : AppColors.red;

    return GestureDetector(
      onTap: controller.clearSelection,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.gold.withOpacity(0.4), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today_rounded,
                        size: 12.sp, color: AppColors.textSecondary),
                    SizedBox(width: 6.w),
                    Text(
                      '${_weekdayVi(day.date.weekday)}, ${_fullDateFormat.format(day.date)}',
                      style: AppText.label,
                    ),
                  ],
                ),
                Icon(Icons.close_rounded,
                    size: 14.sp, color: AppColors.textSecondary),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Giá đóng cửa', style: AppText.small),
                    SizedBox(height: 2.h),
                    Text(
                      '\$${_priceFormat.format(day.price)}',
                      style: AppText.heading.copyWith(color: AppColors.gold),
                    ),
                  ],
                ),
                if (prev != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Thay đổi', style: AppText.small),
                      SizedBox(height: 2.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 10.w, vertical: 4.h),
                        decoration: BoxDecoration(
                          color: changeColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${isPos ? '+' : ''}\$${_priceFormat.format(changeVal)}',
                              style: AppText.bodyBold.copyWith(
                                  color: changeColor, fontSize: 13.sp),
                            ),
                            Text(
                              '${isPos ? '+' : ''}${changePercent.toStringAsFixed(2)}%',
                              style: AppText.small.copyWith(color: changeColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (prev != null) ...[
              SizedBox(height: 8.h),
              Divider(color: AppColors.divider, height: 1),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Ngày trước: \$${_priceFormat.format(prev.price)}',
                      style: AppText.small),
                  Text(_fullDateFormat.format(prev.date),
                      style: AppText.small),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart(List<GoldPriceDayModel> data) {
    final prices = data.map((d) => d.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final padding = (maxPrice - minPrice) * 0.1;

    final spots = data.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.price);
    }).toList();

    return LineChart(
      LineChartData(
        minY: minPrice - padding,
        maxY: maxPrice + padding,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxPrice - minPrice) / 4,
          getDrawingHorizontalLine: (value) => FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 60.w,
              getTitlesWidget: (value, meta) {
                return Text(
                  '\$${(value / 1000).toStringAsFixed(1)}k',
                  style: AppText.small,
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22.h,
              interval: (data.length / 4).ceilToDouble(),
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) {
                  return const SizedBox();
                }
                return Text(
                  _dateFormat.format(data[idx].date),
                  style: AppText.small,
                );
              },
            ),
          ),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: false,
          touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
            if (event is FlTapUpEvent || event is FlPanUpdateEvent || event is FlLongPressStart || event is FlLongPressMoveUpdate) {
              final spots = response?.lineBarSpots;
              if (spots != null && spots.isNotEmpty) {
                controller.selectDay(spots[0].x.toInt());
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
                  spot.x.toInt() == (controller.selectedDayIndex.value ?? -1),
              getDotPainter: (spot, percent, bar, index) =>
                  FlDotCirclePainter(
                radius: 5,
                color: AppColors.gold,
                strokeWidth: 2,
                strokeColor: AppColors.background,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.gold.withOpacity(0.2),
                  AppColors.gold.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistorySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Lịch Sử Giá', style: AppText.bodyBold),
        SizedBox(height: 12.h),
        Obx(() {
          final history = controller.historyData.reversed.toList();
          if (history.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32.h),
                child: Text('Chưa có dữ liệu lịch sử', style: AppText.small),
              ),
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: history.length,
            separatorBuilder: (_, __) =>
                Divider(color: AppColors.divider, height: 1),
            itemBuilder: (context, index) {
              final item = history[index];
              final prev =
                  index < history.length - 1 ? history[index + 1] : null;
              final isPos = prev == null || item.price >= prev.price;
              final changeColor = isPos ? AppColors.green : AppColors.red;
              final changeVal =
                  prev != null ? item.price - prev.price : 0.0;

              return Container(
                color: AppColors.card,
                padding:
                    EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Row(
                  children: [
                    Container(
                      width: 36.w,
                      height: 36.w,
                      decoration: BoxDecoration(
                        color: changeColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        isPos
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        color: changeColor,
                        size: 18.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_fullDateFormat.format(item.date),
                              style: AppText.body),
                          if (prev != null) ...[
                            SizedBox(height: 2.h),
                            Text(
                              '${isPos ? '+' : ''}\$${_priceFormat.format(changeVal)}',
                              style: AppText.small.copyWith(color: changeColor),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      '\$${_priceFormat.format(item.price)}',
                      style: AppText.bodyBold,
                    ),
                  ],
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
