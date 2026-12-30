#import <Foundation/Foundation.h>
#include <stdint.h>

static size_t copy_utf8(NSString *text, uint8_t *out, size_t cap) {
    NSUInteger used = 0;
    [text getBytes:out
             maxLength:cap
            usedLength:&used
              encoding:NSUTF8StringEncoding
               options:0
                 range:NSMakeRange(0, text.length)
        remainingRange:NULL];
    return used;
}

size_t bb_preferred_languages(uint8_t *out, size_t cap) {
    @autoreleasepool {
        return copy_utf8([[NSLocale preferredLanguages] componentsJoinedByString:@"\n"], out, cap);
    }
}

size_t bb_number_format(uint8_t *out, size_t cap) {
    @autoreleasepool {
        NSNumberFormatter *percent = [[NSNumberFormatter alloc] init];
        percent.locale = [NSLocale currentLocale];
        percent.numberStyle = NSNumberFormatterPercentStyle;
        NSArray *parts = @[
            percent.decimalSeparator ?: @".",
            percent.positivePrefix ?: @"",
            percent.positiveSuffix ?: @"%",
        ];
        return copy_utf8([parts componentsJoinedByString:@"\n"], out, cap);
    }
}
