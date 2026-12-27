#import "ViewController.h"
#import "StandaloneEngine.h"
#import "CBNTrace.h"

#pragma mark - 视觉基础常量

static UIColor *CBNBlue(void)      { return [UIColor colorWithRed:0.04 green:0.43 blue:0.95 alpha:1.0]; }
static UIColor *CBNBg(void)        { return [UIColor colorWithRed:0.95 green:0.96 blue:0.98 alpha:1.0]; }
static UIColor *CBNInk(void)       { return [UIColor colorWithRed:0.10 green:0.12 blue:0.16 alpha:1.0]; }
static UIColor *CBNSub(void)       { return [UIColor colorWithRed:0.44 green:0.47 blue:0.52 alpha:1.0]; }
static UIColor *CBNGreen(void)     { return [UIColor colorWithRed:0.10 green:0.62 blue:0.30 alpha:1.0]; }

static UILabel *MKLabel(NSString *text, CGFloat size, UIFontWeight weight, UIColor *color) {
    UILabel *l = [[UILabel alloc] init];
    l.text = text;
    l.font = [UIFont systemFontOfSize:size weight:weight];
    l.textColor = color;
    l.numberOfLines = 0;
    l.translatesAutoresizingMaskIntoConstraints = NO;
    return l;
}

static UIView *MKCard(UIStackView **outStack, CGFloat spacing, UIEdgeInsets insets) {
    UIView *card = [[UIView alloc] init];
    card.backgroundColor = [UIColor whiteColor];
    card.layer.cornerRadius = 18.0;
    card.layer.borderWidth = 0.5;
    card.layer.borderColor = [UIColor colorWithWhite:0.89 alpha:1.0].CGColor;
    card.translatesAutoresizingMaskIntoConstraints = NO;

    UIStackView *st = [[UIStackView alloc] init];
    st.axis = UILayoutConstraintAxisVertical;
    st.spacing = spacing;
    st.alignment = UIStackViewAlignmentFill;
    st.layoutMargins = insets;
    st.layoutMarginsRelativeArrangement = YES;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:st];
    [NSLayoutConstraint activateConstraints:@[
        [st.topAnchor constraintEqualToAnchor:card.topAnchor],
        [st.bottomAnchor constraintEqualToAnchor:card.bottomAnchor],
        [st.leadingAnchor constraintEqualToAnchor:card.leadingAnchor],
        [st.trailingAnchor constraintEqualToAnchor:card.trailingAnchor]
    ]];
    if (outStack) *outStack = st;
    return card;
}

static UIButton *MKBtn(NSString *title, UIColor *bg, UIColor *fg, CGFloat radius) {
    UIButton *b = [UIButton buttonWithType:UIButtonTypeSystem];
    [b setTitle:title forState:UIControlStateNormal];
    [b setTitleColor:fg forState:UIControlStateNormal];
    [b setTitleColor:[fg colorWithAlphaComponent:0.45] forState:UIControlStateHighlighted];
    b.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    b.backgroundColor = bg;
    b.layer.cornerRadius = radius;
    b.translatesAutoresizingMaskIntoConstraints = NO;
    return b;
}

#pragma mark - 文本详情页（问题指南）

@interface TextDetailViewController : UIViewController
- (instancetype)initWithTitle:(NSString *)title reportText:(NSString *)reportText;
@end

@implementation TextDetailViewController {
    NSString *_contentText;
}
- (instancetype)initWithTitle:(NSString *)title reportText:(NSString *)reportText {
    self = [super init];
    if (self) { self.title = title; _contentText = reportText ?: @""; }
    return self;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAction target:self action:@selector(onShare)];
    UITextView *tv = [[UITextView alloc] init];
    tv.editable = NO;
    tv.textContainerInset = UIEdgeInsetsMake(18, 16, 28, 16);
    tv.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:tv];
    [NSLayoutConstraint activateConstraints:@[
        [tv.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [tv.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [tv.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [tv.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];

    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] init];
    UIFont *titleF = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    UIFont *headF  = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    UIFont *bodyF  = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    for (NSString *line in [_contentText componentsSeparatedByString:@"\n"]) {
        NSMutableParagraphStyle *ps = [NSMutableParagraphStyle new];
        ps.lineSpacing = 4;
        if ([line hasPrefix:@"# "]) {
            ps.paragraphSpacingBefore = 6; ps.paragraphSpacing = 10;
            [attr appendAttributedString:[[NSAttributedString alloc] initWithString:[line substringFromIndex:2] attributes:@{NSFontAttributeName: titleF, NSForegroundColorAttributeName: CBNBlue(), NSParagraphStyleAttributeName: ps}]];
        } else if ([line hasPrefix:@"## "]) {
            ps.paragraphSpacingBefore = 14; ps.paragraphSpacing = 6;
            [attr appendAttributedString:[[NSAttributedString alloc] initWithString:[line substringFromIndex:3] attributes:@{NSFontAttributeName: headF, NSForegroundColorAttributeName: CBNInk(), NSParagraphStyleAttributeName: ps}]];
        } else {
            ps.paragraphSpacing = 4;
            [attr appendAttributedString:[[NSAttributedString alloc] initWithString:[line stringByAppendingString:@"\n"] attributes:@{NSFontAttributeName: bodyF, NSForegroundColorAttributeName: [UIColor colorWithRed:0.22 green:0.24 blue:0.29 alpha:1], NSParagraphStyleAttributeName: ps}]];
        }
    }
    tv.attributedText = attr;
}
- (void)onShare {
    UIActivityViewController *av = [[UIActivityViewController alloc] initWithActivityItems:@[_contentText ?: @""] applicationActivities:nil];
    av.popoverPresentationController.barButtonItem = self.navigationItem.rightBarButtonItem;
    [self presentViewController:av animated:YES completion:nil];
}
@end

#pragma mark - 赞赏页

@interface DonateViewController : UIViewController
@end
@implementation DonateViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"赞赏支持";
    self.view.backgroundColor = CBNBg();
    UIScrollView *scroll = [[UIScrollView alloc] init];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:scroll];

    UILabel *tip = MKLabel(@"如果这个小工具帮到了你，欢迎请作者喝杯奶茶 ☕\n（自愿赞赏，不影响任何功能使用）", 14, UIFontWeightRegular, CBNSub());
    tip.textAlignment = NSTextAlignmentCenter;

    UIImageView *ivAli = [self makeQrViewForName:@"donate_qr"];
    UIImageView *ivWx = [self makeQrViewForName:@"donate_wechat_qr"];

    UILabel *lbAli = MKLabel(@"支付宝", 13, UIFontWeightMedium, CBNInk());
    lbAli.textAlignment = NSTextAlignmentCenter;
    UILabel *lbWx = MKLabel(@"微信", 13, UIFontWeightMedium, CBNInk());
    lbWx.textAlignment = NSTextAlignmentCenter;

    UIStackView *colAli = [[UIStackView alloc] initWithArrangedSubviews:@[lbAli, ivAli]];
    colAli.axis = UILayoutConstraintAxisVertical;
    colAli.spacing = 8;
    UIStackView *colWx = [[UIStackView alloc] initWithArrangedSubviews:@[lbWx, ivWx]];
    colWx.axis = UILayoutConstraintAxisVertical;
    colWx.spacing = 8;

    UIStackView *qrRow = [[UIStackView alloc] initWithArrangedSubviews:@[colAli, colWx]];
    qrRow.axis = UILayoutConstraintAxisHorizontal;
    qrRow.distribution = UIStackViewDistributionFillEqually;
    qrRow.spacing = 14;

    UIButton *btnAli = MKBtn(@"保存支付宝收款码", CBNBlue(), [UIColor whiteColor], 12);
    btnAli.tag = 1;
    [btnAli.heightAnchor constraintEqualToConstant:44].active = YES;
    [btnAli addTarget:self action:@selector(onSave:) forControlEvents:UIControlEventTouchUpInside];

    UIButton *btnWx = MKBtn(@"保存微信收款码", [UIColor colorWithRed:0.07 green:0.65 blue:0.33 alpha:1], [UIColor whiteColor], 12);
    btnWx.tag = 2;
    [btnWx.heightAnchor constraintEqualToConstant:44].active = YES;
    [btnWx addTarget:self action:@selector(onSave:) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *btnRow = [[UIStackView alloc] initWithArrangedSubviews:@[btnAli, btnWx]];
    btnRow.axis = UILayoutConstraintAxisHorizontal;
    btnRow.distribution = UIStackViewDistributionFillEqually;
    btnRow.spacing = 12;

    UIStackView *st = [[UIStackView alloc] initWithArrangedSubviews:@[tip, qrRow, btnRow]];
    st.axis = UILayoutConstraintAxisVertical;
    st.spacing = 20;
    st.translatesAutoresizingMaskIntoConstraints = NO;
    [scroll addSubview:st];
    [NSLayoutConstraint activateConstraints:@[
        [scroll.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [scroll.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [scroll.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [scroll.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [st.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor constant:24],
        [st.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor constant:-24],
        [st.leadingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.leadingAnchor constant:24],
        [st.trailingAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.trailingAnchor constant:-24],
        [ivAli.heightAnchor constraintEqualToConstant:210],
        [ivWx.heightAnchor constraintEqualToConstant:210]
    ]];
}

- (UIImageView *)makeQrViewForName:(NSString *)name {
    NSString *p = [[NSBundle mainBundle] pathForResource:name ofType:@"jpg"];
    UIImage *img = p ? [UIImage imageWithContentsOfFile:p] : nil;
    UIImageView *iv = [[UIImageView alloc] initWithImage:img];
    iv.contentMode = UIViewContentModeScaleAspectFit;
    iv.layer.cornerRadius = 12;
    iv.clipsToBounds = YES;
    iv.backgroundColor = [UIColor whiteColor];
    iv.layer.borderWidth = 0.5;
    iv.layer.borderColor = [UIColor colorWithWhite:0.88 alpha:1].CGColor;
    iv.translatesAutoresizingMaskIntoConstraints = NO;
    return iv;
}

- (void)onSave:(UIButton *)sender {
    NSString *name = (sender.tag == 2) ? @"donate_wechat_qr" : @"donate_qr";
    NSString *p = [[NSBundle mainBundle] pathForResource:name ofType:@"jpg"];
    UIImage *img = p ? [UIImage imageWithContentsOfFile:p] : nil;
    if (!img) return;
    sender.enabled = NO;
    UIImageWriteToSavedPhotosAlbum(img, self, @selector(imgSaved:didFinishSavingWithError:contextInfo:), (__bridge void *)sender);
}
- (void)imgSaved:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    UIButton *b = (__bridge UIButton *)contextInfo;
    b.enabled = YES;
    NSString *tipMsg = (b.tag == 2) ? @"微信收款码已存入相册，可在微信「扫一扫」中识别。" : @"支付宝收款码已存入相册，可在支付宝「扫一扫」中识别。";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:(error ? @"保存未成功" : @"已保存到相册") message:(error ? error.localizedDescription : tipMsg) preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}
@end

#pragma mark - 日志页（支持电脑数据线拉取说明与明文体检）

@interface LogsViewController : UIViewController
@end
@implementation LogsViewController {
    UITextView *_tv;
    UISegmentedControl *_seg;
    UILabel *_metaLabel;
    NSTimer *_timer;
    NSArray<NSDictionary *> *_sources;
    NSString *_lastShownText;
    BOOL _busyDiag;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"运行日志";
    self.view.backgroundColor = CBNBg();
    _sources = @[
        @{@"title": @"执行日志（engine_log.txt，电脑拉取主文件）", @"file": @"engine_log.txt"},
        @{@"title": @"深度体检（deep_diag_latest.txt）", @"file": @"deep_diag_latest.txt"},
        @{@"title": @"本次启动轨迹（boot_trace.log）", @"file": @"boot_trace.log"},
        @{@"title": @"上次启动轨迹（boot_trace_prev.log）", @"file": @"boot_trace_prev.log"},
        @{@"title": @"异常记录（exception_last.txt）", @"file": @"exception_last.txt"}
    ];

    UIView *topWrap = [[UIView alloc] init];
    topWrap.backgroundColor = CBNBg();
    topWrap.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:topWrap];

    _seg = [[UISegmentedControl alloc] initWithItems:@[@"执行", @"体检", @"本次", @"上次", @"异常"]];
    _seg.selectedSegmentIndex = 0;
    [_seg addTarget:self action:@selector(onSegChanged) forControlEvents:UIControlEventValueChanged];
    _seg.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *usbTip = MKLabel(@"🔌 数据线调试：手机插电脑并保持本 App 在前台，电脑即可直接读取本 App 目录下的 engine_log.txt（也可读取我下发指令后的 result.json）。", 12, UIFontWeightRegular, CBNSub());
    _metaLabel = MKLabel(@"", 12, UIFontWeightMedium, CBNSub());
    _metaLabel.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *bRefresh = MKBtn(@"刷新", [UIColor whiteColor], CBNBlue(), 10);
    bRefresh.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    bRefresh.translatesAutoresizingMaskIntoConstraints = NO;
    [bRefresh.heightAnchor constraintEqualToConstant:36].active = YES;
    [bRefresh addTarget:self action:@selector(onRefreshBtn:) forControlEvents:UIControlEventTouchUpInside];

    UIButton *bCopy = MKBtn(@"复制", [UIColor whiteColor], CBNBlue(), 10);
    bCopy.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    bCopy.translatesAutoresizingMaskIntoConstraints = NO;
    [bCopy.heightAnchor constraintEqualToConstant:36].active = YES;
    [bCopy addTarget:self action:@selector(onCopy) forControlEvents:UIControlEventTouchUpInside];

    UIButton *bDiag = MKBtn(@"生成体检", [UIColor whiteColor], CBNBlue(), 10);
    bDiag.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    bDiag.translatesAutoresizingMaskIntoConstraints = NO;
    [bDiag.heightAnchor constraintEqualToConstant:36].active = YES;
    [bDiag addTarget:self action:@selector(onRunDeepDiag) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *row = [[UIStackView alloc] initWithArrangedSubviews:@[bRefresh, bCopy, bDiag]];
    row.axis = UILayoutConstraintAxisHorizontal;
    row.distribution = UIStackViewDistributionFillEqually;
    row.spacing = 10;
    row.translatesAutoresizingMaskIntoConstraints = NO;

    for (UIView *v in @[ _seg, usbTip, _metaLabel, row ]) [topWrap addSubview:v];
    [NSLayoutConstraint activateConstraints:@[
        [topWrap.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [topWrap.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [topWrap.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_seg.topAnchor constraintEqualToAnchor:topWrap.topAnchor constant:10],
        [_seg.leadingAnchor constraintEqualToAnchor:topWrap.leadingAnchor constant:16],
        [_seg.trailingAnchor constraintEqualToAnchor:topWrap.trailingAnchor constant:-16],
        [usbTip.topAnchor constraintEqualToAnchor:_seg.bottomAnchor constant:10],
        [usbTip.leadingAnchor constraintEqualToAnchor:topWrap.leadingAnchor constant:16],
        [usbTip.trailingAnchor constraintEqualToAnchor:topWrap.trailingAnchor constant:-16],
        [_metaLabel.topAnchor constraintEqualToAnchor:usbTip.bottomAnchor constant:8],
        [_metaLabel.leadingAnchor constraintEqualToAnchor:topWrap.leadingAnchor constant:16],
        [row.topAnchor constraintEqualToAnchor:_metaLabel.bottomAnchor constant:8],
        [row.leadingAnchor constraintEqualToAnchor:topWrap.leadingAnchor constant:16],
        [row.trailingAnchor constraintEqualToAnchor:topWrap.trailingAnchor constant:-16],
        [row.bottomAnchor constraintEqualToAnchor:topWrap.bottomAnchor constant:-10]
    ]];

    UIView *logCard = [[UIView alloc] init];
    logCard.backgroundColor = [UIColor colorWithRed:0.11 green:0.12 blue:0.15 alpha:1];
    logCard.layer.cornerRadius = 12;
    logCard.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:logCard];

    _tv = [[UITextView alloc] init];
    _tv.editable = NO;
    _tv.backgroundColor = [UIColor clearColor];
    _tv.textColor = [UIColor colorWithRed:0.86 green:0.92 blue:0.88 alpha:1];
    _tv.font = [UIFont fontWithName:@"Menlo" size:11.5] ?: [UIFont systemFontOfSize:11.5];
    _tv.textContainerInset = UIEdgeInsetsMake(10, 8, 10, 8);
    _tv.translatesAutoresizingMaskIntoConstraints = NO;
    [logCard addSubview:_tv];

    [NSLayoutConstraint activateConstraints:@[
        [logCard.topAnchor constraintEqualToAnchor:topWrap.bottomAnchor constant:4],
        [logCard.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor constant:-8],
        [logCard.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [logCard.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [_tv.topAnchor constraintEqualToAnchor:logCard.topAnchor],
        [_tv.bottomAnchor constraintEqualToAnchor:logCard.bottomAnchor],
        [_tv.leadingAnchor constraintEqualToAnchor:logCard.leadingAnchor],
        [_tv.trailingAnchor constraintEqualToAnchor:logCard.trailingAnchor]
    ]];
}
- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reloadCurrentLog];
    [_timer invalidate];
    __weak typeof(self) ws = self;
    _timer = [NSTimer scheduledTimerWithTimeInterval:1.5 repeats:YES block:^(NSTimer * _) {
        LogsViewController *s = ws;
        if (!s || s->_busyDiag) return;
        [s reloadCurrentLog];
    }];
}
- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_timer invalidate]; _timer = nil;
}
- (void)dealloc { [_timer invalidate]; }
- (void)onSegChanged { _lastShownText = nil; [self reloadCurrentLog]; }
- (void)onRefreshBtn:(id)sender { [self reloadCurrentLog]; }
- (void)reloadCurrentLog {
    NSDictionary *src = _sources[_seg.selectedSegmentIndex];
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *path = [docs stringByAppendingPathComponent:src[@"file"]];
    NSString *txt = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:nil] ?: @"（暂无内容，执行一次操作或点「生成体检」后这里会有记录）";
    if (![txt isEqualToString:_lastShownText]) {
        BOOL bottom = (_tv.contentOffset.y + _tv.bounds.size.height >= _tv.contentSize.height - 80) || _lastShownText == nil;
        _lastShownText = txt;
        _tv.text = txt;
        if (bottom && _tv.contentSize.height > _tv.bounds.size.height) {
            [_tv setContentOffset:CGPointMake(0, _tv.contentSize.height - _tv.bounds.size.height) animated:NO];
        }
    }
    unsigned long long sz = [NSFileManager.defaultManager attributesOfItemAtPath:path error:nil].fileSize;
    _metaLabel.text = [NSString stringWithFormat:@"%@ · %llu KB", src[@"title"], sz / 1024];
}
- (void)onCopy {
    [UIPasteboard generalPasteboard].string = _tv.text ?: @"";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"已复制" message:@"日志已复制到剪贴板，可直接粘贴发送。" preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}
- (void)onRunDeepDiag {
    if (_busyDiag) return;
    _busyDiag = YES;
    _metaLabel.text = @"正在后台生成明文体检报告…";
    __weak typeof(self) ws = self;
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        @try { [[StandaloneEngine sharedEngine] deepDiagnosticSnapshotGrant:YES]; } @catch (__unused NSException *ex) {}
        dispatch_async(dispatch_get_main_queue(), ^{
            LogsViewController *s = ws;
            if (!s) return;
            s->_busyDiag = NO;
            s->_seg.selectedSegmentIndex = 1;
            s->_lastShownText = nil;
            [s reloadCurrentLog];
        });
    });
}
@end

#pragma mark - 单张 SIM 卡视图模型

@interface SimCardBox : NSObject
@property (nonatomic, strong) UIView *cardView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIButton *changeBtn;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UILabel *subStatusLabel;
@property (nonatomic, strong) UIButton *installBtn;
@property (nonatomic, strong) UIButton *restoreBtn;
@property (nonatomic, strong) UIView *progressBox;
@property (nonatomic, strong) UIProgressView *progressView;
@property (nonatomic, strong) UILabel *progressLabel;
@end
@implementation SimCardBox
@end

#pragma mark - 主界面

@interface ViewController ()
@end

@implementation ViewController {
    StandaloneEngine *eng;
    dispatch_queue_t workQueue;
    UIScrollView *_scrollView;
    UIStackView *_rootStack;
    SimCardBox *_box1;
    SimCardBox *_box2;
    NSString *_manualType1;   // nil = 自动识别
    NSString *_manualType2;
    BOOL _isBusy;
    NSString *_activeSlot;
    BOOL _refreshInFlight;
    BOOL _autoWarmTried;
    NSTimer *_statusTimer;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    CBNTraceLog(@"ViewController v1.3.6 clean UI viewDidLoad enter");
    self.title = @"5GA 助手";
    self.view.backgroundColor = CBNBg();
    self.view.overrideUserInterfaceStyle = UIUserInterfaceStyleLight;
    self.navigationController.navigationBar.prefersLargeTitles = NO;
    self.navigationController.navigationBar.tintColor = CBNBlue();

    eng = [StandaloneEngine sharedEngine];
    [eng startUsbPolling];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onUsbTaskDone) name:@"CBN5GSAUsbTaskDone" object:nil];

    workQueue = dispatch_queue_create("com.cbn5g.eng.work.v130", DISPATCH_QUEUE_SERIAL);

    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"日志" style:UIBarButtonItemStylePlain target:self action:@selector(onOpenLogs)];

    [self buildSimpleUI];

    __weak typeof(self) ws = self;
    [eng setLogHandler:^(NSString *msg) {
        dispatch_async(dispatch_get_main_queue(), ^{
            ViewController *s = ws;
            if (!s || !s->_isBusy) return;
            SimCardBox *b = [s boxForSlot:s->_activeSlot];
            if (b) b.progressLabel.text = msg.length > 46 ? [[msg substringToIndex:46] stringByAppendingString:@"…"] : msg;
        });
    }];

    // 启动后台自动做一次轻量授权读取真实状态（不弹窗、不走 DocumentPicker）
    dispatch_async(workQueue, ^{
        [self refreshBothSlotsReadOnly];
    });
    [self startStatusTimer];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self startStatusTimer];
    __weak typeof(self) ws = self;
    dispatch_async(workQueue, ^{ [ws refreshBothSlotsReadOnly]; });
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [_statusTimer invalidate];
    _statusTimer = nil;
}

- (void)startStatusTimer {
    if (_statusTimer) { [_statusTimer invalidate]; _statusTimer = nil; }
    __weak typeof(self) ws = self;
    _statusTimer = [NSTimer scheduledTimerWithTimeInterval:3.0 repeats:YES block:^(NSTimer *t) {
        ViewController *s = ws;
        if (!s || s->_isBusy || s->_refreshInFlight) return;
        if (s.view.window == nil) return;
        dispatch_async(s->workQueue, ^{ [s refreshBothSlotsReadOnly]; });
    }];
}

- (void)onTapStatusLabel:(UITapGestureRecognizer *)gr {
    if (_isBusy || _refreshInFlight) return;
    NSString *tapSlot = (gr.view.tag == 11) ? @"2" : @"1";
    SimCardBox *b = (gr.view.tag == 11) ? _box2 : _box1;
    b.statusLabel.text = @"… 正在获取权限并读取真实状态…";
    b.statusLabel.textColor = CBNBlue();
    __weak typeof(self) ws = self;
    dispatch_async(workQueue, ^{
        ViewController *s = ws;
        if (!s) return;
        BOOL okA = NO;
        @try { okA = [s ensureAccessAutoForSlot:tapSlot]; } @catch (__unused NSException *e) {}
        (void)okA;
        [s refreshBothSlotsReadOnly];
    });
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)onUsbTaskDone {
    if (_isBusy) return;
    __weak typeof(self) ws = self;
    dispatch_async(workQueue, ^{ [ws refreshBothSlotsReadOnly]; });
}

- (void)buildSimpleUI {
    _scrollView = [[UIScrollView alloc] init];
    _scrollView.alwaysBounceVertical = YES;
    _scrollView.showsVerticalScrollIndicator = NO;
    _scrollView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_scrollView];
    [NSLayoutConstraint activateConstraints:@[
        [_scrollView.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_scrollView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_scrollView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scrollView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor]
    ]];

    _rootStack = [[UIStackView alloc] init];
    _rootStack.axis = UILayoutConstraintAxisVertical;
    _rootStack.spacing = 14;
    _rootStack.translatesAutoresizingMaskIntoConstraints = NO;
    [_scrollView addSubview:_rootStack];
    [NSLayoutConstraint activateConstraints:@[
        [_rootStack.topAnchor constraintEqualToAnchor:_scrollView.contentLayoutGuide.topAnchor constant:14],
        [_rootStack.bottomAnchor constraintEqualToAnchor:_scrollView.contentLayoutGuide.bottomAnchor constant:-24],
        [_rootStack.leadingAnchor constraintEqualToAnchor:_scrollView.frameLayoutGuide.leadingAnchor constant:16],
        [_rootStack.trailingAnchor constraintEqualToAnchor:_scrollView.frameLayoutGuide.trailingAnchor constant:-16]
    ]];

    _box1 = [self buildOneCardView:@"1"];
    _box2 = [self buildOneCardView:@"2"];
    [_rootStack addArrangedSubview:_box1.cardView];
    [_rootStack addArrangedSubview:_box2.cardView];

    // 问题指南（独立醒目入口卡）
    UIView *guideCard = [[UIView alloc] init];
    guideCard.backgroundColor = [UIColor whiteColor];
    guideCard.layer.cornerRadius = 18.0;
    guideCard.layer.borderWidth = 0.5;
    guideCard.layer.borderColor = [UIColor colorWithWhite:0.89 alpha:1].CGColor;
    guideCard.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *guideBtn = [UIButton buttonWithType:UIButtonTypeSystem];
    guideBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [guideBtn setTitle:@"问题指南" forState:UIControlStateNormal];
    [guideBtn setTitleColor:CBNInk() forState:UIControlStateNormal];
    guideBtn.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    guideBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    guideBtn.userInteractionEnabled = NO; // 仅作外观显示，点击事件交给整张 guideCard 处理（整卡任意位置可点）

    UILabel *gArrow = MKLabel(@"›", 26, UIFontWeightRegular, CBNSub());
    gArrow.userInteractionEnabled = NO;
    UILabel *gSub = MKLabel(@"掉回 4G / 没有 5GA / 无服务 / 数据线拉日志说明", 12, UIFontWeightRegular, CBNSub());
    gSub.userInteractionEnabled = NO;

    [guideCard addSubview:guideBtn];
    [guideCard addSubview:gArrow];
    [guideCard addSubview:gSub];
    [NSLayoutConstraint activateConstraints:@[
        [guideBtn.topAnchor constraintEqualToAnchor:guideCard.topAnchor constant:12],
        [guideBtn.leadingAnchor constraintEqualToAnchor:guideCard.leadingAnchor constant:18],
        [guideBtn.trailingAnchor constraintLessThanOrEqualToAnchor:gArrow.leadingAnchor constant:-8],
        [gArrow.centerYAnchor constraintEqualToAnchor:guideCard.centerYAnchor],
        [gArrow.trailingAnchor constraintEqualToAnchor:guideCard.trailingAnchor constant:-18],
        [gSub.topAnchor constraintEqualToAnchor:guideBtn.bottomAnchor constant:2],
        [gSub.leadingAnchor constraintEqualToAnchor:guideBtn.leadingAnchor],
        [gSub.trailingAnchor constraintLessThanOrEqualToAnchor:gArrow.leadingAnchor],
        [gSub.bottomAnchor constraintEqualToAnchor:guideCard.bottomAnchor constant:-12],
        [guideCard.heightAnchor constraintGreaterThanOrEqualToConstant:72]
    ]];
    guideCard.userInteractionEnabled = YES;
    [guideCard addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onOpenGuide)]];
    guideCard.accessibilityTraits = UIAccessibilityTraitButton;
    guideCard.accessibilityHint = @"点击查看常见问题与电话排查方法";
    [_rootStack addArrangedSubview:guideCard];

    // 赞赏码直接放在主页展示（不收进子页面）：支付宝 + 微信双码并排
    UIView *donateCard = [[UIView alloc] init];
    donateCard.backgroundColor = [UIColor whiteColor];
    donateCard.layer.cornerRadius = 18.0;
    donateCard.layer.borderWidth = 0.5;
    donateCard.layer.borderColor = [UIColor colorWithWhite:0.89 alpha:1].CGColor;
    donateCard.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *dTitle = MKLabel(@"赞赏支持 ☕", 16, UIFontWeightSemibold, CBNInk());
    UILabel *dTip = MKLabel(@"如果小工具帮到了你，欢迎请作者喝杯奶茶（自愿赞赏）", 12, UIFontWeightRegular, CBNSub());
    dTip.numberOfLines = 0;

    UIImageView *ivAli = [self makeHomeQrViewForName:@"donate_qr" tag:1];
    UIImageView *ivWx = [self makeHomeQrViewForName:@"donate_wechat_qr" tag:2];

    UILabel *lbAli = MKLabel(@"支付宝", 13, UIFontWeightMedium, CBNInk());
    lbAli.textAlignment = NSTextAlignmentCenter;
    UILabel *lbWx = MKLabel(@"微信", 13, UIFontWeightMedium, CBNInk());
    lbWx.textAlignment = NSTextAlignmentCenter;

    UIStackView *colAli = [[UIStackView alloc] initWithArrangedSubviews:@[ivAli, lbAli]];
    colAli.axis = UILayoutConstraintAxisVertical;
    colAli.spacing = 6;
    UIStackView *colWx = [[UIStackView alloc] initWithArrangedSubviews:@[ivWx, lbWx]];
    colWx.axis = UILayoutConstraintAxisVertical;
    colWx.spacing = 6;

    UIStackView *qrRow = [[UIStackView alloc] initWithArrangedSubviews:@[colAli, colWx]];
    qrRow.axis = UILayoutConstraintAxisHorizontal;
    qrRow.distribution = UIStackViewDistributionFillEqually;
    qrRow.spacing = 14;
    qrRow.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *saveAliBtn = MKBtn(@"保存支付宝码", [UIColor colorWithRed:0.93 green:0.96 blue:1.0 alpha:1], CBNBlue(), 10);
    saveAliBtn.tag = 1;
    saveAliBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    saveAliBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [saveAliBtn.heightAnchor constraintEqualToConstant:36].active = YES;
    [saveAliBtn addTarget:self action:@selector(onSaveDonateBtn:) forControlEvents:UIControlEventTouchUpInside];

    UIButton *saveWxBtn = MKBtn(@"保存微信码", [UIColor colorWithRed:0.91 green:0.98 blue:0.94 alpha:1], [UIColor colorWithRed:0.07 green:0.60 blue:0.30 alpha:1], 10);
    saveWxBtn.tag = 2;
    saveWxBtn.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    saveWxBtn.translatesAutoresizingMaskIntoConstraints = NO;
    [saveWxBtn.heightAnchor constraintEqualToConstant:36].active = YES;
    [saveWxBtn addTarget:self action:@selector(onSaveDonateBtn:) forControlEvents:UIControlEventTouchUpInside];

    UIStackView *btnRow = [[UIStackView alloc] initWithArrangedSubviews:@[saveAliBtn, saveWxBtn]];
    btnRow.axis = UILayoutConstraintAxisHorizontal;
    btnRow.distribution = UIStackViewDistributionFillEqually;
    btnRow.spacing = 10;
    btnRow.translatesAutoresizingMaskIntoConstraints = NO;

    UILabel *dHint = MKLabel(@"长按二维码也可单独保存对应收款码", 11, UIFontWeightRegular, CBNSub());
    dHint.textAlignment = NSTextAlignmentCenter;

    UIStackView *dStack = [[UIStackView alloc] initWithArrangedSubviews:@[dTitle, dTip, qrRow, btnRow, dHint]];
    dStack.axis = UILayoutConstraintAxisVertical;
    dStack.spacing = 10;
    dStack.alignment = UIStackViewAlignmentFill;
    dStack.translatesAutoresizingMaskIntoConstraints = NO;
    [donateCard addSubview:dStack];
    [NSLayoutConstraint activateConstraints:@[
        [dStack.topAnchor constraintEqualToAnchor:donateCard.topAnchor constant:16],
        [dStack.bottomAnchor constraintEqualToAnchor:donateCard.bottomAnchor constant:-16],
        [dStack.leadingAnchor constraintEqualToAnchor:donateCard.leadingAnchor constant:18],
        [dStack.trailingAnchor constraintEqualToAnchor:donateCard.trailingAnchor constant:-18],
        [ivAli.heightAnchor constraintEqualToConstant:210],
        [ivWx.heightAnchor constraintEqualToConstant:210]
    ]];
    [_rootStack addArrangedSubview:donateCard];

    UIButton *bLogs = MKBtn(@"运行日志 / 调试", [UIColor whiteColor], CBNSub(), 14);
    bLogs.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    bLogs.layer.borderWidth = 0.5;
    bLogs.layer.borderColor = [UIColor colorWithWhite:0.88 alpha:1].CGColor;
    [bLogs.heightAnchor constraintEqualToConstant:44].active = YES;
    [bLogs addTarget:self action:@selector(onOpenLogs) forControlEvents:UIControlEventTouchUpInside];
    [_rootStack addArrangedSubview:bLogs];

    NSString *verStr = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.3.6";
    UILabel *ver = MKLabel([NSString stringWithFormat:@"v%@ · 支持移动 / 广电 / 联通 / 电信", verStr], 12, UIFontWeightRegular, [UIColor colorWithWhite:0.62 alpha:1]);
    ver.textAlignment = NSTextAlignmentCenter;
    [_rootStack addArrangedSubview:ver];
}

- (SimCardBox *)buildOneCardView:(NSString *)slot {
    SimCardBox *box = [SimCardBox new];
    UIStackView *st = nil;
    UIView *card = MKCard(&st, 10, UIEdgeInsetsMake(18, 18, 18, 18));
    box.cardView = card;

    // 顶行：卡 X 标签 + 运营商名 + 更改
    UIView *headRow = [[UIView alloc] init];
    headRow.translatesAutoresizingMaskIntoConstraints = NO;
    [headRow.heightAnchor constraintEqualToConstant:38].active = YES;

    UILabel *slotBadge = MKLabel([NSString stringWithFormat:@"卡 %@", slot], 14, UIFontWeightSemibold, CBNBlue());
    slotBadge.backgroundColor = [UIColor colorWithRed:0.91 green:0.95 blue:1.0 alpha:1];
    slotBadge.textAlignment = NSTextAlignmentCenter;
    slotBadge.layer.cornerRadius = 7;
    slotBadge.clipsToBounds = YES;
    slotBadge.translatesAutoresizingMaskIntoConstraints = NO;
    [slotBadge.widthAnchor constraintEqualToConstant:46].active = YES;
    [slotBadge.heightAnchor constraintEqualToConstant:26].active = YES;

    UILabel *titleL = MKLabel(@"识别中…", 20, UIFontWeightBold, CBNInk());
    box.titleLabel = titleL;

    UIButton *chg = [UIButton buttonWithType:UIButtonTypeSystem];
    [chg setTitle:@"更改 ▾" forState:UIControlStateNormal];
    chg.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [chg setTitleColor:CBNBlue() forState:UIControlStateNormal];
    chg.backgroundColor = [UIColor colorWithRed:0.88 green:0.93 blue:1.0 alpha:1.0];
    chg.layer.cornerRadius = 10;
    chg.layer.borderWidth = 0.8;
    chg.layer.borderColor = [UIColor colorWithRed:0.35 green:0.58 blue:0.96 alpha:1.0].CGColor;
    chg.contentEdgeInsets = UIEdgeInsetsMake(4, 14, 4, 14);
    chg.tag = [slot isEqualToString:@"1"] ? 101 : 102;
    [chg addTarget:self action:@selector(onChangeCarrier:) forControlEvents:UIControlEventTouchUpInside];
    chg.translatesAutoresizingMaskIntoConstraints = NO;
    box.changeBtn = chg;

    for (UIView *v in @[slotBadge, titleL, chg]) [headRow addSubview:v];
    [NSLayoutConstraint activateConstraints:@[
        [slotBadge.leadingAnchor constraintEqualToAnchor:headRow.leadingAnchor],
        [slotBadge.centerYAnchor constraintEqualToAnchor:headRow.centerYAnchor],
        [titleL.leadingAnchor constraintEqualToAnchor:slotBadge.trailingAnchor constant:10],
        [titleL.centerYAnchor constraintEqualToAnchor:headRow.centerYAnchor],
        [chg.trailingAnchor constraintEqualToAnchor:headRow.trailingAnchor],
        [chg.centerYAnchor constraintEqualToAnchor:headRow.centerYAnchor],
        [titleL.trailingAnchor constraintLessThanOrEqualToAnchor:chg.leadingAnchor constant:-8]
    ]];
    [st addArrangedSubview:headRow];

    UILabel *stL = MKLabel(@"配置状态：查询中…", 15, UIFontWeightSemibold, CBNSub());
    stL.tag = [slot isEqualToString:@"2"] ? 11 : 12;
    stL.userInteractionEnabled = YES;
    [stL addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onTapStatusLabel:)]];
    box.statusLabel = stL;
    [st addArrangedSubview:stL];

    UILabel *subL = MKLabel(@"", 12, UIFontWeightRegular, CBNSub());
    box.subStatusLabel = subL;
    [st addArrangedSubview:subL];

    // 按钮行：开启 5G/5GA + 恢复配置
    UIStackView *btnRow = [[UIStackView alloc] init];
    btnRow.axis = UILayoutConstraintAxisHorizontal;
    btnRow.spacing = 10;
    btnRow.distribution = UIStackViewDistributionFillEqually;
    btnRow.translatesAutoresizingMaskIntoConstraints = NO;

    UIButton *bInst = MKBtn(@"开启 5G/5GA", CBNBlue(), [UIColor whiteColor], 12);
    [bInst.heightAnchor constraintEqualToConstant:48].active = YES;
    bInst.tag = [slot isEqualToString:@"1"] ? 201 : 202;
    [bInst addTarget:self action:@selector(onInstallTapped:) forControlEvents:UIControlEventTouchUpInside];
    box.installBtn = bInst;

    UIButton *bRest = MKBtn(@"恢复配置", [UIColor colorWithRed:0.94 green:0.95 blue:0.97 alpha:1], CBNInk(), 12);
    [bRest.heightAnchor constraintEqualToConstant:48].active = YES;
    bRest.tag = [slot isEqualToString:@"1"] ? 301 : 302;
    [bRest addTarget:self action:@selector(onRestoreTapped:) forControlEvents:UIControlEventTouchUpInside];
    box.restoreBtn = bRest;

    [btnRow addArrangedSubview:bInst];
    [btnRow addArrangedSubview:bRest];
    [st addArrangedSubview:btnRow];

    // 进度区域（默认隐藏，操作时显示）
    UIView *pBox = [[UIView alloc] init];
    pBox.hidden = YES;
    pBox.translatesAutoresizingMaskIntoConstraints = NO;
    UIProgressView *pv = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
    pv.progressTintColor = CBNBlue();
    pv.trackTintColor = [UIColor colorWithRed:0.90 green:0.92 blue:0.95 alpha:1];
    pv.translatesAutoresizingMaskIntoConstraints = NO;
    UILabel *pL = MKLabel(@"", 12, UIFontWeightRegular, CBNSub());
    [pBox addSubview:pv];
    [pBox addSubview:pL];
    [NSLayoutConstraint activateConstraints:@[
        [pv.topAnchor constraintEqualToAnchor:pBox.topAnchor],
        [pv.leadingAnchor constraintEqualToAnchor:pBox.leadingAnchor],
        [pv.trailingAnchor constraintEqualToAnchor:pBox.trailingAnchor],
        [pL.topAnchor constraintEqualToAnchor:pv.bottomAnchor constant:6],
        [pL.leadingAnchor constraintEqualToAnchor:pBox.leadingAnchor],
        [pL.trailingAnchor constraintEqualToAnchor:pBox.trailingAnchor],
        [pL.bottomAnchor constraintEqualToAnchor:pBox.bottomAnchor]
    ]];
    box.progressBox = pBox;
    box.progressView = pv;
    box.progressLabel = pL;
    [st addArrangedSubview:pBox];

    return box;
}

#pragma mark - 状态刷新与运营商选择

- (SimCardBox *)boxForSlot:(NSString *)s { return [s isEqualToString:@"1"] ? _box1 : _box2; }
- (NSString *)manualTypeForSlot:(NSString *)s { return [s isEqualToString:@"1"] ? _manualType1 : _manualType2; }
- (void)setManualType:(NSString *)t forSlot:(NSString *)s {
    if ([s isEqualToString:@"1"]) _manualType1 = t; else _manualType2 = t;
}

- (void)refreshBothSlotsReadOnly {
    if (_refreshInFlight) return;
    _refreshInFlight = YES;
    @try {
        // 后台先做幂等轻量系统读取权限（不弹窗、不走选文件夹），授权后读真实 Overlay 文件
        BOOL accessOK = NO;
        @try { accessOK = [eng ensureSystemAccess]; } @catch (__unused NSException *e) { accessOK = NO; }
        if (!accessOK && !_autoWarmTried) {
            _autoWarmTried = YES;
            @try {
                [eng warmHotdogServices];
                usleep(1000000);
                accessOK = [eng ensureSystemAccess];
            } @catch (__unused NSException *e) {}
        }

        NSDictionary *st1 = nil, *st2 = nil;
        @try {
            if (accessOK) {
                st1 = [eng statusWithSystemGrantForSlot:@"1" carrierType:_manualType1];
                st2 = [eng statusWithSystemGrantForSlot:@"2" carrierType:_manualType2];
            } else {
                st1 = [eng statusWithSlot:@"1" carrierType:_manualType1];
                st2 = [eng statusWithSlot:@"2" carrierType:_manualType2];
            }
        } @catch (__unused NSException *e) {}

        dispatch_async(dispatch_get_main_queue(), ^{
            self->_refreshInFlight = NO;
            if (self->_isBusy) return;
            if (st1) [self applyStatus:st1 toSlot:@"1"];
            if (st2) [self applyStatus:st2 toSlot:@"2"];
        });
    } @catch (__unused NSException *ex) {
        _refreshInFlight = NO;
    }
}

- (void)applyStatus:(NSDictionary *)st toSlot:(NSString *)slot {
    SimCardBox *b = [self boxForSlot:slot];
    if (!b || ![st isKindOfClass:[NSDictionary class]]) return;
    NSString *cType = st[@"carrier_type"] ?: @"unknown";
    NSString *simMc = st[@"sim_mccmnc"] ?: @"";
    NSString *title = [eng carrierTitleForType:cType];
    if ([cType isEqualToString:@"unknown"]) title = @"未识别";
    b.titleLabel.text = title;

    BOOL ready = [st[@"ok"] boolValue];
    BOOL ovRead = [st[@"ov_readable"] boolValue];
    if (ready) {
        b.statusLabel.text = @"● 已开启 5G/5GA";
        b.statusLabel.textColor = CBNGreen();
    } else if (!ovRead) {
        if ([cType isEqualToString:@"unknown"] && simMc.length == 0) {
            b.statusLabel.text = @"○ 未检测到 SIM 卡或软链未就绪";
            b.statusLabel.textColor = CBNSub();
        } else {
            b.statusLabel.text = @"○ 配置待读取（点此处授权刷新）";
            b.statusLabel.textColor = [UIColor colorWithRed:0.85 green:0.50 blue:0.06 alpha:1.0];
        }
    } else {
        b.statusLabel.text = @"○ 未开启";
        b.statusLabel.textColor = CBNSub();
    }

    NSString *priVer = st[@"pri_version"] ?: @"";
    NSMutableString *sub = [NSMutableString string];
    if (simMc.length) [sub appendFormat:@"识别码 %@", simMc];
    if (ready && priVer.length && ![priVer hasPrefix:@"未读取"] && ![priVer hasPrefix:@"系统默认"]) {
        if (sub.length) [sub appendString:@" · "];
        [sub appendFormat:@"PRI %@", priVer];
    }
    if (!simMc.length && !ready) {
        if (sub.length) [sub appendString:@" · "];
        [sub appendString:@"未读到 SIM 码可点「更改」"];
    }
    NSString *plmnPref = [[NSUserDefaults standardUserDefaults] stringForKey:[NSString stringWithFormat:@"plmn_pref_%@", slot]] ?: @"auto";
    if (plmnPref.length == 5) {
        NSInteger v = plmnPref.integerValue;
        if (v >= 46000 && v <= 46020 && [plmnPref hasPrefix:@"46"]) {
            if (sub.length) [sub appendString:@" · "];
            [sub appendFormat:@"PLMN %@", plmnPref];
        }
    }
    b.subStatusLabel.text = sub;
    b.subStatusLabel.hidden = (sub.length == 0);
}

- (void)onChangeCarrier:(UIButton *)sender {
    if (_isBusy) return;
    NSString *slot = (sender.tag == 101) ? @"1" : @"2";
    UIAlertController *a = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"卡 %@ 运营商选择", slot] message:@"默认自动识别 SIM 卡，仅在识别不准时手动指定" preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;
    NSArray *pairs = @[
        @[@"自动识别", @""],
        @[@"中国移动", @"cmcc"],
        @[@"中国联通", @"unicom"],
        @[@"中国电信", @"telecom"],
        @[@"中国广电", @"cbn"]
    ];
    for (NSArray *p in pairs) {
        NSString *title = p[0], *val = p[1];
        [a addAction:[UIAlertAction actionWithTitle:title style:UIAlertActionStyleDefault handler:^(UIAlertAction * _) {
            ViewController *strong = ws;
            if (!strong) return;
            [strong setManualType:(val.length ? val : nil) forSlot:slot];
            dispatch_async(strong->workQueue, ^{
                ViewController *s2 = ws;
                if (!s2) return;
                @try { [s2->eng ensureSystemAccess]; } @catch (__unused NSException *e) {}
                NSDictionary *st = [s2->eng statusWithSystemGrantForSlot:slot carrierType:[s2 manualTypeForSlot:slot]];
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (ws) [ws applyStatus:st toSlot:slot];
                });
            });
        }]];
    }
    NSString *curPlmn = [[NSUserDefaults standardUserDefaults] stringForKey:[NSString stringWithFormat:@"plmn_pref_%@", slot]] ?: @"auto";
    NSString *plmnBtnTitle = [NSString stringWithFormat:@"PLMN 归属域：%@（电话打不通时切换）", [curPlmn isEqualToString:@"auto"] ? @"自动" : curPlmn];
    [a addAction:[UIAlertAction actionWithTitle:plmnBtnTitle style:UIAlertActionStyleDefault handler:^(UIAlertAction * _) {
        ViewController *s = ws;
        if (!s) return;
        [s onChoosePLMNForSlot:slot anchorView:sender];
    }]];
    [a addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    a.popoverPresentationController.sourceView = sender;
    a.popoverPresentationController.sourceRect = sender.bounds;
    [self presentViewController:a animated:YES completion:nil];
}

- (void)onChoosePLMNForSlot:(NSString *)slot anchorView:(UIView *)anchor {
    NSString *curPlmn = [[NSUserDefaults standardUserDefaults] stringForKey:[NSString stringWithFormat:@"plmn_pref_%@", slot]] ?: @"auto";
    NSString *cType = [eng normalizeCarrierType:[self manualTypeForSlot:slot] forSlot:slot];
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"选择 PLMN 归属域（影响打电话 IMS 注册）"
                                                              message:@"默认“自动”最稳（IMSI 号段≠语音归属域！例如移动 46007/46002 卡语音归属域通常是 46000，照 IMSI 直填会打不了电话）。查驻留 PLMN：拨号输入 *3001#12345#* 后拨打查看 MCC+MNC。"
                                                       preferredStyle:UIAlertControllerStyleActionSheet];
    __weak typeof(self) ws = self;

    // Build entries: @[title, plmnValue, carrierType]
    NSMutableArray *entries = [NSMutableArray array];
    if ([cType isEqualToString:@"unicom"]) {
        [entries addObject:@[@"自动（跟随 SIM 归属域）", @"auto", @"unicom"]];
        [entries addObject:@[@"46001（联通常用归属）", @"46001", @"unicom"]];
        [entries addObject:@[@"46009（09 号段/部分卡）", @"46009", @"unicom"]];
        [entries addObject:@[@"46006", @"46006", @"unicom"]];
        [entries addObject:@[@"46010", @"46010", @"unicom"]];
    } else if ([cType isEqualToString:@"cmcc"]) {
        [entries addObject:@[@"自动（官方默认 mnc000）", @"auto", @"cmcc"]];
        [entries addObject:@[@"46000", @"46000", @"cmcc"]];
        [entries addObject:@[@"46002", @"46002", @"cmcc"]];
        [entries addObject:@[@"46008", @"46008", @"cmcc"]];
        [entries addObject:@[@"46007", @"46007", @"cmcc"]];
    } else if ([cType isEqualToString:@"telecom"]) {
        [entries addObject:@[@"自动（官方默认 mnc011）", @"auto", @"telecom"]];
        [entries addObject:@[@"46011", @"46011", @"telecom"]];
        [entries addObject:@[@"46003", @"46003", @"telecom"]];
        [entries addObject:@[@"46005", @"46005", @"telecom"]];
    } else if ([cType isEqualToString:@"cbn"]) {
        [entries addObject:@[@"46015（广电固定 PLMN，无需切换）", @"auto", @"cbn"]];
    } else {
        [entries addObject:@[@"自动（跟随 SIM 默认）", @"auto", @""]];
        [entries addObject:@[@"联通 46001", @"46001", @"unicom"]];
        [entries addObject:@[@"联通 46009", @"46009", @"unicom"]];
        [entries addObject:@[@"移动 46000", @"46000", @"cmcc"]];
        [entries addObject:@[@"移动 46002", @"46002", @"cmcc"]];
        [entries addObject:@[@"移动 46008", @"46008", @"cmcc"]];
        [entries addObject:@[@"电信 46011", @"46011", @"telecom"]];
    }

    for (NSArray *e in entries) {
        NSString *val = e[1];
        NSString *baseTitle = e[0];
        NSString *display = [val isEqualToString:curPlmn] ? [NSString stringWithFormat:@"%@  ✓", baseTitle] : baseTitle;
        [a addAction:[UIAlertAction actionWithTitle:display style:UIAlertActionStyleDefault handler:^(UIAlertAction * _) {
            ViewController *s = ws;
            if (!s) return;
            [[NSUserDefaults standardUserDefaults] setObject:val forKey:[NSString stringWithFormat:@"plmn_pref_%@", slot]];
            // 若选了具体 PLMN 且当前手动指定了另一家运营商，联动把运营商改到对应家（自动识别时不动 manualType，因该码本身会被 auto 识别）
            NSString *mType = [s manualTypeForSlot:slot];
            NSString *curTypeNow = [s->eng normalizeCarrierType:mType forSlot:slot];
            if (![val isEqualToString:@"auto"] && [(NSString *)e[2] length] > 0 && ![curTypeNow isEqualToString:e[2]]) {
                [s setManualType:e[2] forSlot:slot];
            }
            [[NSUserDefaults standardUserDefaults] synchronize];
            dispatch_async(s->workQueue, ^{
                ViewController *s2 = ws;
                if (!s2) return;
                [s2 refreshBothSlotsReadOnly];
            });
            NSString *tipMsg = [val isEqualToString:@"auto"]
                ? @"已恢复为「自动」归属域。若需要生效，请点「开启 5G/5GA」写入并关机重启。"
                : [NSString stringWithFormat:@"已保存 PLMN %@（写入时加入 SupportedSIMs 并绑定对应号段文件，IMS 归属域保持官方原生，不直拼错误域名）。请点击「开启 5G/5GA」重新写入，完成后【手动关机再开机】测试打电话。", val];
            [s showAlert:@"PLMN 设置已保存" msg:tipMsg];
        }]];
    }
    [a addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    a.popoverPresentationController.sourceView = anchor ?: self.view;
    a.popoverPresentationController.sourceRect = anchor ? anchor.bounds : self.view.bounds;
    [self presentViewController:a animated:YES completion:nil];
}

#pragma mark - 开启 / 恢复 操作流

- (void)setBusyUI:(BOOL)busy {
    _isBusy = busy;
    for (SimCardBox *b in @[_box1, _box2]) {
        b.installBtn.enabled = !busy;
        b.restoreBtn.enabled = !busy;
        b.changeBtn.enabled = !busy;
        b.installBtn.alpha = busy ? 0.5 : 1.0;
        b.restoreBtn.alpha = busy ? 0.5 : 1.0;
        if (!busy) b.progressBox.hidden = YES;
    }
}

- (void)updateProgressOnMainForSlot:(NSString *)slot step:(NSInteger)step total:(NSInteger)total text:(NSString *)text {
    SimCardBox *b = [self boxForSlot:slot];
    if (!b) return;
    b.progressBox.hidden = NO;
    if (total > 0) [b.progressView setProgress:((float)step / (float)total) animated:YES];
    if (text.length) b.progressLabel.text = text;
}

- (void)onInstallTapped:(UIButton *)sender {
    if (_isBusy) return;
    NSString *slot = (sender.tag == 201) ? @"1" : @"2";
    NSString *cType = [eng normalizeCarrierType:[self manualTypeForSlot:slot] forSlot:slot];
    if ([cType isEqualToString:@"unknown"]) {
        [self showAlert:@"未识别该卡运营商" msg:@"SIM 卡暂未上报运营商信息。请点卡片右上角的「更改」手动选择中国移动 / 联通 / 电信 / 广电后再开启。"];
        return;
    }
    NSString *title = [eng carrierTitleForType:cType];
    UIAlertController *a = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"开启卡 %@（%@）5G/5GA？", slot, title]
        message:@"将写入该运营商官方 5G/5GA 参数并自动备份原配置（不改动另一张卡的配置）。\n\n完成后需要【手动关机再开机】生效。"
        preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) ws = self;
    [a addAction:[UIAlertAction actionWithTitle:@"开始开启" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _) {
        if (ws) [ws runInstallSlot:slot type:cType];
    }]];
    [a addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

- (void)onRestoreTapped:(UIButton *)sender {
    if (_isBusy) return;
    NSString *slot = (sender.tag == 301) ? @"1" : @"2";
    NSString *cType = [eng normalizeCarrierType:[self manualTypeForSlot:slot] forSlot:slot];
    NSString *title = [eng carrierTitleForType:cType];
    UIAlertController *a = [UIAlertController alertControllerWithTitle:[NSString stringWithFormat:@"恢复卡 %@ 的原生配置？", slot]
        message:[NSString stringWithFormat:@"将把卡 %@（%@）的软链与运营商配置还原到本工具修改前的备份状态，不会回滚另一张卡的配置内容。\n\n恢复后需要【手动关机再开机】生效。", slot, title ?: @""]
        preferredStyle:UIAlertControllerStyleAlert];
    __weak typeof(self) ws = self;
    [a addAction:[UIAlertAction actionWithTitle:@"恢复本卡" style:UIAlertActionStyleDestructive handler:^(UIAlertAction * _) {
        if (ws) [ws runRestoreSlot:slot type:cType];
    }]];
    [a addAction:[UIAlertAction actionWithTitle:@"取消" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

// 纯自动授权（温和串行重试，不使用 UIDocumentPicker 文件夹选择器，杜绝因文件选择器扩展导致的退桌面）
- (BOOL)ensureAccessAutoForSlot:(NSString *)slot {
    @try {
        if ([eng ensureSystemAccess]) return YES;
        [eng warmHotdogServices];
    } @catch (__unused NSException *ex) {}
    for (int i = 0; i < 6; i++) {
        usleep(1500000); // 1.5s
        __weak typeof(self) ws = self;
        NSString *txt = [NSString stringWithFormat:@"正在自动获取写入权限 (%d/6)…", i + 1];
        dispatch_async(dispatch_get_main_queue(), ^{ [ws updateProgressOnMainForSlot:slot step:i total:6 text:txt]; });
        @try {
            if ([eng ensureSystemAccess]) {
                [eng log:@"✅ 自动获取系统写入权限成功"];
                return YES;
            }
        } @catch (__unused NSException *ex) {}
    }
    return NO;
}

- (void)runInstallSlot:(NSString *)slot type:(NSString *)cType {
    [self setBusyUI:YES];
    _activeSlot = slot;
    [self updateProgressOnMainForSlot:slot step:0 total:5 text:@"正在准备系统权限…"];

    __weak typeof(self) ws = self;
    eng.progressHandler = ^(NSInteger step, NSInteger total, NSString *title) {
        dispatch_async(dispatch_get_main_queue(), ^{
            ViewController *s = ws;
            if (s && s->_isBusy) [s updateProgressOnMainForSlot:slot step:step total:total text:title];
        });
    };

    dispatch_async(workQueue, ^{
        @try {
            BOOL accessOK = [self ensureAccessAutoForSlot:slot];
            if (!accessOK) {
                [eng log:@"❌ 自动获取系统写入权限未通过，未改动任何文件"];
                dispatch_async(dispatch_get_main_queue(), ^{
                    [ws finishBusyAndRefresh];
                    [ws showAlert:@"暂时未获得写入权限" msg:@"系统写入授权暂未通过（未改动任何文件）。\n\n请保持屏幕常亮，退出后台其他占用卡贴通道的 App，稍等 10 秒后重新点「开启 5G/5GA」。若多次失败，可插数据线把日志发给作者排查。"];
                });
                return;
            }
            NSError *err = nil;
            BOOL ok = [eng installForSlot:slot carrierType:cType error:&err];
            NSString *reason = err.localizedDescription ?: @"";
            dispatch_async(dispatch_get_main_queue(), ^{
                [ws finishBusyAndRefresh];
                if (ok) {
                    [ws showAlert:[NSString stringWithFormat:@"卡 %@ 写入成功 ✅", slot]
                              msg:@"5G/5GA 官方配置已写入并读回校验通过（保留原生软链与系统目录正常权限）。\n\n下一步：请【手动关机再开机】（长按电源键+音量键滑动关机，等屏幕全黑 10 秒后再按电源键开机）。开机后等待约 1 分钟，并到「设置 → 蜂窝网络 → 对应卡 → 语音与数据」确认「独立 5G」开关已打开。若开关未刷新，可进「SIM 卡应用程序 → 重启 SIM 卡」一次。\n\n若仍有问题可查看「问题指南」自助排查。"];
                } else {
                    [ws showAlert:@"写入未完成"
                              msg:[NSString stringWithFormat:@"具体原因：%@\n\n如显示已自动恢复原状，则手机配置未被改坏。请先确认签名与提权环境正常、保持 App 在前台亮屏后重试；也可按「问题指南」第 9 条导出日志发给 AI 或作者分析。", reason.length ? reason : @"未知原因"]];
                }
            });
        } @catch (NSException *ex) {
            CBNTraceLog(@"runInstallSlot exception: %@", ex.reason);
            dispatch_async(dispatch_get_main_queue(), ^{
                [ws finishBusyAndRefresh];
                [ws showAlert:@"操作已安全中止" msg:[NSString stringWithFormat:@"捕获异常（未造成闪退）：%@", ex.reason ?: @"未知"]];
            });
        }
    });
}

- (void)runRestoreSlot:(NSString *)slot type:(NSString *)cType {
    [self setBusyUI:YES];
    _activeSlot = slot;
    [self updateProgressOnMainForSlot:slot step:0 total:3 text:@"正在准备恢复权限…"];

    __weak typeof(self) ws = self;
    dispatch_async(workQueue, ^{
        @try {
            BOOL accessOK = [self ensureAccessAutoForSlot:slot];
            if (!accessOK) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    [ws finishBusyAndRefresh];
                    [ws showAlert:@"恢复未执行" msg:@"暂时未获得系统目录写入权限，未做任何改动。请稍等片刻再试。"];
                });
                return;
            }
            dispatch_async(dispatch_get_main_queue(), ^{
                [ws updateProgressOnMainForSlot:slot step:2 total:3 text:@"正在还原本卡配置…"];
            });
            NSError *err = nil;
            BOOL ok = [eng restoreForSlot:slot carrierType:cType error:&err];
            NSString *reason = err.localizedDescription ?: @"";
            dispatch_async(dispatch_get_main_queue(), ^{
                [ws finishBusyAndRefresh];
                if (ok) {
                    [ws showAlert:@"本卡已恢复原生配置 ✅"
                              msg:[NSString stringWithFormat:@"卡 %@ 的软链与运营商配置已还原，另一张卡的配置内容未改动。\n\n请【手动关机再开机】使其生效。", slot]];
                } else {
                    [ws showAlert:@"恢复未完成" msg:(reason.length ? reason : @"未找到本卡对应的写入前备份，或权限未就绪。")];
                }
            });
        } @catch (NSException *ex) {
            CBNTraceLog(@"runRestoreSlot exception: %@", ex.reason);
            dispatch_async(dispatch_get_main_queue(), ^{
                [ws finishBusyAndRefresh];
                [ws showAlert:@"恢复已安全中止" msg:(ex.reason ?: @"未知异常")];
            });
        }
    });
}

- (void)finishBusyAndRefresh {
    eng.progressHandler = nil;
    [self setBusyUI:NO];
    __weak typeof(self) ws = self;
    dispatch_async(workQueue, ^{
        if (ws) [ws refreshBothSlotsReadOnly];
    });
}

- (void)showAlert:(NSString *)title msg:(NSString *)msg {
    UIAlertController *a = [UIAlertController alertControllerWithTitle:title message:msg preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"好" style:UIAlertActionStyleDefault handler:nil]];
    [self presentViewController:a animated:YES completion:nil];
}

#pragma mark - 问题指南 / 日志 / 赞赏

- (void)onOpenLogs {
    [self.navigationController pushViewController:[[LogsViewController alloc] init] animated:YES];
}

- (void)onOpenDonate {
    [self.navigationController pushViewController:[[DonateViewController alloc] init] animated:YES];
}

- (UIImageView *)makeHomeQrViewForName:(NSString *)name tag:(NSInteger)tag {
    NSString *p = [[NSBundle mainBundle] pathForResource:name ofType:@"jpg"];
    UIImage *img = p ? [UIImage imageWithContentsOfFile:p] : nil;
    UIImageView *iv = [[UIImageView alloc] initWithImage:img];
    iv.tag = tag;
    iv.contentMode = UIViewContentModeScaleAspectFit;
    iv.backgroundColor = [UIColor whiteColor];
    iv.layer.cornerRadius = 10;
    iv.clipsToBounds = YES;
    iv.layer.borderWidth = 0.5;
    iv.layer.borderColor = [UIColor colorWithWhite:0.88 alpha:1].CGColor;
    iv.translatesAutoresizingMaskIntoConstraints = NO;
    iv.userInteractionEnabled = YES;
    [iv addGestureRecognizer:[[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onSaveDonateGesture:)]];
    return iv;
}

- (void)onSaveDonateBtn:(UIButton *)sender {
    [self saveDonateImageToAlbumForKind:sender.tag];
}

- (void)onSaveDonateGesture:(UILongPressGestureRecognizer *)gr {
    if (gr.state == UIGestureRecognizerStateBegan) {
        [self saveDonateImageToAlbumForKind:gr.view.tag];
    }
}

- (void)saveDonateImageToAlbumForKind:(NSInteger)kind {
    NSString *name = (kind == 2) ? @"donate_wechat_qr" : @"donate_qr";
    NSString *p = [[NSBundle mainBundle] pathForResource:name ofType:@"jpg"];
    UIImage *img = p ? [UIImage imageWithContentsOfFile:p] : nil;
    if (!img) { [self showAlert:@"提示" msg:@"未找到收款码图片"]; return; }
    SEL cb = (kind == 2) ? @selector(donateWxSaved:didFinishSavingWithError:contextInfo:) : @selector(donateAliSaved:didFinishSavingWithError:contextInfo:);
    UIImageWriteToSavedPhotosAlbum(img, self, cb, NULL);
}

- (void)donateAliSaved:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error) [self showAlert:@"保存未成功" msg:[error localizedDescription] ?: @"请检查照片写入权限"];
    else [self showAlert:@"已保存到相册" msg:@"支付宝收款码已存入相册，可在支付宝「扫一扫」中识别。"];
}

- (void)donateWxSaved:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void *)contextInfo {
    if (error) [self showAlert:@"保存未成功" msg:[error localizedDescription] ?: @"请检查照片写入权限"];
    else [self showAlert:@"已保存到相册" msg:@"微信收款码已存入相册，可在微信「扫一扫」中识别。"];
}

- (void)onOpenGuide {
    NSString *g = @"# 问题指南\n\n"
        "## 1. 点「开启 5G/5GA」后必做的一步\n"
        "写入完成后必须【手动关机再开机】：长按电源键+音量键，滑动关机；等屏幕完全变黑约 10 秒后，再按电源键开机。\n"
        "只开关飞行模式或重启 SIM 卡不会重读运营商配置，往往不生效或很快掉回 4G。\n\n"
        "## 2. 开机后信号栏怎么设置？（含「独立 5G」开关）\n"
        "打开「设置 → 蜂窝网络 → 点对应的那张卡 → 蜂窝数据选项（语音与数据）」，选择「启用 5G」，并把页面里的「独立 5G」开关打开（本版已真实把 Show5GStandaloneSwitch 写入为开启；若未刷新可点卡贴「重启 SIM 卡」。「独立 5G 语音/VoNR」保持运营商官方原值不强开，避免双卡下 VoNR 呼叫异常掉信号）。\n"
        "开机后请给手机 1～2 分钟完成网络注册，再看右上角图标。\n\n"
        "## 3. 联通/电信没有独立 5G（SA）？或没有 5GA、掉回 4G？\n"
        "• 先确认开关：苹果官方配置默认隐藏「独立 5G」开关，本版开启时已把开关设为显示。请去上面第 2 条的位置确认「独立 5G」开关处于打开状态（不要手动关掉它）。\n"
        "• 开关打开了仍只有 4G 或普通 5G（NSA）：最常见原因是【卡贴当前处于 TMSI 解锁模式】。TMSI 模式借道激活，运营商核心网只允许 4G 和非独立 5G（NSA），做不了独立 5G（SA）鉴权。请进「设置 → 蜂窝网络 → SIM 卡应用程序」（卡贴菜单）查看当前解锁模式，若卡贴支持，切换为 IMSI 解锁或 QPE（或卡贴说明中支持 SA 的模式）重新解锁后再试。\n"
        "• 5GA（5G-Advanced）还需当地基站开通对应运营商的 5GA 频段（例如移动 n41 / n79 多载波聚合）且信号良好；当地只有普通 5G 覆盖时显示 5G 属正常。联通/电信 SA 也受当地基站与核心网策略影响。\n"
        "• 【App 显示「已开启 5G/5GA」右上角却一直是 LTE（4G）？】v1.3.6 恢复 1.3.1 稳定策略：不强行改动 CarrierLab.bundle 等卡贴承载软链（不同卡贴解锁环境依赖不同承载，强改反而会导致联通等运营商掉 LTE），并开启目录防回写锁防止配置被系统/卡贴回写。若掉 LTE：①确认已【手动关机再开机】；②若您正依赖 CarrierLab.bundle 做解锁，请先在本 App 点「恢复配置」回到最初原生状态并重启，再用卡贴菜单重新解锁后开启；③切勿混用 LockIPCC 的「重新刷入」去覆盖 PRI（会把版本刷回 6.0.161 并改掉相对路径，引发掉 4G）。\n\n"
        "## 4. 某张卡突然「无服务」怎么办？\n"
        "• 第一步：设置 → 蜂窝网络 → 点那张卡 → 关闭再打开「启用此号码」。\n"
        "• 第二步：若进卡贴菜单操作无反应，先点本卡「恢复配置」解除目录防回写锁，再进「设置 → 蜂窝网络 → SIM 卡应用程序」点一次「重启 SIM 卡」，等 10～20 秒。\n"
        "• 仍不行：重启手机让系统还原网络状态。\n\n"
        "## 5. 打不了电话（或电话和上网同时不能用）怎么办？\n"
        "• 原理：上网走数据 APN，打电话需注册到运营商 IMS 语音网。各运营商归属域规则不同：移动统一为 mnc000（ims.mnc000.mcc460.3gppnetwork.org），绝不能按 IMSI 号段直拼 mnc007/mnc002（否则打不了电话）；联通和电信的归属域则按号段区分（如联通 46001 对应 mnc001、46009 对应 mnc009，电信 46003 对应 mnc003）。本版对移动保留官方 mnc000 不动，对联通/电信恢复 1.3.1 验证稳定的按号段对齐 IMSConfig.SIM 写法，并完整保留官方 Voice/Signaling/Media 信令参数。\n"
        "• 怎么查自己的 PLMN：打开拨号键盘输入 *3001#12345#* 并拨打，进入场测（Field Test）页面，找到 MCC+MNC（或 RPLMN / PLMN）字段，连起来就是 5 位 PLMN 码（如 46009）。双卡用户请确认场测里选的是对应那张卡（或先只插这一张卡查看最准）。\n"
        "• 切换方法：点本卡右上角蓝色「更改 ▾」→「PLMN 归属域」。先试「自动」（最稳，按本卡真实 SIM 号段匹配），不行再手动切换：联通可在 46001 / 46009 等号段间试，电信按您卡的真实号段（如 46003 / 46005 等，先用拨号键盘 *3001#12345#* 查准）选择。手动 PLMN 只调整写入参数，不会强行改动您的软链指向。\n"
        "• 【移动用户特别注意】：移动语音归属域（IMS CarrierDomain）统一是 mnc000.mcc460（对应 46000）！即使你用电脑查到 SIM 的 IMSI 号段是 46007 / 46002 / 46004，也不要直接填成 46007 归属域（mnc007 域名核心网常拒注，会越改越打不了电话）——移动请选「自动」或手动选 46000。\n"
        "• 【恢复后系统显示成中国电信？】说明第一次安装本工具时拍的初始软链快照就指向了当时的包（例如卡贴当时指向的运营商包），恢复配置严格按原快照原样还原，不做额外纠偏。请先在卡贴菜单（SIM 卡应用程序）里确认卡 1/卡 2 设定的运营商是否正确并「重启 SIM 卡」，再手动关机重启；也可在「设置 → 蜂窝网络」手动开关一次该卡号码。\n"
        "• 注意：若 SIM 卡内置了 ISIM 身份模块或受卡贴语音策略限制，改 PLMN 可能不生效；也请确认号码已开通 VoLTE 高清通话。\n"
        "• 【连上网也不行、换遍 PLMN 都没用？】PLMN 归属域只管语音注册，管不了数据上网！电话和网一起断请按顺序查：\n"
        "1）先开「数据漫游」：设置 → 蜂窝网络 → 点这张卡 → 打开「数据漫游」开关，开关一次飞行模式（有锁机卡贴常被判成漫游，不开漫游会直接断数据）。\n"
        "2）排除卡本身停机或卡贴假信号：把 SIM 卡插到普通手机上看能否上网打电话（若也不行是欠费或运营商风控停机）；或进「SIM 卡应用程序」卡贴菜单点一次「重启 SIM 卡」。\n"
        "3）测试原生环境：回本 App 对本卡点「恢复配置」→ 手动关机再开机，先别开启 5GA，看原生状态下能否恢复。若原生正常再重新点「自动」开启（v1.3.6 不改动任何现存软链，只写入本运营商 Overlay 参数并开启防回写锁）。\n\n"
        "## 6. 四家运营商方案与安全说明\n"
        "• 广电：沿用已验证的官方 6.2.162 PRI + 广电官方配置流程。\n"
        "• 移动 / 联通 / 电信：v1.3.6 回归 1.3.1 稳定基线——已存在的软链一律不动（不合并双软链、不强改 CarrierLab.bundle 等卡贴承载），使用官方 74.0.2 纯净参数挂载官方 6.2.162 PRI（DerPri 版本与 6 层 ../ 路径写后真实读回校验）；默认显示「独立 5G」开关，VoNR 保持官方原值不强开；恢复 0555 + uchg 目录防回写锁防止配置被系统回写；双卡严格槽位识别，只写属于本运营商的已存在 Overlay 文件，绝不串写另一张卡或凭空新建文件。\n"
        "• 所有写入前都会自动备份原文件；任何一步写入失败会自动回滚到写入前状态。\n"
        "• 「恢复配置」只还原当前这一张卡的软链与配置文件，不会把另一张卡的配置内容回滚掉。\n\n"
        "## 7. 卡贴菜单改不动配置？\n"
        "开启后会开启目录防回写锁（防止系统把 5GA 配置刷掉）。如果要用卡贴菜单切运营商、切解锁模式或重新解锁，先在本 App 对那张卡点「恢复配置」，再进卡贴菜单操作。\n\n"
        "## 8. 签名到期了，5GA 会失效吗？\n"
        "不会。配置已经写进手机系统运营商目录，App 过期打不开也不影响 5G/5GA。只有想重新写入或恢复时，才需要重新签名安装（同包名覆盖安装，原备份不丢）。\n\n"
        "## 9. 把日志交给 AI 自动分析（手机直接发 / 电脑 AI 自动读取）\n"
        "方式一：不用电脑，直接在手机上发给 AI（最简单）\n"
        "1. 回本 App 主页右上角点「日志」→ 点「生成体检」（生成配置体检报告）。\n"
        "2. 打开 iPhone 自带的「文件」App → 底部「浏览」→「我的 iPhone」→「5GA助手」文件夹（若覆盖安装后仍显示旧名「运营商5GA助手」或「广电5GA助手」，点那个也是同一个）。\n"
        "3. 长按里面的 deep_diag_latest.txt（体检报告）和 engine_log.txt（运行日志）→ 点「分享」，直接发给你的 AI（如豆包），让 AI 帮你分析失败原因。\n\n"
        "方式二：数据线连电脑，让你自己的 AI 自动读取与诊断\n"
        "1. 数据线连接手机与电脑，手机点「信任此电脑」；保持本 App 打开在前台亮屏（不要锁屏或切后台）。\n"
        "2. 把下面整段提示词复制发给你电脑上的 AI 助手（也可以直接点本页右上角分享按钮把本篇指南发给电脑上的 AI，让它按第 9 条执行）：\n"
        "【提示词开始】\n"
        "请通过 USB 帮我读取并分析 iPhone 上「5GA助手」App 的日志，排查 5G/5GA 或通话问题。\n"
        "1. App 的 Bundle ID 是 com.cbn5g.helper.orbitb7636514。请检查并使用 pymobiledevice3（如未安装请自行安装）通过 house_arrest 访问该 App 的 Documents 目录（例如 python3 -m pymobiledevice3 apps pull com.cbn5g.helper.orbitb7636514 Documents/engine_log.txt ./engine_log.txt），拉取 engine_log.txt（完整运行日志）和 deep_diag_latest.txt（配置体检报告）。\n"
        "2. App 在前台运行时会每约 1.2 秒轮询 Documents/task.json。你可以写入 JSON 指令后读取 Documents/result.json 获取结果：\n"
        "- 生成并读取体检报告：{\"id\":\"唯一随机ID\",\"op\":\"diag\",\"grant\":true}（执行后 deep_diag_latest.txt 和 result.json 的 report_text 都会更新）。\n"
        "- 查询某卡状态：{\"id\":\"唯一随机ID\",\"op\":\"status\",\"slot\":\"1\",\"grant\":true}（slot 填 \"1\" 或 \"2\"）。\n"
        "- result.json 中除 report_text 外还包含 recent_logs（本次指令新增日志）和 error 字段。\n"
        "3. 安全边界：未经我明确确认，禁止下发 install 或 restore 写入/恢复类指令（也不要擅自写入 carrier_type 或 plmn 参数覆盖）。只做只读读取和 diag/status 诊断，分析完把原因和建议告诉我，由我手动在手机上操作。\n"
        "【提示词结束】\n"
        "如果电脑不方便装工具，也可以直接用方式一，在手机「文件」App 里把两个日志文件发给你手机上的 AI。";
    [self.navigationController pushViewController:[[TextDetailViewController alloc] initWithTitle:@"问题指南" reportText:g] animated:YES];
}

@end
