#import "AboutWindow.h"

@implementation AboutWindow
- (instancetype)init {
    NSWindow *window = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 540, 255)
        styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable
        backing:NSBackingStoreBuffered defer:NO];
    self = [super initWithWindow:window];
    if (self) {
        window.title = NSLocalizedString(@"app.about", nil);
        NSString *name = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleName"];
        NSString *version = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"];

        NSImageView *icon = [NSImageView imageViewWithImage:NSApp.applicationIconImage];
        icon.imageScaling = NSImageScaleProportionallyUpOrDown;
        [icon.widthAnchor constraintEqualToConstant:76].active = YES;
        [icon.heightAnchor constraintEqualToConstant:76].active = YES;

        NSTextField *title = [NSTextField labelWithString:name];
        title.font = [NSFont boldSystemFontOfSize:24];
        NSTextField *versionLabel = [NSTextField labelWithString:
            [NSString stringWithFormat:NSLocalizedString(@"about.version", nil), version]];
        versionLabel.textColor = NSColor.secondaryLabelColor;
        NSStackView *titles = [NSStackView stackViewWithViews:@[title, versionLabel]];
        titles.orientation = NSUserInterfaceLayoutOrientationVertical;
        titles.alignment = NSLayoutAttributeLeading;
        titles.spacing = 4;
        NSStackView *header = [NSStackView stackViewWithViews:@[icon, titles]];
        header.alignment = NSLayoutAttributeCenterY;
        header.spacing = 14;

        NSTextField *description = [NSTextField wrappingLabelWithString:NSLocalizedString(@"about.description", nil)];
        NSTextField *copyright = [NSTextField labelWithString:@"© 2026 Krešimir Mihalj"];
        copyright.textColor = NSColor.secondaryLabelColor;

        NSButton *licence = [NSButton buttonWithTitle:NSLocalizedString(@"about.licence", nil)
                                                target:self action:@selector(openLicence:)];
        NSButton *credits = [NSButton buttonWithTitle:NSLocalizedString(@"about.credits", nil)
                                                target:self action:@selector(showCredits:)];
        NSButton *website = [NSButton buttonWithTitle:NSLocalizedString(@"about.website", nil)
                                                target:self action:@selector(openWebsite:)];
        NSButton *support = [NSButton buttonWithTitle:NSLocalizedString(@"about.support", nil)
                                                target:self action:@selector(openSupport:)];
        NSButton *close = [NSButton buttonWithTitle:NSLocalizedString(@"about.close", nil)
                                              target:window action:@selector(performClose:)];
        close.keyEquivalent = @"\r";

        NSStackView *buttons = [NSStackView stackViewWithViews:@[licence, credits, website, support, close]];
        buttons.spacing = 8;
        NSStackView *panel = [NSStackView stackViewWithViews:@[header, description, copyright, buttons]];
        panel.orientation = NSUserInterfaceLayoutOrientationVertical;
        panel.alignment = NSLayoutAttributeLeading;
        panel.spacing = 14;
        panel.translatesAutoresizingMaskIntoConstraints = NO;
        NSView *view = window.contentView;
        [view addSubview:panel];
        [NSLayoutConstraint activateConstraints:@[
            [panel.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:24],
            [panel.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-24],
            [panel.topAnchor constraintEqualToAnchor:view.topAnchor constant:20],
            [description.widthAnchor constraintEqualToAnchor:panel.widthAnchor],
        ]];
        [window center];
    }
    return self;
}

- (void)openLicence:(id)sender {
    NSURL *url = [[NSBundle mainBundle] URLForResource:@"LICENSE" withExtension:@"txt"];
    if (url) {
        [NSWorkspace.sharedWorkspace openURL:url];
    }
}

- (void)showCredits:(id)sender {
    NSAlert *alert = [NSAlert new];
    alert.messageText = NSLocalizedString(@"about.credits", nil);
    alert.informativeText = NSLocalizedString(@"about.credits-text", nil);
    [alert addButtonWithTitle:NSLocalizedString(@"about.close", nil)];
    [alert beginSheetModalForWindow:self.window completionHandler:nil];
}

- (void)openWebsite:(id)sender {
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"https://github.com/kmihalj/certilia-safari"]];
}

- (void)openSupport:(id)sender {
    [NSWorkspace.sharedWorkspace openURL:[NSURL URLWithString:@"https://github.com/sponsors/kmihalj"]];
}
@end
