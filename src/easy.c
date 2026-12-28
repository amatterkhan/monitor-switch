#include <IOKit/hid/IOHIDManager.h>
#include <stdio.h>
#include <stdlib.h>

static CFRunLoopTimerRef pending;

static void switch_display(CFRunLoopTimerRef timer, void *context) {
    CFRelease(pending);
    pending = NULL;
    int status = system("/bin/bash '/Applications/Monitor Switch/to-work.sh'");
    printf("Switch result %d\n", status);
}

static void event(void *context, IOReturn result, void *sender,
                  IOHIDReportType type, uint32_t id, uint8_t *report, CFIndex size) {
    // Bolt short report, paired slot 1, wireless connection notification.
    if (result || size < 7 || report[0] != 0x10 || report[1] != 1 || report[2] != 0x41)
        return;
    int disconnected = report[4] & 0x40;
    puts(disconnected ? "Link down" : "Link up");
    if (!disconnected && pending) {
        CFRunLoopTimerInvalidate(pending);
        CFRelease(pending);
        pending = NULL;
    } else if (disconnected && !pending) {
        pending = CFRunLoopTimerCreate(NULL, CFAbsoluteTimeGetCurrent() + 1.2,
                                      0, 0, 0, switch_display, NULL);
        CFRunLoopAddTimer(CFRunLoopGetCurrent(), pending, kCFRunLoopDefaultMode);
    }
}

int main(void) {
    setbuf(stdout, NULL);
    IOHIDManagerRef manager = IOHIDManagerCreate(NULL, 0);
    CFMutableDictionaryRef match = CFDictionaryCreateMutable(
        NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
    int values[] = {0x046d, 0xc548, 0xff00};
    CFStringRef keys[] = {CFSTR("VendorID"), CFSTR("ProductID"), CFSTR("PrimaryUsagePage")};
    for (int i = 0; i < 3; i++) {
        CFNumberRef value = CFNumberCreate(NULL, kCFNumberIntType, values + i);
        CFDictionarySetValue(match, keys[i], value);
        CFRelease(value);
    }
    IOHIDManagerSetDeviceMatching(manager, match);
    CFRelease(match);
    IOHIDManagerRegisterInputReportCallback(manager, event, NULL);
    IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetCurrent(), kCFRunLoopDefaultMode);
    if (IOHIDManagerOpen(manager, 0)) return 1;
    CFSetRef devices = IOHIDManagerCopyDevices(manager);
    if (!devices) return 1;
    printf("devices %ld\n", CFSetGetCount(devices));
    CFRelease(devices);
    CFRunLoopRun();
}
