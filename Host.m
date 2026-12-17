#import <AppKit/AppKit.h>
#import <CryptoTokenKit/CryptoTokenKit.h>
#import <Security/Security.h>
#import <libproc.h>
#import <limits.h>
#import <signal.h>
#import <stdlib.h>
#import <string.h>
#import <unistd.h>
#import "AboutWindow.h"
#import "CertiliaCard.h"

static NSString *const TokenClassID = @"io.github.kmihalj.certilia-safari.token";
static NSString *const TokenInstanceID = @"certilia-gen2-iden";
static NSString *const SignatureKeyID = @"certilia-gen2-identification-key";
static NSString *const PINConstraint = @"certilia-identification-pin";

static void StopTokenExtension(void) {
    NSURL *bundleURL = [[NSBundle mainBundle].builtInPlugInsURL
        URLByAppendingPathComponent:@"CertiliaCTK.appex" isDirectory:YES];
    if (!bundleURL) {
        return;
    }
    NSURL *executable = [NSBundle bundleWithURL:bundleURL].executableURL;
    char expectedPath[PATH_MAX];
    if (!executable || !realpath(executable.fileSystemRepresentation, expectedPath)) {
        return;
    }

    uid_t user = getuid();
    int capacity = proc_listpids(PROC_UID_ONLY, user, NULL, 0);
    if (capacity <= 0) {
        return;
    }
    NSMutableData *buffer = [NSMutableData dataWithLength:(NSUInteger)capacity];
    int size = proc_listpids(PROC_UID_ONLY, user, buffer.mutableBytes, capacity);
    if (size <= 0) {
        return;
    }

    // macOS may keep the extension alive independently of the app window.
    const pid_t *processes = buffer.bytes;
    for (size_t index = 0; index < (size_t)size / sizeof(*processes); index++) {
        pid_t pid = processes[index];
        char path[PROC_PIDPATHINFO_MAXSIZE];
        char resolvedPath[PATH_MAX];
        if (pid > 0 && proc_pidpath(pid, path, sizeof(path)) > 0 &&
            realpath(path, resolvedPath) && strcmp(resolvedPath, expectedPath) == 0) {
            kill(pid, SIGTERM);
        }
    }
}

static NSArray<TKTokenKeychainItem *> *KeychainItems(CertiliaCard *card) {
    SecCertificateRef certificate = SecCertificateCreateWithData(NULL, (__bridge CFDataRef)card.certificate);
    if (!certificate) {
        return nil;
    }
    TKTokenKeychainCertificate *certItem = [[TKTokenKeychainCertificate alloc]
        initWithCertificate:certificate objectID:@"certilia-gen2-identification-certificate"];
    TKTokenKeychainKey *keyItem = [[TKTokenKeychainKey alloc]
        initWithCertificate:certificate objectID:SignatureKeyID];
    CFRelease(certificate);

    if (!certItem || ![keyItem.keyType isEqual:(__bridge NSString *)kSecAttrKeyTypeECSECPrimeRandom] ||
        keyItem.keySizeInBits != 384) {
        return nil;
    }

    keyItem.label = NSLocalizedString(@"key.label", nil);
    keyItem.canSign = YES;
    keyItem.canDecrypt = NO;
    keyItem.canPerformKeyExchange = NO;
    keyItem.suitableForLogin = NO;
    keyItem.constraints = @{@(TKTokenOperationSignData): PINConstraint};
    return @[certItem, keyItem];
}

static TKTokenDriverConfiguration *Driver(void) {
    return TKTokenDriverConfiguration.driverConfigurations[TokenClassID];
}

static NSString *Configure(BOOL enable) {
    TKTokenDriverConfiguration *driver = Driver();
    if (!driver) {
        return NSLocalizedString(@"error.extension", nil);
    }
    if (!enable) {
        [driver removeTokenConfigurationForTokenInstanceID:TokenInstanceID];
        return driver.tokenConfigurations[TokenInstanceID] ? NSLocalizedString(@"error.remove", nil) : nil;
    }

    NSError *error = nil;
    CertiliaCard *card = [CertiliaCard readIdentificationCard:&error];
    if (!card) {
        NSLog(@"CertiliaCTK: card probe failed (%ld)", (long)error.code);
        return error.code == TKErrorCodeTokenNotFound ? NSLocalizedString(@"error.card", nil)
                                                     : NSLocalizedString(@"error.middleware", nil);
    }
    NSArray<TKTokenKeychainItem *> *items = KeychainItems(card);
    if (!items) {
        return NSLocalizedString(@"error.cert", nil);
    }

    TKTokenConfiguration *configuration = driver.tokenConfigurations[TokenInstanceID];
    if (!configuration) {
        configuration = [driver addTokenConfigurationForTokenInstanceID:TokenInstanceID];
    }
    configuration.keychainItems = items;
    return configuration.keychainItems.count == items.count ? nil : NSLocalizedString(@"error.activate", nil);
}

@interface Setup : NSObject <NSApplicationDelegate>
@property (nonatomic, strong) NSWindow *window;
@property (nonatomic, strong) AboutWindow *about;
@property (nonatomic, strong) NSTextField *status;
@property (nonatomic, strong) NSTextField *middlewareStatus;
@property (nonatomic, strong) NSButton *activateButton;
@property (nonatomic, strong) NSButton *removeButton;
@property (nonatomic, strong) NSButton *downloadButton;
@property (nonatomic, strong) NSStatusItem *statusItem;
@property (nonatomic, strong) NSMenuItem *menuActivate;
@property (nonatomic, strong) NSMenuItem *menuRemove;
@property (nonatomic) BOOL working;
@property (nonatomic) BOOL quitAfterWork;
- (void)activateCard:(id)sender;
- (void)removeCard:(id)sender;
- (void)showMainWindow:(id)sender;
- (void)showAbout:(id)sender;
- (void)openMiddlewareDownload:(id)sender;
@end

@implementation Setup
- (void)createStatusMenu {
    self.statusItem = [NSStatusBar.systemStatusBar statusItemWithLength:NSSquareStatusItemLength];
    NSStatusBarButton *button = self.statusItem.button;
    button.image = [NSImage imageWithSystemSymbolName:@"creditcard" accessibilityDescription:@"Certilia for Safari"];
    if (!button.image) {
        button.title = @"C";
    }
    button.toolTip = @"Certilia for Safari";
    [button setAccessibilityLabel:@"Certilia for Safari"];

    NSMenu *menu = [[NSMenu alloc] initWithTitle:@"Certilia for Safari"];
    menu.autoenablesItems = NO;
    [menu addItemWithTitle:NSLocalizedString(@"app.open-window", nil)
                    action:@selector(showMainWindow:) keyEquivalent:@""].target = self;
    self.menuActivate = [menu addItemWithTitle:NSLocalizedString(@"button.activate", nil)
                                         action:@selector(activateCard:) keyEquivalent:@""];
    self.menuActivate.target = self;
    self.menuRemove = [menu addItemWithTitle:NSLocalizedString(@"button.remove", nil)
                                       action:@selector(removeCard:) keyEquivalent:@""];
    self.menuRemove.target = self;
    [menu addItem:NSMenuItem.separatorItem];
    [menu addItemWithTitle:NSLocalizedString(@"app.about", nil)
                    action:@selector(showAbout:) keyEquivalent:@""].target = self;
    [menu addItemWithTitle:NSLocalizedString(@"app.quit", nil)
                    action:@selector(terminate:) keyEquivalent:@""].target = NSApp;
    self.statusItem.menu = menu;
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    NSMenu *main = [NSMenu new];
    NSMenuItem *appItem = [NSMenuItem new];
    appItem.submenu = [[NSMenu alloc] initWithTitle:@"Certilia for Safari"];
    NSMenuItem *aboutItem = [appItem.submenu addItemWithTitle:NSLocalizedString(@"app.about", nil)
                                                       action:@selector(showAbout:) keyEquivalent:@""];
    aboutItem.target = self;
    [appItem.submenu addItemWithTitle:NSLocalizedString(@"app.open-window", nil)
                               action:@selector(showMainWindow:) keyEquivalent:@""].target = self;
    [appItem.submenu addItem:NSMenuItem.separatorItem];
    [appItem.submenu addItemWithTitle:NSLocalizedString(@"app.quit", nil)
                             action:@selector(terminate:) keyEquivalent:@"q"];
    [main addItem:appItem];
    NSApp.mainMenu = main;

    self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 480, 230)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
        backing:NSBackingStoreBuffered defer:NO];
    self.window.title = @"Certilia for Safari";
    self.window.releasedWhenClosed = NO;

    self.status = [NSTextField wrappingLabelWithString:@""];
    self.middlewareStatus = [NSTextField wrappingLabelWithString:@""];
    self.middlewareStatus.textColor = NSColor.secondaryLabelColor;
    self.downloadButton = [NSButton buttonWithTitle:NSLocalizedString(@"button.middleware-download", nil)
                                              target:self action:@selector(openMiddlewareDownload:)];
    self.downloadButton.hidden = YES;
    self.activateButton = [NSButton buttonWithTitle:NSLocalizedString(@"button.activate", nil)
                                              target:self action:@selector(activateCard:)];
    self.removeButton = [NSButton buttonWithTitle:NSLocalizedString(@"button.remove", nil)
                                            target:self action:@selector(removeCard:)];
    NSStackView *buttons = [NSStackView stackViewWithViews:@[self.activateButton, self.removeButton]];
    buttons.spacing = 12;
    NSStackView *panel = [NSStackView stackViewWithViews:@[self.status, buttons,
        self.middlewareStatus, self.downloadButton]];
    panel.orientation = NSUserInterfaceLayoutOrientationVertical;
    panel.alignment = NSLayoutAttributeLeading;
    panel.spacing = 20;

    NSView *view = self.window.contentView;
    panel.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:panel];
    [NSLayoutConstraint activateConstraints:@[
        [panel.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:24],
        [panel.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-24],
        [panel.topAnchor constraintEqualToAnchor:view.topAnchor constant:24],
        [self.status.widthAnchor constraintEqualToAnchor:panel.widthAnchor],
        [self.middlewareStatus.widthAnchor constraintEqualToAnchor:panel.widthAnchor],
    ]];

    [self createStatusMenu];
    [self refresh:nil];
    [self.window center];
    [self showMainWindow:nil];
    [self checkMiddleware];
}

- (BOOL)endWork {
    self.working = NO;
    TKTokenDriverConfiguration *driver = Driver();
    BOOL active = driver.tokenConfigurations[TokenInstanceID].keychainItems.count > 0;
    self.activateButton.enabled = YES;
    self.removeButton.enabled = active;
    self.menuActivate.enabled = YES;
    self.menuActivate.state = active ? NSControlStateValueOn : NSControlStateValueOff;
    self.menuRemove.enabled = active;
    return active;
}

- (void)refresh:(NSString *)error {
    BOOL active = [self endWork];
    self.status.stringValue = error ?: (active ? NSLocalizedString(@"status.active", nil)
                                               : NSLocalizedString(@"status.inactive", nil));
}

- (void)beginWork {
    self.working = YES;
    self.activateButton.enabled = NO;
    self.removeButton.enabled = NO;
    self.menuActivate.enabled = NO;
    self.menuRemove.enabled = NO;
}

- (void)finishPendingQuit {
    if (self.quitAfterWork) {
        self.quitAfterWork = NO;
        [NSApp replyToApplicationShouldTerminate:YES];
    }
}

- (void)showMiddlewareError:(NSError *)error {
    self.middlewareStatus.stringValue = error.localizedDescription ?: NSLocalizedString(@"middleware.available", nil);
    self.downloadButton.hidden = error == nil;
}

- (void)checkMiddleware {
    if (!self.window || self.working) {
        return;
    }
    [self beginWork];
    self.middlewareStatus.stringValue = NSLocalizedString(@"middleware.checking", nil);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *error = nil;
        [CertiliaCard checkMiddlewareWithError:&error];
        dispatch_async(dispatch_get_main_queue(), ^{
            [self showMiddlewareError:error];
            [self endWork];
            [self finishPendingQuit];
        });
    });
}

- (void)changeActivation:(BOOL)enable {
    if (self.working) {
        return;
    }
    [self beginWork];
    self.status.stringValue = NSLocalizedString(@"status.working", nil);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSError *middlewareError = nil;
        BOOL ready = !enable || [CertiliaCard checkMiddlewareWithError:&middlewareError];
        NSString *error = ready ? Configure(enable) : NSLocalizedString(@"middleware.activation-blocked", nil);
        dispatch_async(dispatch_get_main_queue(), ^{
            if (enable) {
                [self showMiddlewareError:middlewareError];
            }
            [self refresh:error];
            if (error && !self.quitAfterWork && !self.window.isVisible) {
                [self showMainWindow:nil];
            }
            [self finishPendingQuit];
        });
    });
}

- (void)activateCard:(id)sender { [self changeActivation:YES]; }
- (void)removeCard:(id)sender { [self changeActivation:NO]; }
- (void)applicationDidBecomeActive:(NSNotification *)notification { [self checkMiddleware]; }
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender { return NO; }

- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)sender {
    self.quitAfterWork = self.working;
    return self.quitAfterWork ? NSTerminateLater : NSTerminateNow;
}

- (void)applicationWillTerminate:(NSNotification *)notification {
    StopTokenExtension();
}

- (void)showMainWindow:(id)sender {
    [NSApp activateIgnoringOtherApps:YES];
    [self.window makeKeyAndOrderFront:sender];
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)hasVisibleWindows {
    if (!hasVisibleWindows) {
        [self showMainWindow:nil];
    }
    return hasVisibleWindows;
}

- (void)showAbout:(id)sender {
    if (!self.about) {
        self.about = [AboutWindow new];
    }
    [NSApp activateIgnoringOtherApps:YES];
    [self.about showWindow:sender];
}

- (void)openMiddlewareDownload:(id)sender {
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"https://www.certilia.com/preuzimanja"]];
}
@end

int main(void) {
    @autoreleasepool {
        NSApplication *app = NSApplication.sharedApplication;
        Setup *setup = [Setup new];
        app.delegate = setup;
        [app run];
    }
    return 0;
}
