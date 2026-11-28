# Froots · Flutter 生鲜商店

基于 Pixso「UI KIT Desktop - Froots XD」的 Flutter 生鲜购物演示。原稿包含 4 种落地页、2 种主视觉、3 种商品页，以及详情、购物车、结账、登录和弹层状态，共 21 张页面画板。默认进入商品畅销首页。桌面页脚和手机侧栏的 **Design layouts** 可以打开各套布局。

## 主要界面

下列图片来自现有 Android 11 模拟器中运行的 Flutter 应用。宽屏的全部 21 张画板及补充界面见[完整截图与 Pixso 画板索引](docs/SCREENS.md)。

| 首页 | 商品列表 | 商品详情 |
| --- | --- | --- |
| <img src="docs/screenshots/android-home.png" width="220" alt="Froots Android 首页，包含搜索和畅销商品"> | <img src="docs/screenshots/android-shop.png" width="220" alt="Froots Android 商品列表，包含筛选与商品卡片"> | <img src="docs/screenshots/android-product.png" width="220" alt="Froots Android 商品详情弹层"> |

| 购物车 | 配送信息 | 测试支付 |
| --- | --- | --- |
| <img src="docs/screenshots/android-cart.png" width="220" alt="Froots Android 购物车，包含商品和结算摘要"> | <img src="docs/screenshots/android-shipping.png" width="220" alt="Froots Android 配送信息表单"> | <img src="docs/screenshots/android-payment.png" width="220" alt="Froots Android 测试支付表单"> |

## 运行

已使用 Flutter **3.47.7**、Dart **3.13.5** 开发。项目包含 Android 和 Web 工程，无额外运行时包，照片、插画、标志及字体随项目打包。

可直接安装 [Froots Android 演示包](dist/froots.apk)。该包包含 ARM64 和 x64，使用调试签名，已在 x64 模拟器验证。

```sh
flutter pub get
flutter devices
flutter run -d emulator-5554
flutter run -d chrome
```

换用其他设备时，将 `emulator-5554` 替换为 `flutter devices` 显示的 ID。

1. 从 **Shop** 搜索、按分类或价格筛选，也可切换网格与列表。打开详情后可切换图片、调整数量和收藏商品。
2. 将商品加入购物车，可以修改数量、清空购物车，或用 `FROOTS10` 体验九折优惠。
3. 配送步骤填写姓名、地址、城市和五位邮编，例如 `10020`。继续后选择 **Use test card**，填写账单邮编并确认演示订单。
4. 登录可用任意有效格式邮箱和至少六位的密码。注册再填写姓名，联系表单会校验名称、邮箱和消息。

账户、购物车、收藏、偏好、配送和优惠为内存演示状态，重启后重置。演示汇率与税费为固定值。语言选项展示偏好设置，界面文案为英语。支付、订阅、联系表单和账户功能均在本地演示，无后端或第三方服务调用。

## 项目结构与架构

```text
GroceryStore_zip/
├─ lib/
│  ├─ main.dart                  # Flutter 入口
│  ├─ app.dart                   # 应用主题、命名路由和状态初始化
│  ├─ core/
│  │  ├─ store.dart              # 商品数据、购物车、收藏、账户和配送状态
│  │  ├─ frame.dart              # 导航栏、页脚及可滚动的页面布局
│  │  └─ ui.dart                 # 色板、排版、图片、按钮、搜索及数量控件
│  └─ features/
│     ├─ discovery.dart          # 落地页、主视觉、分类、促销和订阅区块
│     ├─ commerce.dart           # 商品列表、详情、购物车预览和收藏
│     ├─ product_widgets.dart    # 共享商品卡、商品网格和加购操作
│     ├─ checkout.dart           # 购物车、配送、测试支付和订单摘要
│     └─ support.dart            # 登录与注册、联系、菜单、偏好与画板入口
├─ assets/
│  ├─ pixso/                     # MCP 从独立设计节点导出的图片素材
│  └─ fonts/                     # Josefin Sans、Roboto 和 OFL 许可
├─ android/                      # Android 工程与应用图标
├─ web/                          # Web 入口与应用图标
├─ test/                         # 响应式布局、金额计算与购物流程回归
├─ dist/froots.apk               # 可安装的 Android 演示包
└─ docs/
   ├─ SCREENS.md                 # 画板、应用路径与运行截图索引
   └─ screenshots/              # Chrome 宽屏截图及 Android 手机实跑截图
```

`FrootsApp` 持有一个 `Store`，用 Flutter 的 `InheritedNotifier` 将状态传给页面。商品金额以整数分计算。分页、过滤、图片选择及表单输入由对应页面管理，购物车、收藏和账号状态可跨页面更新。不同画板复用主视觉、商品卡、表单及摘要组件，宽屏使用并列布局，手机切换为单列流程和紧凑导航。

Pixso MCP 读取了 `xd page` 内的页面、样式和元素分区，以及 `Components` 内的组件。Flutter 代码按画板参考和素材重新实现。部分原稿存在重叠文字或元素越界，复刻时调整了间距和位置，并用可读的示例文案替换了部分占位文字。不同画板中出现的价格示例在应用内统一使用同一套商品数据。

## 验证

```sh
flutter analyze
flutter test test/discovery_layout_test.dart --concurrency=1
flutter test test/shopping_layout_test.dart --concurrency=1 --name 'Shop with'
flutter test test/shopping_layout_test.dart --concurrency=1 --name 'Product detail|Classic cart|Cart with summary'
flutter test test/shopping_layout_test.dart --concurrency=1 --name '(Shipping|Payment|Wishlist) renders'
flutter test test/support_layout_test.dart --concurrency=1
flutter test test/widget_test.dart --concurrency=1
flutter build web --no-web-resources-cdn
flutter build apk --release --target-platform android-arm64,android-x64
```

本机的 Windows Flutter 测试进程在一次运行全部画板时曾中断，以上命令按批运行测试。本机默认 Android Gradle 组合出现编译问题，项目采用已安装的 Gradle 8.14、AGP 8.13.1 和 Kotlin 2.2.20 完成构建。
