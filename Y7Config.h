// Y7 KRD — settings store
#import <Foundation/Foundation.h>

@interface Y7Config : NSObject

@property (nonatomic, assign) BOOL  menuEnabled;     // menu button visible
@property (nonatomic, assign) BOOL  autoPlay;        // auto shot
@property (nonatomic, assign) BOOL  aimAssist;       // ghost guideline
@property (nonatomic, assign) BOOL  guideLong;       // very long guideline
@property (nonatomic, assign) BOOL  showAngles;      // angle numbers on table
@property (nonatomic, assign) BOOL  vipBadge;        // Y7 KRD VIP banner
@property (nonatomic, assign) BOOL  unlockSkins;     // local skin unlock
@property (nonatomic, assign) BOOL  unlockCues;      // local cue unlock
@property (nonatomic, assign) BOOL  levelSpoof;      // fake level/rank
@property (nonatomic, assign) BOOL  antiBan;         // detection hiding
@property (nonatomic, assign) BOOL  hideTraces;      // hide jailbreak traces
@property (nonatomic, assign) BOOL  introSplash;     // Y7 KRD intro on launch
@property (nonatomic, assign) BOOL  fastRestart;     // skip loading movies

@property (nonatomic, assign) NSInteger levelValue;  // value used by levelSpoof
@property (nonatomic, assign) CGFloat   powerBonus;  // 1.0 .. 2.0 cue power
@property (nonatomic, assign) CGFloat   aimAccuracy; // 0.0 .. 1.0 assist strength

+ (instancetype)shared;
- (void)save;
- (void)load;

@end
