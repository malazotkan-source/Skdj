// Y7 KRD — game-logic hooks (Unity / IL2CPP)
//
// Every hook below resolves its target BY NAME at runtime. If a name does not
// exist in your build, that single hook is skipped and the rest still install --
// no crash, no freeze.
//
// finding the real names for your version:
//   1) open the menu in game -> "Dump Classes" -> writes Documents/y7krd_classes.txt
//   2) copy that file out (Filza / iMazing / AFC2) and grep for Shot / Ball / Profile
//   3) put the real class+method names into the tables below and rebuild
//
// The three tables you will normally touch: Y7_LEVEL, Y7_SKIN, Y7_POWER.

#import <Foundation/Foundation.h>
#import <substrate.h>
#import <UIKit/UIKit.h>
#import "Y7Config.h"
#import "Y7IL2CPP.h"
#import "Y7Bridge.h"

// ---------------------------------------------------------------- name tables
// (class name candidates, method name candidates)
static NSArray *Y7_LEVEL_CLASSES = @[@"PlayerProfile", @"UserProfile", @"PlayerData", @"LocalPlayer"];
static NSArray *Y7_LEVEL_METHODS = @[@"get_Level", @"get_PlayerLevel", @"GetLevel", @"get_Rank"];

static NSArray *Y7_SKIN_CLASSES  = @[@"Inventory", @"ItemManager", @"StoreManager", @"PlayerInventory"];
static NSArray *Y7_SKIN_METHODS  = @[@"IsUnlocked", @"IsOwned", @"get_IsUnlocked", @"HasItem", @"get_IsOwned"];

static NSArray *Y7_POWER_CLASSES = @[@"ShotController", @"CueController", @"ShotManager", @"GameController"];
static NSArray *Y7_POWER_METHODS = @[@"get_Power", @"get_CuePower", @"GetPower", @"get_ShotPower"];

static NSArray *Y7_GUIDE_CLASSES = @[@"AimController", @"ShotController", @"AimHelper", @"GuidelineController"];
static NSArray *Y7_GUIDE_METHODS = @[@"get_GuidelineLength", @"GetGuidelineLength", @"get_AimLength"];

static NSArray *Y7_TURN_CLASSES  = @[@"GameController", @"MatchController", @"TurnManager", @"GameManager"];
static NSArray *Y7_TURN_METHODS  = @[@"get_IsMyTurn", @"IsMyTurn", @"get_IsLocalTurn"];

// ---------------------------------------------------------------- helpers
static int Y7Hooked = 0;

static void *Y7ResolveAny(NSArray<NSString *> *classes, NSArray<NSString *> *methods, int argc, NSString **outDesc) {
    for (NSString *cls in classes) {
        for (NSString *m in methods) {
            void *p = Y7Method("Assembly-CSharp", NULL, cls.UTF8String, m.UTF8String, argc);
            if (p) {
                if (outDesc) *outDesc = [NSString stringWithFormat:@"%@.%@/%d", cls, m, argc];
                return p;
            }
        }
    }
    return NULL;
}

// try argc 0 then 1
static void *Y7ResolveAnyArgc(NSArray *classes, NSArray *methods, NSString **desc) {
    void *p = Y7ResolveAny(classes, methods, 0, desc);
    if (!p) p = Y7ResolveAny(classes, methods, 1, desc);
    if (!p) p = Y7ResolveAny(classes, methods, 2, desc);
    return p;
}

// ---------------------------------------------------------------- level spoof
static int (*orig_getLevel)(id self, SEL _cmd);
static int hook_getLevel(id self, SEL _cmd) {
    Y7Config *c = [Y7Config shared];
    if (c.levelSpoof) return (int)c.levelValue;
    return orig_getLevel ? orig_getLevel(self, _cmd) : 1;
}

// ---------------------------------------------------------------- skin unlock
static BOOL (*orig_isUnlocked)(id self, SEL _cmd, id arg);
static BOOL hook_isUnlocked(id self, SEL _cmd, id arg) {
    if ([Y7Config shared].unlockSkins || [Y7Config shared].unlockCues) return YES;
    return orig_isUnlocked ? orig_isUnlocked(self, _cmd, arg) : NO;
}
static BOOL (*orig_isUnlocked0)(id self, SEL _cmd);
static BOOL hook_isUnlocked0(id self, SEL _cmd) {
    if ([Y7Config shared].unlockSkins || [Y7Config shared].unlockCues) return YES;
    return orig_isUnlocked0 ? orig_isUnlocked0(self, _cmd) : NO;
}

// ---------------------------------------------------------------- cue power
static float (*orig_getPower)(id self, SEL _cmd);
static float hook_getPower(id self, SEL _cmd) {
    float base = orig_getPower ? orig_getPower(self, _cmd) : 1.0f;
    CGFloat b = [Y7Config shared].powerBonus;
    if (b <= 1.001) return base;
    return base * (float)b;
}

// ---------------------------------------------------------------- guideline
static float (*orig_getGuide)(id self, SEL _cmd);
static float hook_getGuide(id self, SEL _cmd) {
    float base = orig_getGuide ? orig_getGuide(self, _cmd) : 0.0f;
    Y7Config *c = [Y7Config shared];
    if (c.guideLong) return 9999.0f;
    if (c.aimAssist) return base * (1.0f + (float)c.aimAccuracy * 3.0f);
    return base;
}

// ---------------------------------------------------------------- turn (auto play gate)
static BOOL (*orig_isMyTurn)(id self, SEL _cmd);
static BOOL hook_isMyTurn(id self, SEL _cmd) {
    if ([Y7Config shared].autoPlay) return YES;
    return orig_isMyTurn ? orig_isMyTurn(self, _cmd) : NO;
}

// ---------------------------------------------------------------- install
void Y7BridgeInstall(void) {
    Y7IL2CPPInit();
    NSString *desc = nil;

    void *p;
    p = Y7ResolveAnyArgc(Y7_LEVEL_CLASSES, Y7_LEVEL_METHODS, &desc);
    if (p) { MSHookFunction(p, (void *)hook_getLevel, (void **)&orig_getLevel);
             Y7Hooked++; NSLog(@"[Y7KRD] level hook -> %@", desc); }

    p = Y7ResolveAnyArgc(Y7_SKIN_CLASSES, Y7_SKIN_METHODS, &desc);
    if (p) { MSHookFunction(p, (void *)hook_isUnlocked, (void **)&orig_isUnlocked);
             Y7Hooked++; NSLog(@"[Y7KRD] skin hook -> %@", desc); }

    p = Y7ResolveAnyArgc(Y7_POWER_CLASSES, Y7_POWER_METHODS, &desc);
    if (p) { MSHookFunction(p, (void *)hook_getPower, (void **)&orig_getPower);
             Y7Hooked++; NSLog(@"[Y7KRD] power hook -> %@", desc); }

    p = Y7ResolveAnyArgc(Y7_GUIDE_CLASSES, Y7_GUIDE_METHODS, &desc);
    if (p) { MSHookFunction(p, (void *)hook_getGuide, (void **)&orig_getGuide);
             Y7Hooked++; NSLog(@"[Y7KRD] guide hook -> %@", desc); }

    p = Y7ResolveAnyArgc(Y7_TURN_CLASSES, Y7_TURN_METHODS, &desc);
    if (p) { MSHookFunction(p, (void *)hook_isMyTurn, (void **)&orig_isMyTurn);
             Y7Hooked++; NSLog(@"[Y7KRD] turn hook -> %@", desc); }

    NSLog(@"[Y7KRD] %d hooks installed (names not found = feature stays off)", Y7Hooked);
}
