import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:project/helper/utils/generalImports.dart';
import 'package:project/models/sellerDashBoard.dart';
import 'package:project/provider/sellerStatusProvider.dart';

class HomeScreen extends StatefulWidget {
  final dynamic Function(int index) changeTab;

  const HomeScreen({Key? key, required this.changeTab}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late ScrollController scrollController = ScrollController();

  List lblOrderStatusDisplayNames = [];
  List lblOrderStatusUpdateNames = [];
  List lblSellerStatusDisplayNames = [];

  String startDate = "";
  String endDate = "";

  scrollListener() {
    // nextPageTrigger will have a value equivalent to 70% of the list size.
    var nextPageTrigger = scrollController.position.maxScrollExtent;

    // _scrollController fetches the next paginated data when the current position of the user on the screen has surpassed
    if (scrollController.position.pixels > nextPageTrigger) {
      if (mounted) {
        if (context.read<DeliveryBoyOrdersProvider>().hasMoreData &&
            context.read<DeliveryBoyOrdersProvider>().ordersState !=
                DeliveryBoyOrdersState.loadingMore) {
          callApi(reset: false);
        }
      }
    }
  }

  Future callApi({bool? reset, bool? silentLoading}) async {
    if (reset == true) {
      resetDate();
      context.read<DeliveryBoyOrdersProvider>().offset = 0;
      context.read<DeliveryBoyOrdersProvider>().deliveryBoyOrdersList.clear();
    }

    Map<String, String> params = {};
    params[ApiAndParams.status] =
        context.read<DeliveryBoyOrdersProvider>().selectedStatus.toString();
    if (isDateRangeValidate()) {
      params[ApiAndParams.startDeliveryDate] = startDate;
      params[ApiAndParams.endDeliveryDate] = endDate;
    }

    params[ApiAndParams.status] =
        context.read<DeliveryBoyOrdersProvider>().selectedStatus.toString();

    await context.read<DeliveryBoyOrdersProvider>().getDeliveryBoyOrders(
        params: params,
        context: context,
        silentLoading: silentLoading ?? false);
  }

  bool isDateRangeValidate() {
    return (startDate != getTranslatedValue(context, "start_date") &&
        endDate != getTranslatedValue(context, "end_date"));
  }

  resetDate() {
    startDate = getTranslatedValue(context, "start_date");
    endDate = getTranslatedValue(context, "end_date");
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration.zero, () async {
      scrollController.addListener(scrollListener);

      context.read<SettingsProvider>().getSettingsApiProvider({}, context).then(
        (value) {
          lblOrderStatusDisplayNames = [
            getTranslatedValue(context, "order_status_display_names_all"),
            getTranslatedValue(context, "order_status_display_names_awaiting"),
            getTranslatedValue(context, "order_status_display_names_received"),
            getTranslatedValue(context, "order_status_display_names_processed"),
            getTranslatedValue(context, "order_status_display_names_shipped"),
            getTranslatedValue(
                context, "order_status_display_names_out_for_delivery"),
            getTranslatedValue(context, "order_status_display_names_delivered"),
            getTranslatedValue(context, "order_status_display_names_cancelled"),
            getTranslatedValue(context, "order_status_display_names_returned"),
          ];

          lblOrderStatusUpdateNames = [
            getTranslatedValue(context, "order_status_display_names_awaiting"),
            getTranslatedValue(context, "order_status_display_names_received"),
            getTranslatedValue(context, "order_status_display_names_processed"),
            getTranslatedValue(context, "order_status_display_names_shipped"),
            getTranslatedValue(
                context, "order_status_display_names_out_for_delivery"),
            getTranslatedValue(context, "order_status_display_names_delivered"),
          ];

          lblSellerStatusDisplayNames = [
            getTranslatedValue(context, "seller_status_display_names_active"),
            getTranslatedValue(
                context, "seller_status_display_names_inactivate"),
          ];

          if (Constant.appMaintenanceMode != "1") {
            context
                .read<DashboardProvider>()
                .dashboardApiProvider({}, context).then((value) {
              if (!Constant.session.isSeller()) {
                callApi(reset: true);
              } else {
                context
                    .read<SellerStatusProvider>()
                    .getSellerStatusProvider(context: context);
              }
            });
          } else {
            Navigator.pushReplacementNamed(context, underMaintenanceScreen);
          }
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: getAppBar(
        context: context,
        centerTitle: false,
        title: CustomTextLabel(
          text: "Home",
          style: TextStyle(color: ColorsRes.mainTextColor),
        ),
        actions: [
          if (Constant.session.isSeller())
            Padding(
              padding: EdgeInsetsDirectional.only(end: 15),
              child: Consumer<SellerStatusProvider>(
                builder: (context, sellerStatusProvider, child) {
                  if (sellerStatusProvider.sellerState == SellerState.loading) {
                    return CustomShimmer(
                      width: context.width * 0.37,
                      height: 30,
                      borderRadius: 60,
                    );
                  } else {
                    return Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: ColorsRes.appColor,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          lblSellerStatusDisplayNames.length,
                          (index) {
                            return GestureDetector(
                              onTap: () {
                                if(index == context.read<SellerStatusProvider>().selectedIndex) {
                                  showMessage(
                                    context,
                                    getTranslatedValue(
                                      context,
                                      "seller_already_${index == 0 ? "active" : "inactive"}_message",
                                    ),
                                    MessageType.warning,
                                  );
                                }else{
                                  showDialog<String>(
                                    context: context,
                                    builder: (BuildContext buildContext) =>
                                        AlertDialog(
                                          backgroundColor:
                                          Theme.of(buildContext).cardColor,
                                          surfaceTintColor: Colors.transparent,
                                          title: CustomTextLabel(
                                            jsonKey: "are_you_sure",
                                            softWrap: true,
                                          ),
                                          content: CustomTextLabel(
                                            jsonKey: index == 0
                                                ? "you_want_to_active_your_account"
                                                : "you_want_to_inactive_your_account",
                                            softWrap: true,
                                          ),
                                          actions: <Widget>[
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(buildContext),
                                              child: CustomTextLabel(
                                                jsonKey: "cancel",
                                                softWrap: true,
                                                style: TextStyle(
                                                    color:
                                                    ColorsRes.subTitleTextColor),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.pop(buildContext);
                                                context
                                                    .read<SellerStatusProvider>()
                                                    .updateSellerStatusProvider(
                                                  context: context,
                                                  params: {
                                                    ApiAndParams.status:
                                                    index == 0 ? "1" : "3"
                                                  },
                                                );
                                              },
                                              child: CustomTextLabel(
                                                jsonKey: "ok",
                                                softWrap: true,
                                                style: TextStyle(
                                                    color: ColorsRes.appColor),
                                              ),
                                            ),
                                          ],
                                        ),
                                  );
                                }
                              },
                              child: Container(
                                alignment: Alignment.center,
                                height: 30,
                                padding: EdgeInsetsDirectional.only(
                                    start: index == 0 ? 10 : 7,
                                    end: index == 0 ? 7 : 10,
                                    top: 5,
                                    bottom: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(30),
                                  color: context
                                              .read<SellerStatusProvider>()
                                              .selectedIndex ==
                                          index
                                      ? ColorsRes.appColor
                                      : Colors.transparent,
                                ),
                                child: CustomTextLabel(
                                  text: lblSellerStatusDisplayNames[index],
                                  style: TextStyle(
                                    color: context
                                                .read<SellerStatusProvider>()
                                                .selectedIndex ==
                                            index
                                        ? ColorsRes.appColorWhite
                                        : ColorsRes.appColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  }
                },
              ),
            ),
        ],
      ),
      body: Consumer<DashboardProvider>(
        builder: (context, dashboardProvider, _) {
          if (Constant.session.isSeller()) {
            List<CategoryProductCount> categoryProductCounts = [];
            try {
              categoryProductCounts = dashboardProvider
                      .sellerDashBoard.data?.categoryProductCount ??
                  [];
            } catch (_) {}
            return dashboardProvider.dashboardState == DashboardState.loaded
                ? setRefreshIndicator(
                    refreshCallback: () async {
                      context
                          .read<SellerStatusProvider>()
                          .getSellerStatusProvider(context: context);

                      context
                          .read<DashboardProvider>()
                          .dashboardApiProvider({}, context).then((value) {
                        if (!Constant.session.isSeller()) {
                          callApi(reset: true);
                        } else {
                          context
                              .read<SellerStatusProvider>()
                              .getSellerStatusProvider(context: context);
                        }
                      });
                    },
                    child: ListView(
                      children: [
                        GridView.count(
                          childAspectRatio: 1,
                          shrinkWrap: true,
                          scrollDirection: Axis.vertical,
                          crossAxisCount: 2,
                          physics: NeverScrollableScrollPhysics(),
                          padding: EdgeInsetsDirectional.all(10),
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          children: [
                            getStatisticsContainer(
                              context: context,
                              bgColor: ColorsRes.sellerStatisticsColors[0],
                              svgIconName: "orders",
                              title: getTranslatedValue(context, "orders"),
                              itemCount: dashboardProvider
                                      .sellerDashBoard.data?.sellerOrderCount
                                      .toString() ??
                                  "0",
                              voidCallback: () {
                                widget.changeTab(1);
                              },
                            ),
                            getStatisticsContainer(
                              context: context,
                              bgColor: ColorsRes.sellerStatisticsColors[1],
                              svgIconName: "products",
                              title: getTranslatedValue(context, "products"),
                              itemCount: dashboardProvider
                                      .sellerDashBoard.data?.productCount
                                      .toString() ??
                                  "0",
                              voidCallback: () {
                                widget.changeTab(2);
                              },
                            ),
                            getStatisticsContainer(
                              svgIconName: "sold_out_products",
                              bgColor: ColorsRes.sellerStatisticsColors[2],
                              context: context,
                              title: getTranslatedValue(
                                  context, "sold_out_products"),
                              itemCount: dashboardProvider
                                      .sellerDashBoard.data?.soldOutCount
                                      .toString() ??
                                  "0",
                              voidCallback: () {
                                Navigator.pushNamed(
                                  context,
                                  productListScreen,
                                  arguments: 2,
                                );
                              },
                            ),
                            getStatisticsContainer(
                              svgIconName: "low_stock_products",
                              bgColor: ColorsRes.sellerStatisticsColors[3],
                              context: context,
                              title: getTranslatedValue(
                                  context, "low_stock_products"),
                              itemCount: dashboardProvider
                                      .sellerDashBoard.data?.lowStockCount
                                      .toString() ??
                                  "0",
                              voidCallback: () {
                                Navigator.pushNamed(
                                  context,
                                  productListScreen,
                                  arguments: 1,
                                );
                              },
                            ),
                          ],
                        ),
                        Container(
                          height: MediaQuery.sizeOf(context).height * 0.5,
                          padding: EdgeInsets.symmetric(
                              vertical: 10, horizontal: 10),
                          margin: EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: WeeklySalesBarChart(
                              weeklySales: dashboardProvider
                                      .sellerDashBoard.data?.weeklySales ??
                                  [],
                              maxSaleLimit: dashboardProvider.maxSaleLimit),
                        ),
                        if (categoryProductCounts.length > 0)
                          Container(
                            height: MediaQuery.sizeOf(context).height * 0.30,
                            width: MediaQuery.sizeOf(context).width,
                            padding: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            margin: EdgeInsets.symmetric(
                                vertical: 10, horizontal: 10),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: CategoryPieChart(
                              categoryProductCounts: categoryProductCounts,
                            ),
                          ),
                      ],
                    ),
                  )
                : ListView(
                    children: [
                      GridView.count(
                        childAspectRatio: 1,
                        shrinkWrap: true,
                        scrollDirection: Axis.vertical,
                        crossAxisCount: 2,
                        physics: NeverScrollableScrollPhysics(),
                        padding: EdgeInsetsDirectional.all(10),
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        children: [
                          CustomShimmer(
                              width: double.maxFinite,
                              borderRadius: 10,
                              height: 150),
                          CustomShimmer(
                              width: double.maxFinite,
                              borderRadius: 10,
                              height: 150),
                          CustomShimmer(
                              width: double.maxFinite,
                              borderRadius: 10,
                              height: 150),
                          CustomShimmer(
                              width: double.maxFinite,
                              borderRadius: 10,
                              height: 150),
                        ],
                      ),
                      CustomShimmer(
                        width: double.maxFinite,
                        borderRadius: 10,
                        height: 300,
                        margin: EdgeInsetsDirectional.only(
                          start: 10,
                          end: 10,
                        ),
                      ),
                      CustomShimmer(
                        width: double.maxFinite,
                        borderRadius: 10,
                        height: 150,
                        margin: EdgeInsetsDirectional.all(10),
                      ),
                    ],
                  );
          } else if (dashboardProvider.dashboardState ==
              DashboardState.loaded) {
            return setRefreshIndicator(
              refreshCallback: () async {
                context
                    .read<DashboardProvider>()
                    .dashboardApiProvider({}, context).then((value) {
                  if (!Constant.session.isSeller()) {
                    callApi(reset: true);
                  } else {
                    context
                        .read<SellerStatusProvider>()
                        .getSellerStatusProvider(context: context);
                  }
                });
              },
              child: SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  children: [
                    GridView.count(
                      childAspectRatio: 1,
                      shrinkWrap: true,
                      scrollDirection: Axis.vertical,
                      crossAxisCount: 2,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsetsDirectional.all(10),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      children: [
                        getStatisticsContainer(
                          context: context,
                          bgColor: ColorsRes.sellerStatisticsColors[0],
                          svgIconName: "orders",
                          title: getTranslatedValue(context, "orders"),
                          itemCount: dashboardProvider
                                  .deliveryBashBoard.data?.orderCount
                                  .toString() ??
                              "0",
                          voidCallback: () {
                            scrollController.animateTo(
                                scrollController.offset +
                                    (MediaQuery.of(context).size.width * .5),
                                duration: Duration(milliseconds: 600),
                                curve: Curves.easeIn);
                          },
                        ),
                        getStatisticsContainer(
                          context: context,
                          svgIconName: "balance",
                          bgColor: ColorsRes.sellerStatisticsColors[1],
                          title: getTranslatedValue(context, "balance"),
                          itemCount: dashboardProvider
                                  .deliveryBashBoard.data?.balance
                                  .toString() ??
                              "0",
                          voidCallback: () {
                            Navigator.pushNamed(
                                context, withdrawalRequestsListScreen);
                          },
                        ),
                      ],
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(
                            lblOrderStatusDisplayNames.length, (statusIndex) {
                          return GestureDetector(
                            onTap: () async {
                              if (mounted) {
                                await context
                                    .read<DeliveryBoyOrdersProvider>()
                                    .changeDeliveryBoyOrderSelectedStatus(
                                        statusIndex)
                                    .then((value) async {
                                  if (value) {
                                    callApi();
                                  }
                                });
                              }
                            },
                            child: getOrderStatusContainer(
                                isActive: context
                                        .watch<DeliveryBoyOrdersProvider>()
                                        .selectedStatus ==
                                    statusIndex,
                                svgIconName:
                                    Constant.orderStatusIcons[statusIndex],
                                context: context,
                                title: lblOrderStatusDisplayNames[statusIndex]
                                    .toString()),
                          );
                        }),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: 10,
                        end: 10,
                      ),
                      child: Container(
                        padding: EdgeInsetsDirectional.all(
                            (!isDateRangeValidate()) ? 12 : 14),
                        decoration: BoxDecoration(
                          border:
                              Border.all(color: ColorsRes.subTitleTextColor),
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: CustomTextLabel(
                                text:
                                    "$startDate\t\t${getTranslatedValue(context, "to")}\t\t$endDate",
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            getSizedBox(width: 10),
                            if (!isDateRangeValidate())
                              GestureDetector(
                                onTap: () {
                                  showDateRangePicker(
                                    context: context,
                                    firstDate: DateTime(
                                        DateTime.now().year - 100, 1, 1),
                                    lastDate: DateTime.now(),
                                    currentDate: DateTime.now(),
                                    keyboardType: TextInputType.datetime,
                                    builder: (context, child) {
                                      return Theme(
                                        data: Constant.session.getBoolData(
                                                SessionManager.isDarkTheme)
                                            ? ThemeData.dark().copyWith(
                                                colorScheme: ColorScheme.dark(
                                                  primary: ColorsRes.appColor,
                                                  onPrimary:
                                                      ColorsRes.mainTextColor,
                                                  surface: Theme.of(context)
                                                      .cardColor,
                                                  inverseSurface: ColorsRes
                                                      .subTitleTextColor,
                                                  onSurface:
                                                      ColorsRes.mainTextColor,
                                                  secondary: ColorsRes.appColor,
                                                ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                                dialogBackgroundColor:
                                                    Theme.of(context).cardColor,
                                              )
                                            : ThemeData.light().copyWith(
                                                colorScheme: ColorScheme.dark(
                                                  primary: ColorsRes.appColor,
                                                  onPrimary:
                                                      ColorsRes.mainTextColor,
                                                  surface: Theme.of(context)
                                                      .cardColor,
                                                  onSurface:
                                                      ColorsRes.mainTextColor,
                                                  inverseSurface: ColorsRes
                                                      .subTitleTextColor,
                                                  secondary: ColorsRes.appColor,
                                                ),
                                                visualDensity:
                                                    VisualDensity.compact,
                                                dialogBackgroundColor:
                                                    Theme.of(context).cardColor,
                                              ),
                                        child: child!,
                                      );
                                    },
                                  ).then(
                                    (value) {
                                      if (value != null) {
                                        startDate = value.start
                                            .toString()
                                            .split(" ")[0];
                                        endDate =
                                            value.end.toString().split(" ")[0];

                                        context
                                            .read<DeliveryBoyOrdersProvider>()
                                            .offset = 0;
                                        context
                                            .read<DeliveryBoyOrdersProvider>()
                                            .deliveryBoyOrdersList
                                            .clear();

                                        setState(() {});
                                        callApi();
                                      }
                                    },
                                  );
                                },
                                child: Icon(
                                  Icons.calendar_month_rounded,
                                  color: ColorsRes.mainTextColor,
                                ),
                              ),
                            if (isDateRangeValidate())
                              GestureDetector(
                                onTap: () {
                                  callApi(reset: true);
                                  setState(() {});
                                },
                                child: CustomTextLabel(
                                  jsonKey: "clear",
                                  style: TextStyle(
                                    color: ColorsRes.appColorRed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    getSizedBox(height: 10),
                    Consumer<DeliveryBoyOrdersProvider>(
                      builder: (context, DeliveryBoyOrdersProvider, child) {
                        if (DeliveryBoyOrdersProvider.ordersState ==
                                DeliveryBoyOrdersState.loaded ||
                            DeliveryBoyOrdersProvider.ordersState ==
                                DeliveryBoyOrdersState.loadingMore ||
                            DeliveryBoyOrdersProvider.ordersState ==
                                DeliveryBoyOrdersState.silentLoading) {
                          return ListView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemCount: DeliveryBoyOrdersProvider
                                  .deliveryBoyOrdersList.length,
                              itemBuilder: (context, index) {
                                if (index ==
                                    DeliveryBoyOrdersProvider
                                            .deliveryBoyOrdersList.length -
                                        1) {
                                  if (DeliveryBoyOrdersProvider.ordersState ==
                                      DeliveryBoyOrdersState.loadingMore) {
                                    return _buildOrderContainerShimmer();
                                  }
                                }
                                return _buildOrderContainer(
                                    DeliveryBoyOrdersProvider
                                        .deliveryBoyOrdersList[index],
                                    index.toString());
                              });
                        } else if (DeliveryBoyOrdersProvider.ordersState ==
                                DeliveryBoyOrdersState.loaded ||
                            DeliveryBoyOrdersProvider.ordersState ==
                                DeliveryBoyOrdersState.loading) {
                          return Column(
                            children: List.generate(
                              20,
                              (index) => _buildOrderContainerShimmer(),
                            ),
                          );
                        } else if (DeliveryBoyOrdersProvider.ordersState ==
                            DeliveryBoyOrdersState.empty) {
                          return Container(
                            width: context.width,
                            child: DefaultBlankItemMessageScreen(
                              image: "no_order_icon",
                              title: "empty_orders_message",
                              description: "empty_orders_description",
                              buttonTitle: "refresh",
                              callback: () async {
                                return callApi();
                              },
                            ),
                          );
                        } else {
                          return Container(
                            width: context.width,
                            child: DefaultBlankItemMessageScreen(
                              image: "something_went_wrong",
                              title: "something_went_wrong_message_title",
                              description:
                                  "something_went_wrong_message_description",
                              buttonTitle: "try_again",
                              callback: () async {
                                return callApi(reset: true);
                              },
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          } else {
            return ListView(
              children: [
                GridView.count(
                  childAspectRatio: 1,
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  crossAxisCount: 2,
                  physics: NeverScrollableScrollPhysics(),
                  padding: EdgeInsetsDirectional.all(10),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  children: [
                    CustomShimmer(
                        width: double.maxFinite, borderRadius: 10, height: 150),
                    CustomShimmer(
                        width: double.maxFinite, borderRadius: 10, height: 150),
                    CustomShimmer(
                        width: double.maxFinite, borderRadius: 10, height: 150),
                    CustomShimmer(
                        width: double.maxFinite, borderRadius: 10, height: 150),
                  ],
                ),
                CustomShimmer(
                  width: double.maxFinite,
                  borderRadius: 10,
                  height: 300,
                  margin: EdgeInsetsDirectional.only(
                    start: 10,
                    end: 10,
                  ),
                ),
                CustomShimmer(
                  width: double.maxFinite,
                  borderRadius: 10,
                  height: 150,
                  margin: EdgeInsetsDirectional.all(10),
                ),
              ],
            );
          }
        },
      ),
    );
  }

  Widget _buildOrderContainer(DeliveryBoyOrdersListItem order, String index) {
    lblOrderStatusDisplayNames = [
      getTranslatedValue(context, "order_status_display_names_all"),
      getTranslatedValue(context, "order_status_display_names_awaiting"),
      getTranslatedValue(context, "order_status_display_names_received"),
      getTranslatedValue(context, "order_status_display_names_processed"),
      getTranslatedValue(context, "order_status_display_names_shipped"),
      getTranslatedValue(
          context, "order_status_display_names_out_for_delivery"),
      getTranslatedValue(context, "order_status_display_names_delivered"),
      getTranslatedValue(context, "order_status_display_names_cancelled"),
      getTranslatedValue(context, "order_status_display_names_returned"),
    ];
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          orderDetail,
          arguments: order.orderId.toString(),
        ).then(
          (value) => callApi(reset: true, silentLoading: true),
        );
      },
      child: Container(
        padding: EdgeInsets.all(Constant.paddingOrMargin10),
        margin: EdgeInsetsDirectional.only(
            start: Constant.paddingOrMargin10,
            bottom: Constant.paddingOrMargin10,
            end: Constant.paddingOrMargin10),
        decoration: DesignConfig.boxDecoration(
          Theme.of(context).cardColor,
          10,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: CustomTextLabel(
                    text: "ID #${order.id}",
                    softWrap: true,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: ColorsRes.mainTextColor,
                    ),
                  ),
                ),
                getSizedBox(width: 10),
                CustomTextLabel(
                  text: getCurrencyFormat(
                    double.parse(
                      order.finalTotal.toString(),
                    ),
                  ),
                  style: TextStyle(
                      fontWeight: FontWeight.w700, color: ColorsRes.appColor),
                  softWrap: true,
                ),
                if (order.orderNote.toString().isNotEmpty)
                  getSizedBox(width: 10),
                if (order.orderNote.toString().isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      showDialog<String>(
                        context: context,
                        builder: (BuildContext buildContext) => AlertDialog(
                          backgroundColor: Colors.yellow.shade200,
                          surfaceTintColor: Colors.transparent,
                          title: CustomTextLabel(
                            jsonKey: "order_note",
                            softWrap: true,
                            style: TextStyle(
                              color: ColorsRes.lightThemeTextColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          content: CustomTextLabel(
                            text: order.orderNote.toString(),
                            softWrap: true,
                            style: TextStyle(
                              color: ColorsRes.lightThemeTextColor,
                            ),
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () {
                                Navigator.pop(buildContext);
                              },
                              child: CustomTextLabel(
                                jsonKey: "got_it",
                                softWrap: true,
                                style: TextStyle(
                                  color: ColorsRes.appColorRed,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    child: defaultImg(
                        image: "ic_order_note",
                        width: 20,
                        height: 20,
                        iconColor: ColorsRes.appColorRed),
                  ),
              ],
            ),
            getSizedBox(
              height: 7,
            ),
            Divider(height: 1, color: ColorsRes.grey, thickness: 0),
            getSizedBox(
              height: 7,
            ),
            CustomTextLabel(
              jsonKey: "payment_method",
              style: TextStyle(fontSize: 14, color: ColorsRes.grey),
              softWrap: true,
            ),
            getSizedBox(height: 2),
            CustomTextLabel(
              text: "${order.paymentMethod}",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: ColorsRes.mainTextColor,
              ),
              softWrap: true,
            ),
            getSizedBox(height: 10),
            CustomTextLabel(
              jsonKey: "delivery_time",
              style: TextStyle(fontSize: 14, color: ColorsRes.grey),
              softWrap: true,
            ),
            getSizedBox(height: 2),
            CustomTextLabel(
              text: "${order.deliveryTime ?? ""}",
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: ColorsRes.mainTextColor,
              ),
              softWrap: true,
            ),
            getSizedBox(
              height: 10,
            ),
            Divider(height: 1, color: ColorsRes.grey, thickness: 0),
            getSizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet<void>(
                        backgroundColor: Theme.of(context).cardColor,
                        context: context,
                        isScrollControlled: true,
                        shape: DesignConfig.setRoundedBorderSpecific(20,
                            istop: true),
                        builder: (BuildContext context) {
                          return ChangeNotifierProvider(
                              create: (context) => OrderUpdateStatusProvider(),
                              builder: (context, value) {
                                return Consumer<OrderUpdateStatusProvider>(
                                  builder: (context, DeliveryBoyOrdersProvider,
                                      child) {
                                    if (context
                                            .read<OrderUpdateStatusProvider>()
                                            .ordersStatusState ==
                                        OrderUpdateStatusState.initial) {
                                      context
                                          .read<OrderUpdateStatusProvider>()
                                          .setSelectedStatus(
                                            (int.parse(order.activeStatus
                                                        .toString()) -
                                                    1)
                                                .toString(),
                                          );
                                      context
                                          .read<OrderUpdateStatusProvider>()
                                          .getOrdersStatuses(context: context);
                                    }

                                    return Container(
                                      padding: EdgeInsetsDirectional.only(
                                        start: Constant.paddingOrMargin15,
                                        end: Constant.paddingOrMargin15,
                                        top: Constant.paddingOrMargin15,
                                        bottom: Constant.paddingOrMargin15,
                                      ),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Center(
                                            child: CustomTextLabel(
                                              jsonKey: "update_order_status",
                                              softWrap: true,
                                              textAlign: TextAlign.center,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium!
                                                  .merge(
                                                    TextStyle(
                                                      letterSpacing: 0.5,
                                                      color: ColorsRes
                                                          .mainTextColor,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                          getSizedBox(
                                            height: 10,
                                          ),
                                          if (DeliveryBoyOrdersProvider
                                                      .ordersStatusState ==
                                                  OrderUpdateStatusState
                                                      .loaded ||
                                              DeliveryBoyOrdersProvider
                                                      .ordersStatusState ==
                                                  OrderUpdateStatusState
                                                      .updating)
                                            Column(
                                              children: List.generate(
                                                  DeliveryBoyOrdersProvider
                                                          .orderStatusesList
                                                          .length -
                                                      2, (index) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    DeliveryBoyOrdersProvider
                                                        .setSelectedStatus(
                                                            index.toString());
                                                  },
                                                  child: Container(
                                                    child: Row(
                                                      children: [
                                                        Expanded(
                                                          child: Padding(
                                                            padding: EdgeInsetsDirectional.only(
                                                                start: Constant
                                                                    .paddingOrMargin10),
                                                            child:
                                                                CustomTextLabel(
                                                              jsonKey:
                                                                  lblOrderStatusUpdateNames[
                                                                      index],
                                                            ),
                                                          ),
                                                        ),
                                                        Radio(
                                                          activeColor: ColorsRes
                                                              .appColor,
                                                          value: DeliveryBoyOrdersProvider
                                                              .selectedOrderStatus,
                                                          groupValue: context
                                                              .watch<
                                                                  OrderUpdateStatusProvider>()
                                                              .orderStatusesList[
                                                                  index]
                                                              .id,
                                                          onChanged: (value) {
                                                            DeliveryBoyOrdersProvider
                                                                .setSelectedStatus(
                                                                    index
                                                                        .toString());
                                                          },
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ),
                                          getSizedBox(
                                            height: 10,
                                          ),
                                          if (DeliveryBoyOrdersProvider
                                                  .ordersStatusState ==
                                              OrderUpdateStatusState.loading)
                                            Column(
                                              children:
                                                  List.generate(8, (index) {
                                                return CustomShimmer(
                                                  height: 26,
                                                  width: double.maxFinite,
                                                  margin:
                                                      EdgeInsetsDirectional.all(
                                                          10),
                                                );
                                              }),
                                            ),
                                          if (DeliveryBoyOrdersProvider
                                                      .ordersStatusState ==
                                                  OrderUpdateStatusState
                                                      .loaded ||
                                              DeliveryBoyOrdersProvider
                                                      .ordersStatusState ==
                                                  OrderUpdateStatusState
                                                      .updating)
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: Constant
                                                      .paddingOrMargin10),
                                              child: gradientBtnWidget(
                                                context,
                                                10,
                                                callback: () {
                                                  Map<String, String> params =
                                                      {};
                                                  if (DeliveryBoyOrdersProvider
                                                          .selectedOrderStatus
                                                          .toString() ==
                                                      "6") {
                                                    TextEditingController
                                                        editTextController =
                                                        TextEditingController();

                                                    showDialog(
                                                      context: context,
                                                      builder: (BuildContext
                                                          context) {
                                                        return StatefulBuilder(
                                                          builder: (BuildContext
                                                                  context,
                                                              StateSetter
                                                                  setState) {
                                                            return AlertDialog(
                                                              backgroundColor:
                                                                  Theme.of(
                                                                          context)
                                                                      .cardColor,
                                                              content: Column(
                                                                mainAxisSize:
                                                                    MainAxisSize
                                                                        .min,
                                                                children: [
                                                                  const CustomTextLabel(
                                                                    jsonKey:
                                                                        'customer_will_share_the_otp_for_delivered_the_order',
                                                                    softWrap:
                                                                        true,
                                                                  ),
                                                                  const SizedBox(
                                                                      height:
                                                                          10),
                                                                  TextField(
                                                                    controller:
                                                                        editTextController,
                                                                    keyboardType:
                                                                        TextInputType
                                                                            .number,
                                                                    style: TextStyle(
                                                                        color: ColorsRes
                                                                            .mainTextColor),
                                                                    inputFormatters: [
                                                                      FilteringTextInputFormatter
                                                                          .digitsOnly,
                                                                      // Allow digits only
                                                                      LengthLimitingTextInputFormatter(
                                                                          6),
                                                                      // Limit to 6 digits
                                                                    ],
                                                                    decoration:
                                                                        const InputDecoration(
                                                                      hintText:
                                                                          'Enter 6-digit OTP',
                                                                      hintStyle:
                                                                          TextStyle(
                                                                              color: Colors.grey),
                                                                      counterText:
                                                                          '',
                                                                    ),
                                                                    onChanged:
                                                                        (value) {
                                                                      // Update the dialog state when the input changes
                                                                      setState(
                                                                          () {});
                                                                    },
                                                                  ),
                                                                ],
                                                              ),
                                                              actions: [
                                                                TextButton(
                                                                  onPressed:
                                                                      () {
                                                                    Navigator.of(
                                                                            context)
                                                                        .pop();
                                                                  },
                                                                  child: const Text(
                                                                      'Cancel'),
                                                                ),
                                                                ElevatedButton(
                                                                  onPressed:
                                                                      editTextController.text.length ==
                                                                              6
                                                                          ? () {
                                                                              if (editTextController.text == order.otp.toString()) {
                                                                                params[ApiAndParams.orderId] = order.id.toString();
                                                                                params[ApiAndParams.statusId] = DeliveryBoyOrdersProvider.selectedOrderStatus.toString();
                                                                                DeliveryBoyOrdersProvider.updateOrdersStatus(
                                                                                  params: params,
                                                                                  context: context,
                                                                                ).then(
                                                                                  (value) {
                                                                                    Navigator.pop(context, value);
                                                                                    callApi(reset: true, silentLoading: true);
                                                                                  },
                                                                                );
                                                                              } else {
                                                                                showMessage(
                                                                                  context,
                                                                                  getTranslatedValue(context, "invalid_otp"),
                                                                                  MessageType.warning,
                                                                                );
                                                                              }
                                                                            }
                                                                          : null,
                                                                  child: const Text(
                                                                      'Submit'),
                                                                ),
                                                              ],
                                                            );
                                                          },
                                                        );
                                                      },
                                                    ).then(
                                                      (value) => Navigator.pop(
                                                          context, value),
                                                    );
                                                  } else {
                                                    params[ApiAndParams
                                                            .orderId] =
                                                        order.orderId
                                                            .toString();
                                                    params[ApiAndParams
                                                            .statusId] =
                                                        DeliveryBoyOrdersProvider
                                                            .selectedOrderStatus
                                                            .toString();
                                                    DeliveryBoyOrdersProvider
                                                        .updateOrdersStatus(
                                                      params: params,
                                                      context: context,
                                                    ).then(
                                                      (value) => Navigator.pop(
                                                          context, value),
                                                    );
                                                  }
                                                },
                                                otherWidgets: Container(
                                                  child: (DeliveryBoyOrdersProvider
                                                              .ordersStatusState ==
                                                          OrderUpdateStatusState
                                                              .loaded)
                                                      ? CustomTextLabel(
                                                          jsonKey:
                                                              "update_order_status",
                                                          softWrap: true,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .titleMedium!
                                                                  .merge(
                                                                    TextStyle(
                                                                      color: Colors
                                                                          .white,
                                                                      letterSpacing:
                                                                          0.5,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                    ),
                                                                  ),
                                                        )
                                                      : CircularProgressIndicator(
                                                          color: ColorsRes
                                                              .appColorWhite),
                                                ),
                                              ),
                                            ),
                                          if (DeliveryBoyOrdersProvider
                                                  .ordersStatusState ==
                                              OrderUpdateStatusState.loading)
                                            Padding(
                                              padding:
                                                  EdgeInsetsDirectional.only(
                                                top: Constant.paddingOrMargin10,
                                                start:
                                                    Constant.paddingOrMargin10,
                                                end: Constant.paddingOrMargin10,
                                              ),
                                              child: CustomShimmer(
                                                height: 55,
                                                width: double.maxFinite,
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              });
                        },
                      ).then((value) async {
                        if (!Constant.session.isSeller()) {
                          callApi(reset: true);
                        }
                      });
                    },
                    child: Container(
                      alignment: AlignmentDirectional.centerStart,
                      padding:
                          EdgeInsetsDirectional.all(Constant.paddingOrMargin5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: ColorsRes.appColor, width: 1),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CustomTextLabel(
                                  jsonKey: "status",
                                  style: TextStyle(
                                      fontSize: 14, color: ColorsRes.grey),
                                  softWrap: true,
                                ),
                                getSizedBox(height: 2),
                                CustomTextLabel(
                                  text: lblOrderStatusDisplayNames[
                                          int.parse(order.activeStatus ?? "0")]
                                      .toString(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: ColorsRes.mainTextColor,
                                  ),
                                  softWrap: true,
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.arrow_drop_down)
                        ],
                      ),
                    ),
                  ),
                ),
                if (order.activeStatus.toString() == "5")
                  getSizedBox(width: 10),
                if (order.activeStatus.toString() == "5")
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          orderTrackerScreen,
                          arguments: [
                            order.latitude?.toDouble,
                            order.longitude?.toDouble,
                            order.address.toString(),
                            order.id.toString(),
                            order.userName.toString(),
                            order.userMobile.toString(),
                          ],
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: ColorsRes.appColor,
                        ),
                        height: 55,
                        alignment: Alignment.center,
                        child: CustomTextLabel(
                          jsonKey: "start_tracking",
                          style: TextStyle(
                            color: ColorsRes.mainTextColor,
                          ),
                        ),
                      ),
                    ),
                  )
              ],
            )
          ],
        ),
      ),
    );
  }

  _buildOrderContainerShimmer() {
    return CustomShimmer(
      width: MediaQuery.sizeOf(context).width,
      height: MediaQuery.sizeOf(context).height * 0.25,
      borderRadius: 10,
      margin: EdgeInsetsDirectional.only(
          start: Constant.paddingOrMargin10,
          end: Constant.paddingOrMargin10,
          bottom: Constant.paddingOrMargin10),
    );
  }
}
