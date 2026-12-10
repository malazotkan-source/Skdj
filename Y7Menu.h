// Y7 KRD — floating mod menu
#import <UIKit/UIKit.h>

@interface Y7Menu : NSObject
+ (instancetype)shared;
- (void)show;
- (void)hide;
- (void)setBubbleVisible:(BOOL)v;
@end
