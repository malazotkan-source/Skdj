#import "Y7Config.h"

@implementation Y7Config
@synthesize levelValue, powerBonus, aimAccuracy;

+ (instancetype)shared {
    static Y7Config *o = nil;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        o = [Y7Config new];
        [o load];
    });
    return o;
}

- (instancetype)init {
    if ((self = [super init])) {
        // defaults
        _menuEnabled  = YES;
        _introSplash  = YES;
        _antiBan      = YES;
        _hideTraces   = YES;
        _guideLong    = NO;
        _powerBonus   = 1.0;
        _aimAccuracy  = 0.75;
        _levelValue   = 60;
    }
    return self;
}

- (void)load {
    NSDictionary *d = [[NSUserDefaults standardUserDefaults] dictionaryForKey:@"Y7KRD_SETTINGS"];
    if (!d.count) return;
    NSArray *bools = @[@"menuEnabled",@"autoPlay",@"aimAssist",@"guideLong",@"showAngles",
                       @"vipBadge",@"unlockSkins",@"unlockCues",@"levelSpoof",
                       @"antiBan",@"hideTraces",@"introSplash",@"fastRestart"];
    for (NSString *k in bools) {
        if (d[k]) [self setValue:@([d[k] boolValue]) forKey:k];
    }
    if (d[@"levelValue"])  levelValue  = [d[@"levelValue"] integerValue];
    if (d[@"powerBonus"])  powerBonus  = [d[@"powerBonus"] doubleValue];
    if (d[@"aimAccuracy"]) aimAccuracy = [d[@"aimAccuracy"] doubleValue];
}

- (void)save {
    NSDictionary *d = @{
        @"menuEnabled": @(self.menuEnabled),
        @"autoPlay":    @(self.autoPlay),
        @"aimAssist":   @(self.aimAssist),
        @"guideLong":   @(self.guideLong),
        @"showAngles":  @(self.showAngles),
        @"vipBadge":    @(self.vipBadge),
        @"unlockSkins": @(self.unlockSkins),
        @"unlockCues":  @(self.unlockCues),
        @"levelSpoof":  @(self.levelSpoof),
        @"antiBan":     @(self.antiBan),
        @"hideTraces":  @(self.hideTraces),
        @"introSplash": @(self.introSplash),
        @"fastRestart": @(self.fastRestart),
        @"levelValue":  @(self.levelValue),
        @"powerBonus":  @(self.powerBonus),
        @"aimAccuracy": @(self.aimAccuracy)
    };
    [[NSUserDefaults standardUserDefaults] setObject:d forKey:@"Y7KRD_SETTINGS"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
