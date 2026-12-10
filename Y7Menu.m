// Y7 KRD — floating mod menu (dark / red theme)
#import "Y7Menu.h"
#import "Y7Config.h"
#import "Y7IL2CPP.h"
#import <objc/runtime.h>

#define Y7_RED   [UIColor colorWithRed:0.86 green:0.09 blue:0.12 alpha:1.0]
#define Y7_DARK  [UIColor colorWithRed:0.07 green:0.07 blue:0.08 alpha:0.97]
#define Y7_ROW   [UIColor colorWithRed:0.13 green:0.13 blue:0.15 alpha:1.0]
#define Y7_DIM   [UIColor colorWithWhite:0.72 alpha:1.0]

@interface Y7SwitchRow : UIView
@property (nonatomic, strong) UILabel *lbl;
@property (nonatomic, strong) UISwitch *sw;
+ (instancetype)row:(NSString *)title key:(NSString *)key cfg:(Y7Config *)cfg;
@end

@implementation Y7SwitchRow
+ (instancetype)row:(NSString *)title key:(NSString *)key cfg:(Y7Config *)cfg {
    Y7SwitchRow *r = [[Y7SwitchRow alloc] initWithFrame:CGRectMake(0, 0, 300, 44)];
    r.backgroundColor = Y7_ROW;
    r.layer.cornerRadius = 10;
    r.lbl = [[UILabel alloc] initWithFrame:CGRectMake(12, 0, 210, 44)];
    r.lbl.text = title;
    r.lbl.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    r.lbl.textColor = UIColor.whiteColor;
    [r addSubview:r.lbl];

    UISwitch *sw = [[UISwitch alloc] initWithFrame:CGRectMake(228, 7, 51, 31)];
    sw.onTintColor = Y7_RED;
    sw.on = [[cfg valueForKey:key] boolValue];
    sw.tag = 1000;
    objc_setAssociatedObject(sw, "y7key", key, OBJC_ASSOCIATION_RETAIN);
    [sw addTarget:r action:@selector(toggled:) forControlEvents:UIControlEventValueChanged];
    [r addSubview:sw];
    r.sw = sw;
    return r;
}
- (void)toggled:(UISwitch *)sw {
    NSString *key = objc_getAssociatedObject(sw, "y7key");
    if (!key) return;
    [[Y7Config shared] setValue:@(sw.isOn) forKey:key];
    [[Y7Config shared] save];
    NSLog(@"[Y7KRD] %@ = %d", key, sw.isOn);
}
@end

@interface Y7Menu () <UIGestureRecognizerDelegate>
@property (nonatomic, strong) UIWindow *win;
@property (nonatomic, strong) UIView *bubble;
@property (nonatomic, strong) UIView *panel;
@property (nonatomic, strong) UIScrollView *scroll;
@property (nonatomic, assign) BOOL open;
@end

@implementation Y7Menu

+ (instancetype)shared {
    static Y7Menu *o; static dispatch_once_t once;
    dispatch_once(&once, ^{ o = [Y7Menu new]; });
    return o;
}

- (void)show {
    if (self.win) { self.win.hidden = NO; return; }
    UIWindow *w = [[UIWindow alloc] initWithFrame:[UIScreen mainScreen].bounds];
    w.windowLevel = UIWindowLevelAlert + 100;
    w.backgroundColor = UIColor.clearColor;
    w.rootViewController = [UIViewController new];
    w.rootViewController.view.backgroundColor = UIColor.clearColor;
    self.win = w;

    [self buildBubble];
    [w.rootViewController.view addSubview:self.bubble];
    [self buildPanel];
    [w.rootViewController.view addSubview:self.panel];
    self.panel.hidden = YES;
    w.hidden = NO;
}

- (void)hide { self.win.hidden = YES; }

- (void)setBubbleVisible:(BOOL)v { self.bubble.hidden = !v; }

- (void)buildBubble {
    CGFloat s = 54;
    CGRect f = CGRectMake([UIScreen mainScreen].bounds.size.width - s - 12, 120, s, s);
    UIView *b = [[UIView alloc] initWithFrame:f];
    b.backgroundColor = Y7_RED;
    b.layer.cornerRadius = s / 2;
    b.layer.shadowColor = Y7_RED.CGColor;
    b.layer.shadowOpacity = 0.7;
    b.layer.shadowRadius = 10;
    b.layer.borderWidth = 1.5;
    b.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.35].CGColor;

    UILabel *l = [[UILabel alloc] initWithFrame:b.bounds];
    l.text = @"Y7";
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = UIColor.whiteColor;
    l.font = [UIFont systemFontOfSize:20 weight:UIFontWeightHeavy];
    [b addSubview:l];

    b.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(togglePanel)];
    [b addGestureRecognizer:tap];
    UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(dragBubble:)];
    [b addGestureRecognizer:pan];
    self.bubble = b;
}

- (void)dragBubble:(UIPanGestureRecognizer *)g {
    CGPoint p = [g translationInView:self.win.rootViewController.view];
    CGPoint c = CGPointMake(self.bubble.center.x + p.x, self.bubble.center.y + p.y);
    self.bubble.center = c;
    [g setTranslation:CGPointZero inView:self.win.rootViewController.view];
}

- (void)togglePanel {
    self.open = !self.open;
    self.panel.hidden = !self.open;
}

- (UILabel *)label:(NSString *)t size:(CGFloat)s color:(UIColor *)c bold:(BOOL)b {
    UILabel *l = [UILabel new];
    l.text = t;
    l.textColor = c;
    l.font = b ? [UIFont systemFontOfSize:s weight:UIFontWeightHeavy]
               : [UIFont systemFontOfSize:s weight:UIFontWeightRegular];
    return l;
}

- (UIView *)divider {
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 300, 1)];
    v.backgroundColor = [UIColor colorWithWhite:1 alpha:0.10];
    return v;
}

- (void)buildPanel {
    CGFloat W = 320, H = 480;
    CGRect scr = [UIScreen mainScreen].bounds;
    UIView *p = [[UIView alloc] initWithFrame:CGRectMake((scr.size.width - W) / 2,
                                                        (scr.size.height - H) / 2, W, H)];
    p.backgroundColor = Y7_DARK;
    p.layer.cornerRadius = 18;
    p.layer.borderWidth = 1;
    p.layer.borderColor = [UIColor colorWithWhite:1 alpha:0.12].CGColor;
    p.layer.shadowColor = UIColor.blackColor.CGColor;
    p.layer.shadowOpacity = 0.6;
    p.layer.shadowRadius = 18;
    p.clipsToBounds = NO;

    // header
    UIView *head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, W, 62)];
    head.backgroundColor = Y7_RED;
    head.layer.cornerRadius = 18;
    head.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    [p addSubview:head];

    UILabel *t1 = [self label:@"Y7 KRD" size:20 color:UIColor.whiteColor bold:YES];
    t1.frame = CGRectMake(16, 12, 200, 24);
    [head addSubview:t1];
    UILabel *t2 = [self label:@"8 BALL POOL  •  VIP" size:11 color:[UIColor colorWithWhite:1 alpha:0.85] bold:NO];
    t2.frame = CGRectMake(16, 34, 220, 16);
    [head addSubview:t2];

    UIButton *close = [UIButton buttonWithType:UIButtonTypeSystem];
    close.frame = CGRectMake(W - 46, 14, 34, 34);
    [close setTitle:@"✕" forState:UIControlStateNormal];
    [close setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    close.titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    [close addTarget:self action:@selector(togglePanel) forControlEvents:UIControlEventTouchUpInside];
    [head addSubview:close];

    // scroll body
    UIScrollView *sc = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 62, W, H - 62)];
    sc.showsVerticalScrollIndicator = YES;
    [p addSubview:sc];
    self.scroll = sc;

    Y7Config *cfg = [Y7Config shared];
    NSArray *rows = @[
        @[@"Auto Play", @"autoPlay"],
        @[@"Aim Assist (guideline)", @"aimAssist"],
        @[@"Long Guideline", @"guideLong"],
        @[@"Show Angles", @"showAngles"],
        @[@"VIP Badge — Y7 KRD", @"vipBadge"],
        @[@"Unlock Skins (local)", @"unlockSkins"],
        @[@"Unlock Cues (local)", @"unlockCues"],
        @[@"Level / Rank Spoof", @"levelSpoof"],
        @[@"Anti-Ban (hide mod)", @"antiBan"],
        @[@"Hide Jailbreak Traces", @"hideTraces"],
        @[@"Intro Splash Y7 KRD", @"introSplash"],
        @[@"Skip Loading Movies", @"fastRestart"],
        @[@"Show Menu Button", @"menuEnabled"]
    ];

    CGFloat y = 12;
    for (NSArray *r in rows) {
        Y7SwitchRow *row = [Y7SwitchRow row:r[0] key:r[1] cfg:cfg];
        row.frame = CGRectMake(10, y, W - 20, 44);
        [sc addSubview:row];
        y += 50;
    }

    // power slider
    UILabel *pl = [self label:@"Cue Power  x1.0" size:13 color:Y7_DIM bold:NO];
    pl.frame = CGRectMake(16, y + 6, 260, 18);
    [sc addSubview:pl];
    UISlider *ps = [[UISlider alloc] initWithFrame:CGRectMake(14, y + 24, W - 28, 30)];
    ps.minimumValue = 1.0; ps.maximumValue = 2.0; ps.value = cfg.powerBonus;
    ps.minimumTrackTintColor = Y7_RED;
    ps.tag = 2001;
    [ps addTarget:self action:@selector(powerChanged:) forControlEvents:UIControlEventValueChanged];
    [sc addSubview:ps];
    y += 62;

    UILabel *al = [self label:@"Assist Strength  75%" size:13 color:Y7_DIM bold:NO];
    al.frame = CGRectMake(16, y + 6, 260, 18);
    [sc addSubview:al];
    UISlider *as = [[UISlider alloc] initWithFrame:CGRectMake(14, y + 24, W - 28, 30)];
    as.minimumValue = 0.0; as.maximumValue = 1.0; as.value = cfg.aimAccuracy;
    as.minimumTrackTintColor = Y7_RED;
    as.tag = 2002;
    [as addTarget:self action:@selector(aimChanged:) forControlEvents:UIControlEventValueChanged];
    [sc addSubview:as];
    y += 66;

    UIButton *dump = [UIButton buttonWithType:UIButtonTypeSystem];
    dump.frame = CGRectMake(14, y, W - 28, 40);
    dump.backgroundColor = Y7_ROW;
    dump.layer.cornerRadius = 10;
    [dump setTitle:@"Dump Classes (find method names)" forState:UIControlStateNormal];
    [dump setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    dump.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [dump addTarget:self action:@selector(dumpClasses) forControlEvents:UIControlEventTouchUpInside];
    [sc addSubview:dump];
    y += 52;

    UILabel *foot = [self label:@"by Y7 KRD  •  v1.0.0" size:11 color:[UIColor colorWithWhite:0.45 alpha:1] bold:NO];
    foot.textAlignment = NSTextAlignmentCenter;
    foot.frame = CGRectMake(0, y, W, 18);
    [sc addSubview:foot];
    y += 28;

    sc.contentSize = CGSizeMake(W, y);
    self.panel = p;
}

- (void)powerChanged:(UISlider *)s {
    Y7Config *c = [Y7Config shared];
    c.powerBonus = s.value;
    [c save];
    for (UIView *v in self.scroll.subviews) {
        if ([v isKindOfClass:[UILabel class]]) {
            UILabel *l = (UILabel *)v;
            if ([l.text hasPrefix:@"Cue Power"])
                l.text = [NSString stringWithFormat:@"Cue Power  x%.1f", s.value];
        }
    }
}

- (void)aimChanged:(UISlider *)s {
    Y7Config *c = [Y7Config shared];
    c.aimAccuracy = s.value;
    [c save];
    for (UIView *v in self.scroll.subviews) {
        if ([v isKindOfClass:[UILabel class]]) {
            UILabel *l = (UILabel *)v;
            if ([l.text hasPrefix:@"Assist Strength"])
                l.text = [NSString stringWithFormat:@"Assist Strength  %d%%", (int)(s.value * 100)];
        }
    }
}

- (void)dumpClasses {
    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    NSString *p = [docs stringByAppendingPathComponent:@"y7krd_classes.txt"];
    Y7DumpClassNames(p);
    UIAlertController *a = [UIAlertController alertControllerWithTitle:@"Y7 KRD"
                                                              message:[NSString stringWithFormat:@"Dumped to:\n%@", p]
                                                       preferredStyle:UIAlertControllerStyleAlert];
    [a addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:nil]];
    [self.win.rootViewController presentViewController:a animated:YES completion:nil];
}

@end
