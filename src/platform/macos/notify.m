#import <Foundation/Foundation.h>
#import <UserNotifications/UserNotifications.h>

// macOS throws when a program outside an app bundle asks for notifications.
static UNUserNotificationCenter *center(void) {
    if (!NSBundle.mainBundle.bundleIdentifier) return nil;
    return UNUserNotificationCenter.currentNotificationCenter;
}

static NSString *utf8(const uint8_t *text, size_t len) {
    return [[NSString alloc] initWithBytes:text length:len encoding:NSUTF8StringEncoding] ?: @"";
}

static void with_permission(void (^then)(void)) {
    // macOS asks the user the first time only, and answers at once after that.
    [center() requestAuthorizationWithOptions:UNAuthorizationOptionAlert | UNAuthorizationOptionSound
                            completionHandler:^(BOOL granted, NSError *error) {
        (void)error;
        if (granted) then();
    }];
}

void bb_notify_ask(void) {
    @autoreleasepool {
        with_permission(^{});
    }
}

void bb_notify(const uint8_t *title, size_t title_len, const uint8_t *body, size_t body_len) {
    @autoreleasepool {
        UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
        content.title = utf8(title, title_len);
        content.body = utf8(body, body_len);
        content.sound = UNNotificationSound.defaultSound;
        UNNotificationRequest *request = [UNNotificationRequest requestWithIdentifier:content.title content:content trigger:nil];
        with_permission(^{ [center() addNotificationRequest:request withCompletionHandler:nil]; });
    }
}
