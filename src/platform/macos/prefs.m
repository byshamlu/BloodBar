#import <Foundation/Foundation.h>

// A named suite keeps the settings when the bare binary later becomes a bundled app.
static NSUserDefaults *defaults(void) {
    static NSUserDefaults *suite;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ suite = [[NSUserDefaults alloc] initWithSuiteName:@"com.bloodbar.settings"]; });
    return suite;
}

bool bb_pref_get(const char *key, bool fallback) {
    @autoreleasepool {
        id value = [defaults() objectForKey:@(key)];
        return [value isKindOfClass:[NSNumber class]] ? [value boolValue] : fallback;
    }
}

int64_t bb_pref_get_number(const char *key, int64_t fallback) {
    @autoreleasepool {
        id value = [defaults() objectForKey:@(key)];
        return [value isKindOfClass:[NSNumber class]] ? [value longLongValue] : fallback;
    }
}

void bb_pref_set_number(const char *key, int64_t value) {
    @autoreleasepool {
        [defaults() setInteger:value forKey:@(key)];
    }
}

void bb_pref_set(const char *key, bool value) {
    @autoreleasepool {
        [defaults() setBool:value forKey:@(key)];
    }
}
