// Y7 KRD — main tweak entry point
#import <UIKit/UIKit.h>
#import <substrate.h>
#import "Y7Config.h"
#import "Y7Menu.h"
#import "Y7IL2CPP.h"
#import "Y7Bridge.h"

#define Y7_RED [UIColor colorWithRed:0.86 green:0.09 blue:0.12 alpha:1.0]

static UIWindow *Y7KeyWindow(void) {
    UIWindow *win = nil;
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
            if (scene.activationState == UISceneActivationStateForegroundActive &&
                [scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                for (UIWindow *w in windowScene.windows) {
                    if (w.isKeyWindow) {
                        win = w;
                        break;
                    }
                }
                if (!win && windowScene.windows.count > 0) {
                    win = windowScene.windows.firstObject;
                }
                if (win) break;
            }
        }
    }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
    if (!win) {
        win = UIApplication.sharedApplication.keyWindow;
    }
#pragma clang diagnostic pop
    return win;
}

#pragma mark - intro splash

static void Y7ShowSplash(void) {
    UIWindow *key = Y7KeyWindow();
    if (!key) return;

    UIView *s = [[UIView alloc] initWithFrame:key.bounds];
    s.backgroundColor = [UIColor colorWithRed:0.04 green:0.04 blue:0.05 alpha:1.0];
    s.alpha = 0.0;

    UILabel *brand = [[UILabel alloc] initWithFrame:CGRectMake(0, key.bounds.size.height / 2 - 60,
                                                              key.bounds.size.width, 70)];
    brand.text = @"Y7 KRD";
    brand.textAlignment = NSTextAlignmentCenter;
    brand.textColor = Y7_RED;
    brand.font = [UIFont systemFontOfSize:54 weight:UIFontWeightHeavy];
    brand.layer.shadowColor = Y7_RED.CGColor;
    brand.layer.shadowOpacity = 0.9;
    brand.layer.shadowRadius = 22;
    brand.layer.shadowOffset = CGSizeZero;
    [s addSubview:brand];

    UILabel *sub = [[UILabel alloc] initWithFrame:CGRectMake(0, key.bounds.size.height / 2 + 12,
                                                            key.bounds.size.width, 24)];
    sub.text = @"8 BALL POOL  •  VIP EDITION";
    sub.textAlignment = NSTextAlignmentCenter;
    sub.textColor = [UIColor colorWithWhite:0.75 alpha:1.0];
    sub.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    [s addSubview:sub];

    UIView *line = [[UIView alloc] initWithFrame:CGRectMake(key.bounds.size.width / 2 - 45,
                                                          key.bounds.size.height / 2 + 46, 90, 3)];
    line.backgroundColor = Y7_RED;
    line.layer.cornerRadius = 1.5;
    [s addSubview:line];

    [key addSubview:s];

    [UIView animateWithDuration:0.45 animations:^{ s.alpha = 1.0; } completion:^(BOOL f) {
        [UIView animateWithDuration:0.6 delay:2.2 options:0 animations:^{
            s.alpha = 0.0;
            brand.transform = CGAffineTransformMakeScale(1.08, 1.08);
        } completion:^(BOOL f2) {
            [s removeFromSuperview];
        }];
    }];
}

#pragma mark - VIP badge overlay

static void Y7ShowBadge(void) {
    UIWindow *key = Y7KeyWindow();
    if (!key) return;
    static UILabel *badge = nil;
    if (badge) return;

    UILabel *l = [[UILabel alloc] initWithFrame:CGRectMake(10, key.safeAreaInsets.top + 6, 96, 22)];
    l.text = @"Y7 KRD  VIP";
    l.textAlignment = NSTextAlignmentCenter;
    l.textColor = UIColor.whiteColor;
    l.font = [UIFont systemFontOfSize:10 weight:UIFontWeightHeavy];
    l.backgroundColor = Y7_RED;
    l.layer.cornerRadius = 11;
    l.clipsToBounds = YES;
    l.userInteractionEnabled = NO;
    [key addSubview:l];
    badge = l;
}

#pragma mark - boot

__attribute__((constructor)) static void Y7Init(void) {
    NSLog(@"[Y7KRD] loaded — build %s %s", __DATE__, __TIME__);

    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIApplicationDidFinishLaunchingNotification
                    object:nil
                     queue:[NSOperationQueue mainQueue]
                usingBlock:^(NSNotification *note) {

        Y7Config *c = [Y7Config shared];

        // give Unity time to boot before touching anything
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            if (c.menuEnabled) [[Y7Menu shared] show];
            if (c.introSplash) Y7ShowSplash();
            if (c.vipBadge)    Y7ShowBadge();
        });

        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(6.0 * NSEC_PER_SEC)),
                       dispatch_get_main_queue(), ^{
            Y7BridgeInstall();
        });
    }];
}
