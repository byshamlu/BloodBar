#import <AppKit/AppKit.h>
#import <IOKit/IOKitLib.h>
#import <IOKit/ps/IOPSKeys.h>
#import <IOKit/ps/IOPowerSources.h>
#include <libproc.h>
#include <net/if.h>
#include <net/route.h>
#include <stdint.h>
#include <sys/sysctl.h>
#include <time.h>

// Values of bloodbar.battery.Power.
enum : uint8_t { POWER_BATTERY = 0, POWER_CHARGING = 1, POWER_PLUGGED_IN = 2 };

// Finder and System Settings count space macOS can free on demand as available, so this does too.
bool bb_disk(uint64_t *used, uint64_t *total) {
    @autoreleasepool {
        NSArray *keys = @[ NSURLVolumeTotalCapacityKey, NSURLVolumeAvailableCapacityForImportantUsageKey ];
        NSDictionary *values = [[NSURL fileURLWithPath:NSHomeDirectory()] resourceValuesForKeys:keys error:nil];
        NSNumber *all = values[NSURLVolumeTotalCapacityKey];
        NSNumber *available = values[NSURLVolumeAvailableCapacityForImportantUsageKey];
        if (!all || !available) return false;
        *total = all.unsignedLongLongValue;
        *used = *total - MIN(*total, available.unsignedLongLongValue);
        return true;
    }
}

// Bytes since boot over the Ethernet and Wi-Fi interfaces (`en*`). VPN tunnels are left out: their
// traffic already passes through one of these.
bool bb_network(uint64_t *received, uint64_t *sent, uint64_t *at_ns) {
    int mib[] = {CTL_NET, PF_ROUTE, 0, 0, NET_RT_IFLIST2, 0};
    size_t len = 0;
    if (sysctl(mib, 6, NULL, &len, NULL, 0) != 0) return false;
    len += 4096;  // Room for an interface that appears between the two calls.
    char *buf = malloc(len);
    if (!buf) return false;
    if (sysctl(mib, 6, buf, &len, NULL, 0) != 0) {
        free(buf);
        return false;
    }
    *at_ns = clock_gettime_nsec_np(CLOCK_MONOTONIC);
    *received = 0;
    *sent = 0;
    for (char *p = buf; p < buf + len; p += ((struct if_msghdr *)p)->ifm_msglen) {
        struct if_msghdr2 *m = (struct if_msghdr2 *)p;
        char name[IF_NAMESIZE];
        if (m->ifm_type != RTM_IFINFO2 || !if_indextoname(m->ifm_index, name) || strncmp(name, "en", 2) != 0) continue;
        *received += m->ifm_data.ifi_ibytes;
        *sent += m->ifm_data.ifi_obytes;
    }
    free(buf);
    return true;
}

static uint32_t battery_health(void) {
    io_service_t service = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("AppleSmartBattery"));
    if (!service) return 0;
    CFMutableDictionaryRef raw = NULL;
    IORegistryEntryCreateCFProperties(service, &raw, kCFAllocatorDefault, 0);
    IOObjectRelease(service);
    NSDictionary *all = CFBridgingRelease(raw);
    // Newer macOS versions keep the capacities in a nested dictionary.
    NSDictionary *nested = [all[@"BatteryData"] isKindOfClass:[NSDictionary class]] ? all[@"BatteryData"] : @{};
    double design = [(all[@"DesignCapacity"] ?: nested[@"DesignCapacity"]) doubleValue];
    double now = [(all[@"NominalChargeCapacity"] ?: nested[@"NominalChargeCapacity"]) doubleValue];
    return design > 0 && now > 0 ? (uint32_t)MIN(100, lround(now * 100.0 / design)) : 0;
}

// False on a Mac without a battery. A `health` of 0 means it is unknown.
bool bb_battery(uint32_t *percent, uint32_t *health, uint8_t *power) {
    @autoreleasepool {
        id info = CFBridgingRelease(IOPSCopyPowerSourcesInfo());
        if (!info) return false;
        NSArray *sources = CFBridgingRelease(IOPSCopyPowerSourcesList((__bridge CFTypeRef)info));
        for (id source in sources) {
            NSDictionary *d = (__bridge NSDictionary *)IOPSGetPowerSourceDescription((__bridge CFTypeRef)info, (__bridge CFTypeRef)source);
            if (![d[@kIOPSTypeKey] isEqual:@kIOPSInternalBatteryType]) continue;
            double max = [d[@kIOPSMaxCapacityKey] doubleValue];
            if (max <= 0) return false;
            *percent = (uint32_t)lround([d[@kIOPSCurrentCapacityKey] doubleValue] * 100.0 / max);
            *health = battery_health();
            *power = [d[@kIOPSIsChargingKey] boolValue]                               ? POWER_CHARGING
                     : [d[@kIOPSPowerSourceStateKey] isEqual:@kIOPSBatteryPowerValue] ? POWER_BATTERY
                                                                                      : POWER_PLUGGED_IN;
            return true;
        }
        return false;
    }
}

// The app a process belongs to: its outermost `.app`, so a browser's helpers count toward the
// browser. A process outside any app stands for itself.
static NSString *owner_path(NSString *path) {
    NSRange app = [path rangeOfString:@".app/"];
    return app.location == NSNotFound ? path : [path substringToIndex:app.location + 4];
}

// The apps using the most memory, largest first, as "name\tbytes" lines. It adds up the footprint
// Activity Monitor shows. macOS only reveals the user's own processes.
size_t bb_top_apps(size_t limit, uint8_t *out, size_t cap) {
    @autoreleasepool {
        int count = proc_listallpids(NULL, 0);
        if (count <= 0) return 0;
        NSMutableData *pids = [NSMutableData dataWithLength:((size_t)count + 64) * sizeof(pid_t)];
        count = proc_listallpids(pids.mutableBytes, (int)pids.length);
        const pid_t *pid = pids.bytes;
        NSMutableDictionary<NSString *, NSNumber *> *bytes = [NSMutableDictionary dictionary];
        for (int i = 0; i < count; i++) {
            struct rusage_info_v4 usage;
            char path[PROC_PIDPATHINFO_MAXSIZE];
            if (proc_pid_rusage(pid[i], RUSAGE_INFO_V4, (rusage_info_t *)&usage) != 0) continue;
            if (proc_pidpath(pid[i], path, sizeof path) <= 0) continue;
            NSString *owner = owner_path(@(path) ?: @"?");
            bytes[owner] = @(bytes[owner].unsignedLongLongValue + usage.ri_phys_footprint);
        }
        NSArray<NSString *> *order = [bytes keysSortedByValueUsingComparator:^(NSNumber *a, NSNumber *b) { return [b compare:a]; }];
        NSMutableString *text = [NSMutableString string];
        for (NSString *path in [order subarrayWithRange:NSMakeRange(0, MIN(limit, order.count))]) {
            NSString *name = [NSFileManager.defaultManager displayNameAtPath:path];
            if ([name hasSuffix:@".app"]) name = name.stringByDeletingPathExtension;
            [text appendFormat:@"%@\t%@\n", name, bytes[path]];
        }
        NSUInteger used = 0;
        [text getBytes:out maxLength:cap usedLength:&used encoding:NSUTF8StringEncoding options:0 range:NSMakeRange(0, text.length) remainingRange:NULL];
        return used;
    }
}

bool bb_reduce_motion(void) {
    @autoreleasepool {
        return NSWorkspace.sharedWorkspace.accessibilityDisplayShouldReduceMotion;
    }
}
