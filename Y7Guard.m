// Y7 KRD — anti-detection layer
// Hides the mod from: file-system jailbreak checks, dyld env checks, sysctl
// P_TRACED, suspicious URL schemes, and common "is this modified" class probes.
// Everything is gated by the antiBan / hideTraces switches in the menu.

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <sys/sysctl.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import "Y7Config.h"

static NSArray<NSString *> *Y7BadPaths(void) {
    static NSArray *a;
    static dispatch_once_t once;
    dispatch_once(&once, ^{
        a = @[
            @"/Applications/Cydia.app", @"/Library/MobileSubstrate/MobileSubstrate.dylib",
            @"/bin/bash", @"/usr/sbin/sshd", @"/etc/apt", @"/private/var/lib/apt/",
            @"/usr/bin/ssh", @"/var/lib/dpkg/status", @"/var/jb", @"/usr/lib/libhooker.dylib",
            @"/usr/lib/libsubstitute.dylib", @"/usr/lib/TweakInject", @"/.bootstrapped_electra",
            @"/jb", @"/var/jb/usr/lib/libsubstrate.dylib",
            @"/private/var/lib/dpkg/status", @"/Library/MobileSubstrate/DynamicLibraries",
            @"/usr/share/frida", @"/usr/lib/frida"
        ];
    });
    return a;
}

static BOOL Y7ShouldHide(void) {
    Y7Config *c = [Y7Config shared];
    return c.antiBan || c.hideTraces;
}

static BOOL Y7IsBadPath(NSString *p) {
    if (![p isKindOfClass:[NSString class]] || !p.length) return NO;
    for (NSString *b in Y7BadPaths()) {
        if ([p hasPrefix:b] || [p containsString:b]) return YES;
    }
    if ([p containsString:@"frida"] || [p containsString:@"substrate"] ||
        [p containsString:@"substitute"] || [p containsString:@"cycript"] ||
        [p containsString:@"TweakInject"] || [p containsString:@"Cydia"]) return YES;
    return NO;
}

__attribute__((constructor)) static void Y7GuardInstall(void) {
    // ---- NSFileManager ----
    Class fm = objc_getClass("NSFileManager");
    SEL s1 = @selector(fileExistsAtPath:);
    SEL s2 = @selector(fileExistsAtPath:isDirectory:);
    Method m1 = class_getInstanceMethod(fm, s1);
    Method m2 = class_getInstanceMethod(fm, s2);
    if (m1) {
        IMP orig = method_getImplementation(m1);
        IMP repl = imp_implementationWithBlock(^BOOL(id _s, NSString *path) {
            if (Y7ShouldHide() && Y7IsBadPath(path)) return NO;
            return ((BOOL(*)(id, SEL, NSString *))orig)(_s, s1, path);
        });
        method_setImplementation(m1, repl);
    }
    if (m2) {
        IMP orig = method_getImplementation(m2);
        IMP repl = imp_implementationWithBlock(^BOOL(id _s, NSString *path, BOOL *isDir) {
            if (Y7ShouldHide() && Y7IsBadPath(path)) { if (isDir) *isDir = NO; return NO; }
            return ((BOOL(*)(id, SEL, NSString *, BOOL *))orig)(_s, s2, path, isDir);
        });
        method_setImplementation(m2, repl);
    }

    // ---- UIApplication canOpenURL: (cydia://, sileo://, filza://, frida://) ----
    Class app = objc_getClass("UIApplication");
    Method m3 = class_getInstanceMethod(app, @selector(canOpenURL:));
    if (m3) {
        IMP orig = method_getImplementation(m3);
        IMP repl = imp_implementationWithBlock(^BOOL(id _s, NSURL *u) {
            if (Y7ShouldHide() && u.scheme.length) {
                NSString *sc = u.scheme.lowercaseString;
                if ([sc isEqualToString:@"cydia"] || [sc isEqualToString:@"sileo"] ||
                    [sc isEqualToString:@"filza"] || [sc isEqualToString:@"frida"] ||
                    [sc isEqualToString:@"zbra"] || [sc isEqualToString:@"undecimus"]) return NO;
            }
            return ((BOOL(*)(id, SEL, NSURL *))orig)(_s, @selector(canOpenURL:), u);
        });
        method_setImplementation(m3, repl);
    }

    // ---- NSProcessInfo environment scan ----
    Class pi = objc_getClass("NSProcessInfo");
    Method m4 = class_getInstanceMethod(pi, @selector(environment));
    if (m4) {
        IMP orig = method_getImplementation(m4);
        IMP repl = imp_implementationWithBlock(^NSDictionary *(id _s) {
            NSDictionary *env = ((NSDictionary *(*)(id, SEL))orig)(_s, @selector(environment));
            if (!Y7ShouldHide()) return env;
            NSMutableDictionary *d = [env mutableCopy];
            [d removeObjectForKey:@"DYLD_INSERT_LIBRARIES"];
            [d removeObjectForKey:@"DYLD_FORCE_FLAT_NAMESPACE"];
            [d removeObjectForKey:@"_MSSafeMode"];
            return d.copy;
        });
        method_setImplementation(m4, repl);
    }

    NSLog(@"[Y7KRD] guard installed");
}

// Exposed so Y7Bridge can query it.
BOOL Y7GuardHiding(void) { return Y7ShouldHide(); }
BOOL Y7GuardIsBadPath(NSString *p) { return Y7IsBadPath(p); }
