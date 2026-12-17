#import <AppKit/AppKit.h>
#import <CryptoTokenKit/CryptoTokenKit.h>
#import <Security/Security.h>
#import "CertiliaCard.h"

static NSString *const TokenClassID = @"io.github.kmihalj.certilia-safari.token";
static NSString *const TokenInstanceID = @"certilia-gen2-iden";
static NSString *const SignatureKeyID = @"certilia-gen2-identification-key";
static NSString *const PINConstraint = @"certilia-identification-pin";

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
@property (nonatomic, strong) NSTextField *status;
@property (nonatomic, strong) NSButton *activateButton;
@property (nonatomic, strong) NSButton *removeButton;
- (void)activateCard:(id)sender;
- (void)removeCard:(id)sender;
@end

@implementation Setup
- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    NSMenu *main = [NSMenu new];
    NSMenuItem *appItem = [NSMenuItem new];
    appItem.submenu = [[NSMenu alloc] initWithTitle:@"Certilia for Safari"];
    [appItem.submenu addItemWithTitle:NSLocalizedString(@"app.quit", nil)
                             action:@selector(terminate:) keyEquivalent:@"q"];
    [main addItem:appItem];
    NSApp.mainMenu = main;

    self.window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 480, 200)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
        backing:NSBackingStoreBuffered defer:NO];
    self.window.title = @"Certilia for Safari";

    self.status = [NSTextField wrappingLabelWithString:@""];
    self.activateButton = [NSButton buttonWithTitle:NSLocalizedString(@"button.activate", nil)
                                              target:self action:@selector(activateCard:)];
    self.removeButton = [NSButton buttonWithTitle:NSLocalizedString(@"button.remove", nil)
                                            target:self action:@selector(removeCard:)];
    NSStackView *buttons = [NSStackView stackViewWithViews:@[self.activateButton, self.removeButton]];
    buttons.spacing = 12;
    NSStackView *panel = [NSStackView stackViewWithViews:@[self.status, buttons]];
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
    ]];

    [self refresh:nil];
    [self.window center];
    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (void)refresh:(NSString *)error {
    TKTokenDriverConfiguration *driver = Driver();
    BOOL active = driver.tokenConfigurations[TokenInstanceID].keychainItems.count > 0;
    self.activateButton.enabled = YES;
    self.removeButton.enabled = active;
    self.status.stringValue = error ?: (active ? NSLocalizedString(@"status.active", nil)
                                               : NSLocalizedString(@"status.inactive", nil));
}

- (void)changeActivation:(BOOL)enable {
    self.activateButton.enabled = NO;
    self.removeButton.enabled = NO;
    self.status.stringValue = NSLocalizedString(@"status.working", nil);
    dispatch_async(dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        NSString *error = Configure(enable);
        dispatch_async(dispatch_get_main_queue(), ^{ [self refresh:error]; });
    });
}

- (void)activateCard:(id)sender { [self changeActivation:YES]; }
- (void)removeCard:(id)sender { [self changeActivation:NO]; }
- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender { return YES; }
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
