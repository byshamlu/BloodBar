#import <AppKit/AppKit.h>
#include <fcntl.h>
#include <stdint.h>
#include <unistd.h>

// Values of bloodbar.menubar.Event.
enum : uint8_t { EVENT_TOGGLE = 1, EVENT_DISMISS = 2, EVENT_SETTINGS = 3, EVENT_QUIT = 4 };

static const CGFloat PANEL_GAP = 6.0;
static const CGFloat SCREEN_MARGIN = 8.0;
static const CGFloat ITEM_HEIGHT = 22.0;
static const CGFloat ICON_GAP = 2.0;
static const CGFloat COLUMN_GAP = 4.0;

static NSStatusItem *g_item;
static NSImage *g_icon;
static NSMenu *g_menu;
static id g_target;
static id g_outside_monitor;
static int g_pipe[2] = {-1, -1};

static void send_event(uint8_t event) {
    // The pipe is non-blocking: if the app ever stops reading, extra clicks are dropped.
    (void)!write(g_pipe[1], &event, 1);
}

static NSString *utf8(const uint8_t *text, size_t len) {
    return [[NSString alloc] initWithBytes:text length:len encoding:NSUTF8StringEncoding] ?: @"";
}

static NSRect button_frame(void) {
    NSStatusBarButton *button = g_item.button;
    return [button.window convertRectToScreen:[button convertRect:button.bounds toView:nil]];
}

@interface BBStatusTarget : NSObject
@end

@implementation BBStatusTarget
- (void)clicked:(id)sender {
    (void)sender;
    NSEvent *event = NSApp.currentEvent;
    BOOL secondary = event.type == NSEventTypeRightMouseDown ||
                     (event.type == NSEventTypeLeftMouseDown && (event.modifierFlags & NSEventModifierFlagControl));
    if (!secondary) {
        send_event(EVENT_TOGGLE);
        return;
    }
    send_event(EVENT_DISMISS);
    NSStatusBarButton *button = g_item.button;
    [g_menu popUpMenuPositioningItem:nil
                          atLocation:NSMakePoint(0, NSMaxY(button.bounds) + PANEL_GAP)
                              inView:button];
}
- (void)settings:(id)sender { (void)sender; send_event(EVENT_SETTINGS); }
- (void)quit:(id)sender { (void)sender; send_event(EVENT_QUIT); }
@end

int32_t bb_status_open(const uint8_t *settings, size_t settings_len, const uint8_t *quit, size_t quit_len) {
    if (g_item) return g_pipe[0];
    if (pipe(g_pipe) != 0) return -1;
    for (int i = 0; i < 2; i++) {
        (void)fcntl(g_pipe[i], F_SETFL, O_NONBLOCK);
        (void)fcntl(g_pipe[i], F_SETFD, FD_CLOEXEC);
    }
    @autoreleasepool {
        [NSApplication sharedApplication];
        // Set before `ui` opens its first window: it keeps the policy of an app that already exists.
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];

        g_target = [[BBStatusTarget alloc] init];
        g_item = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
        NSStatusBarButton *button = g_item.button;
        if (!button) return -1;
        NSImage *symbol = [NSImage imageWithSystemSymbolName:@"drop.fill" accessibilityDescription:nil];
        g_icon = [symbol imageWithSymbolConfiguration:[NSImageSymbolConfiguration configurationWithPointSize:10.0
                                                                                                      weight:NSFontWeightRegular]];
        button.imagePosition = NSImageOnly;
        button.target = g_target;
        button.action = @selector(clicked:);
        [button sendActionOn:NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown];

        g_menu = [[NSMenu alloc] init];
        [g_menu addItemWithTitle:utf8(settings, settings_len) action:@selector(settings:) keyEquivalent:@""].target = g_target;
        [g_menu addItem:[NSMenuItem separatorItem]];
        [g_menu addItemWithTitle:utf8(quit, quit_len) action:@selector(quit:) keyEquivalent:@""].target = g_target;
    }
    return g_pipe[0];
}

uint8_t bb_status_next_event(void) {
    uint8_t event = 0;
    return read(g_pipe[0], &event, 1) == 1 ? event : 0;
}

// Two columns need the condensed system font to fit beside the notch.
static NSFont *title_font(bool condensed) {
    if (!condensed) return [NSFont monospacedDigitSystemFontOfSize:8.5 weight:NSFontWeightMedium];
    NSFont *font = [NSFont systemFontOfSize:8.5 weight:NSFontWeightMedium width:NSFontWidthCondensed];
    NSDictionary *digits = @{NSFontFeatureTypeIdentifierKey : @(kNumberSpacingType), NSFontFeatureSelectorIdentifierKey : @(kMonospacedNumbersSelector)};
    NSFontDescriptor *fixed = [font.fontDescriptor fontDescriptorByAddingAttributes:@{NSFontFeatureSettingsAttribute : @[ digits ]}];
    return [NSFont fontWithDescriptor:fixed size:8.5] ?: font;
}

// Up to two small lines, with usage and network speed in columns. Larger or side by side they are too wide for the space right of a
// MacBook's notch, and macOS then hides the whole item.
// `widest` is the longest title that can come up. Sizing for it keeps neighbouring items still.
void bb_status_set_title(const uint8_t *title, size_t len, const uint8_t *widest, size_t widest_len) {
    @autoreleasepool {
        NSString *text = utf8(title, len);
        NSArray<NSString *> *lines = text.length > 0 ? [text componentsSeparatedByString:@"\n"] : @[];
        NSFont *font = title_font([text containsString:@"\t"]);
        NSDictionary *style = @{NSFontAttributeName : font, NSForegroundColorAttributeName : NSColor.blackColor};
        // A tab starts the second column.
        CGFloat column[2] = {0, 0};
        for (NSString *line in [utf8(widest, widest_len) componentsSeparatedByString:@"\n"]) {
            NSArray<NSString *> *cells = [line componentsSeparatedByString:@"\t"];
            for (NSUInteger c = 0; c < MIN(cells.count, 2u); c++) column[c] = MAX(column[c], ceil([cells[c] sizeWithAttributes:style].width));
        }
        CGFloat second = column[0] + COLUMN_GAP;
        CGFloat text_width = column[1] > 0 ? second + column[1] : column[0];

        // Two columns only fit beside the notch without the icon.
        NSSize icon = column[1] > 0 ? NSZeroSize : g_icon.size;
        CGFloat gap = lines.count > 0 && icon.width > 0 ? ICON_GAP : 0;
        NSSize size = NSMakeSize(icon.width + gap + text_width, ITEM_HEIGHT);
        NSImage *image = [NSImage imageWithSize:size flipped:NO drawingHandler:^BOOL(NSRect rect) {
            if (icon.width > 0) [g_icon drawInRect:NSMakeRect(0, (rect.size.height - icon.height) / 2, icon.width, icon.height)];
            CGFloat line_height = rect.size.height / 2;
            CGFloat bottom = (rect.size.height - line_height * lines.count) / 2;
            for (NSUInteger i = 0; i < lines.count; i++) {
                CGFloat y = bottom + line_height * (lines.count - 1 - i);
                NSArray<NSString *> *cells = [lines[i] componentsSeparatedByString:@"\t"];
                [cells[0] drawAtPoint:NSMakePoint(icon.width + gap, y) withAttributes:style];
                if (cells.count > 1) [cells[1] drawAtPoint:NSMakePoint(icon.width + gap + second, y) withAttributes:style];
            }
            return YES;
        }];
        image.template = YES;
        g_item.button.image = image;
        g_item.button.accessibilityLabel = [@"BloodBar " stringByAppendingString:[[lines componentsJoinedByString:@", "] stringByReplacingOccurrencesOfString:@"\t" withString:@", "]];
    }
}

bool bb_status_visible(void) {
    @autoreleasepool {
        NSWindow *window = g_item.button.window;
        // A new item sits at the screen's left edge until macOS places it, which says nothing yet.
        if (!window.screen || NSMinX(button_frame()) <= NSMinX(window.screen.frame)) return true;
        return (window.occlusionState & NSWindowOcclusionStateVisible) != 0;
    }
}

// Bottom-left corner, in AppKit screen coordinates, of a panel centered under the menu bar item.
bool bb_status_panel_origin(double width, double height, double *x, double *y) {
    @autoreleasepool {
        NSWindow *window = g_item.button.window;
        NSScreen *screen = window.screen ?: NSScreen.mainScreen;
        if (!window || !screen) return false;
        NSRect anchor = button_frame();
        NSRect visible = screen.visibleFrame;
        double left = NSMidX(anchor) - width / 2;
        left = MIN(left, NSMaxX(visible) - width - SCREEN_MARGIN);
        *x = MAX(left, NSMinX(visible) + SCREEN_MARGIN);
        *y = NSMinY(anchor) - height - PANEL_GAP;
        return true;
    }
}

void bb_status_set_open(bool open) {
    @autoreleasepool {
        [g_item.button highlight:open];
        if (!open) {
            if (g_outside_monitor) [NSEvent removeMonitor:g_outside_monitor];
            g_outside_monitor = nil;
            return;
        }
        if (g_outside_monitor) return;
        NSEventMask clicks = NSEventMaskLeftMouseDown | NSEventMaskRightMouseDown | NSEventMaskOtherMouseDown;
        g_outside_monitor = [NSEvent addGlobalMonitorForEventsMatchingMask:clicks handler:^(NSEvent *event) {
            (void)event;
            // macOS can report a click on our own item here too, and its action already toggles.
            if (!NSPointInRect(NSEvent.mouseLocation, button_frame())) send_event(EVENT_DISMISS);
        }];
    }
}
