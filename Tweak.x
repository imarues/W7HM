#import <UIKit/UIKit.h>
#import <AVFoundation/AVFoundation.h>
#import <mach-o/dyld.h>
#import <dlfcn.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>
#include "AppIpaIraqMedia.generated.h"

#define SHOW_ONCE_KEY @"AppIpaIraq_ModernIntro_Shown_v3"
#define LANGUAGE_KEY @"AppIpaIraq_SelectedLanguage_v1"
#define SUBSCRIBE_VISITED_KEY @"AppIpaIraq_SubscribeChannel_Visited_v1"

static const char * const APPIPAIRAQ_CORE_TOKEN = "com.appipairaq.core.v1.9B2D4E61";
static const char * const APPIPAIRAQ_TELEGRAM_URL_C = "https://t.me/ipappiraq";
static const char * const APPIPAIRAQ_LIBRARY_URL_C = "https://t.me/ipappiraq";
static const char * const APPIPAIRAQ_HELP_URL_C = "https://t.me/vipmahd";
static const char * const APPIPAIRAQ_VIDEO_FILENAME_C = "appipairaq.mp4";
static const char * const APPIPAIRAQ_POSTER_FILENAME_C = "appipairaqPoster.jpg";

#define TELEGRAM_URL [NSString stringWithUTF8String:APPIPAIRAQ_TELEGRAM_URL_C]
#define LIBRARY_URL  [NSString stringWithUTF8String:APPIPAIRAQ_LIBRARY_URL_C]
#define HELP_URL     [NSString stringWithUTF8String:APPIPAIRAQ_HELP_URL_C]
__attribute__((visibility("default"))) const char *AppIpaIraqIdentity(void) {
    return APPIPAIRAQ_CORE_TOKEN;
}

__attribute__((visibility("default"))) const char *AppIpaIraqTelegramURL(void) {
    return APPIPAIRAQ_TELEGRAM_URL_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqLibraryURL(void) {
    return APPIPAIRAQ_LIBRARY_URL_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqHelpURL(void) {
    return APPIPAIRAQ_HELP_URL_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqVideoSHA256(void) {
    return APPIPAIRAQ_VIDEO_SHA256_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqPosterSHA256(void) {
    return APPIPAIRAQ_POSTER_SHA256_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqVideoFilename(void) {
    return APPIPAIRAQ_VIDEO_FILENAME_C;
}

__attribute__((visibility("default"))) const char *AppIpaIraqPosterFilename(void) {
    return APPIPAIRAQ_POSTER_FILENAME_C;
}

static NSURL *AppIpaIraqPreparedVideoURL(void) {
    static NSURL *preparedURL = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:@"appipairaq.mp4"];
        NSData *videoData = [[NSData alloc] initWithBase64EncodedString:EMBEDDED_APPIPAIRAQ_VIDEO_BASE64
                                                                options:NSDataBase64DecodingIgnoreUnknownCharacters];
        if (videoData.length == APPIPAIRAQ_VIDEO_BYTE_COUNT) {
            [videoData writeToFile:path options:NSDataWritingAtomic error:nil];
            preparedURL = [[NSURL fileURLWithPath:path] retain];
        }
        [videoData release];
    });
    return preparedURL;
}

static UIImage *AppIpaIraqPreparedPosterImage(void) {
    static UIImage *poster = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSData *posterData = [[NSData alloc] initWithBase64EncodedString:EMBEDDED_APPIPAIRAQ_POSTER_BASE64
                                                                 options:NSDataBase64DecodingIgnoreUnknownCharacters];
        poster = [[UIImage imageWithData:posterData scale:[UIScreen mainScreen].scale] retain];
        [posterData release];
    });
    return poster;
}

@interface AppIpaIraqVideoView : UIView
@property (nonatomic, retain) AVPlayer *player;
@property (nonatomic, retain) UIImageView *posterView;
@property (nonatomic, assign) BOOL started;
@property (nonatomic, assign) BOOL finished;
@property (nonatomic, assign) BOOL observingPlayback;
@property (nonatomic, assign) BOOL ownsAudioSession;
@property (nonatomic, copy) NSString *previousAudioCategory;
@property (nonatomic, copy) NSString *previousAudioMode;
@property (nonatomic, assign) AVAudioSessionCategoryOptions previousAudioOptions;
- (void)startPlayback;
- (void)stopPlayback;
@end
@implementation AppIpaIraqVideoView
+ (Class)layerClass { return [AVPlayerLayer class]; }
- (AVPlayerLayer *)playerLayer { return (AVPlayerLayer *)self.layer; }
- (instancetype)init {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = UIColor.blackColor;
    self.clipsToBounds = YES;
    self.layer.cornerRadius = 24.0;
    UIImageView *poster = [[UIImageView alloc] initWithFrame:self.bounds];
    poster.userInteractionEnabled = NO;
    poster.contentMode = UIViewContentModeScaleAspectFill;
    poster.image = AppIpaIraqPreparedPosterImage();
    poster.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.posterView = poster;
    [self addSubview:poster];
    [poster release];
    NSURL *url = AppIpaIraqPreparedVideoURL();
    if (url) {
        AVPlayerItem *item = [AVPlayerItem playerItemWithURL:url];
        self.player = [AVPlayer playerWithPlayerItem:item];
        self.player.muted = NO;
        self.player.volume = 1.0;
        self.player.actionAtItemEnd = AVPlayerActionAtItemEndPause;
        self.playerLayer.player = self.player;
        self.playerLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
        [self.playerLayer addObserver:self forKeyPath:@"readyForDisplay" options:NSKeyValueObservingOptionNew context:NULL];
        self.observingPlayback = YES;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(videoEnded:) name:AVPlayerItemDidPlayToEndTimeNotification object:item];
    }
    return self;
}
- (void)layoutSubviews { [super layoutSubviews]; self.posterView.frame = self.bounds; }
- (void)startPlayback {
    if (!self.player || self.finished) return;
    if (!self.started) {
        self.started = YES;
        AVAudioSession *session = [AVAudioSession sharedInstance];
        self.previousAudioCategory = session.category;
        self.previousAudioMode = session.mode;
        self.previousAudioOptions = session.categoryOptions;
        self.ownsAudioSession = [session setCategory:AVAudioSessionCategoryPlayback mode:AVAudioSessionModeDefault options:AVAudioSessionCategoryOptionMixWithOthers error:NULL];
        if (self.ownsAudioSession) [session setActive:YES error:NULL];
    }
    if (self.playerLayer.readyForDisplay) self.posterView.hidden = YES;
    [self.player play];
}
- (void)restoreAudioSession {
    if (!self.ownsAudioSession) return;
    self.ownsAudioSession = NO;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    if (self.previousAudioCategory) [session setCategory:self.previousAudioCategory mode:self.previousAudioMode ?: AVAudioSessionModeDefault options:self.previousAudioOptions error:NULL];
}
- (void)videoEnded:(NSNotification *)notification {
    self.finished = YES;
    [self.player pause];
    self.posterView.hidden = NO;
    self.posterView.alpha = 1.0;
    [self restoreAudioSession];
}
- (void)stopPlayback { self.finished = YES; [self.player pause]; [self restoreAudioSession]; }
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context {
    if (object == self.playerLayer && [keyPath isEqualToString:@"readyForDisplay"]) {
        if (self.started && !self.finished && self.playerLayer.readyForDisplay) self.posterView.hidden = YES;
        return;
    }
    [super observeValueForKeyPath:keyPath ofObject:object change:change context:context];
}
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    if (self.observingPlayback) [self.playerLayer removeObserver:self forKeyPath:@"readyForDisplay"];
    [self stopPlayback];
    self.playerLayer.player = nil;
    [_player release]; [_posterView release]; [_previousAudioCategory release]; [_previousAudioMode release];
    [super dealloc];
}
@end

// ==========================================
// AppIpaIraq Modern Experience UI
// ==========================================

@interface AppIpaIraqGlassPanel : UIView
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CAGradientLayer *borderGradient;
@property (nonatomic, strong) CAShapeLayer *borderMask;
@property (nonatomic, strong) CAGradientLayer *shimmerLayer;
@end

@implementation AppIpaIraqGlassPanel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = UIColor.clearColor;
        self.layer.cornerRadius = 34.0;
        self.layer.shadowColor = [UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:1.0].CGColor;
        self.layer.shadowOpacity = 0.34;
        self.layer.shadowRadius = 30.0;
        self.layer.shadowOffset = CGSizeMake(0, 18);

        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialLight];
        _blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
        _blurView.translatesAutoresizingMaskIntoConstraints = NO;
        _blurView.layer.cornerRadius = 34.0;
        _blurView.layer.masksToBounds = YES;
        [self addSubview:_blurView];

        UIView *tint = [UIView new];
        tint.translatesAutoresizingMaskIntoConstraints = NO;
        tint.userInteractionEnabled = NO;
        tint.backgroundColor = [UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.10];
        [_blurView.contentView addSubview:tint];

        _shimmerLayer = [CAGradientLayer layer];
        _shimmerLayer.colors = @[
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.30].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.42].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.24].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.00].CGColor
        ];
        _shimmerLayer.locations = @[@0.0, @0.22, @0.42, @0.50, @0.60, @1.0];
        _shimmerLayer.startPoint = CGPointMake(0, 0.2);
        _shimmerLayer.endPoint = CGPointMake(1, 0.8);
        [_blurView.contentView.layer addSublayer:_shimmerLayer];

        _borderGradient = [CAGradientLayer layer];
        _borderGradient.colors = @[
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.95].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:0.96].CGColor,
            (id)[UIColor colorWithRed:0.95 green:0.97 blue:1.00 alpha:1.0].CGColor
        ];
        _borderGradient.locations = @[@0.0, @0.24, @0.52, @0.76, @1.0];
        _borderGradient.startPoint = CGPointMake(0, 0);
        _borderGradient.endPoint = CGPointMake(1, 1);

        _borderMask = [CAShapeLayer layer];
        _borderMask.fillColor = UIColor.clearColor.CGColor;
        _borderMask.strokeColor = UIColor.whiteColor.CGColor;
        _borderMask.lineWidth = 1.6;
        _borderGradient.mask = _borderMask;
        [self.layer addSublayer:_borderGradient];

        [NSLayoutConstraint activateConstraints:@[
            [_blurView.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_blurView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_blurView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_blurView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],

            [tint.topAnchor constraintEqualToAnchor:_blurView.contentView.topAnchor],
            [tint.bottomAnchor constraintEqualToAnchor:_blurView.contentView.bottomAnchor],
            [tint.leadingAnchor constraintEqualToAnchor:_blurView.contentView.leadingAnchor],
            [tint.trailingAnchor constraintEqualToAnchor:_blurView.contentView.trailingAnchor],
        ]];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.layer.shadowPath =
        [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:34.0].CGPath;

    self.borderGradient.frame = self.bounds;
    self.borderMask.frame = self.bounds;
    self.borderMask.path =
        [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 0.8, 0.8)
                                    cornerRadius:33.2].CGPath;

    CGFloat w = MAX(self.bounds.size.width, 1.0);
    self.shimmerLayer.frame = CGRectMake(-w * 0.90, 0, w * 0.82, self.bounds.size.height);
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window) return;

    CAKeyframeAnimation *startMove = [CAKeyframeAnimation animationWithKeyPath:@"startPoint"];
    startMove.values = @[
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.95, 0.05)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 0.95)],
        [NSValue valueWithCGPoint:CGPointMake(0.05, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)]
    ];
    startMove.duration = 5.2;
    startMove.repeatCount = HUGE_VALF;
    [self.borderGradient addAnimation:startMove forKey:@"appipairaq.border.start"];

    CAKeyframeAnimation *endMove = [CAKeyframeAnimation animationWithKeyPath:@"endPoint"];
    endMove.values = @[
        [NSValue valueWithCGPoint:CGPointMake(1.0, 1.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.05, 0.95)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.05)],
        [NSValue valueWithCGPoint:CGPointMake(0.95, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(1.0, 1.0)]
    ];
    endMove.duration = 5.2;
    endMove.repeatCount = HUGE_VALF;
    [self.borderGradient addAnimation:endMove forKey:@"appipairaq.border.end"];

    CABasicAnimation *sweep = [CABasicAnimation animationWithKeyPath:@"transform.translation.x"];
    sweep.fromValue = @0;
    sweep.toValue = @(MAX(self.bounds.size.width, 320.0) * 2.25);
    sweep.duration = 2.6;
    sweep.beginTime = CACurrentMediaTime() + 0.5;
    sweep.repeatCount = HUGE_VALF;
    sweep.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.shimmerLayer addAnimation:sweep forKey:@"appipairaq.panel.shimmer"];

    CABasicAnimation *shadowPulse = [CABasicAnimation animationWithKeyPath:@"shadowOpacity"];
    shadowPulse.fromValue = @0.22;
    shadowPulse.toValue = @0.60;
    shadowPulse.duration = 2.2;
    shadowPulse.autoreverses = YES;
    shadowPulse.repeatCount = HUGE_VALF;
    [self.layer addAnimation:shadowPulse forKey:@"appipairaq.panel.glow"];
}

@end

@interface AppIpaIraqAuroraView : UIView
@property (nonatomic, strong) CAGradientLayer *gradient;
@property (nonatomic, strong) CAEmitterLayer *emitter;
@end

@implementation AppIpaIraqAuroraView

- (instancetype)init {
    self = [super init];
    if (self) {
        self.userInteractionEnabled = NO;
        self.backgroundColor = UIColor.blackColor;
        self.clipsToBounds = YES;

        _gradient = [CAGradientLayer layer];
        _gradient.colors = @[
            (id)[UIColor colorWithRed:0.012 green:0.006 blue:0.006 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.145 green:0.012 blue:0.008 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.310 green:0.025 blue:0.010 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.045 green:0.012 blue:0.008 alpha:1.0].CGColor
        ];
        _gradient.locations = @[@0.0, @0.32, @0.70, @1.0];
        _gradient.startPoint = CGPointMake(0.0, 0.0);
        _gradient.endPoint = CGPointMake(1.0, 1.0);
        [self.layer addSublayer:_gradient];

        _emitter = [CAEmitterLayer layer];
        _emitter.emitterShape = kCAEmitterLayerRectangle;
        _emitter.emitterMode = kCAEmitterLayerSurface;
        _emitter.renderMode = kCAEmitterLayerAdditive;

        UIImage *dot = [AppIpaIraqAuroraView particleImage];
        if (dot.CGImage) {
            CAEmitterCell *blue = [CAEmitterCell emitterCell];
            blue.contents = (__bridge id)dot.CGImage;
            blue.birthRate = 5.5;
            blue.lifetime = 11.0;
            blue.velocity = 16.0;
            blue.velocityRange = 18.0;
            blue.scale = 0.030;
            blue.scaleRange = 0.018;
            blue.alphaSpeed = -0.065;
            blue.color = [UIColor colorWithRed:1.00 green:0.08 blue:0.01 alpha:0.88].CGColor;

            CAEmitterCell *gold = [CAEmitterCell emitterCell];
            gold.contents = (__bridge id)dot.CGImage;
            gold.birthRate = 3.2;
            gold.lifetime = 10.0;
            gold.velocity = 13.0;
            gold.velocityRange = 16.0;
            gold.scale = 0.024;
            gold.scaleRange = 0.014;
            gold.alphaSpeed = -0.07;
            gold.color = [UIColor colorWithRed:1.00 green:0.42 blue:0.05 alpha:0.82].CGColor;

            CAEmitterCell *violet = [CAEmitterCell emitterCell];
            violet.contents = (__bridge id)dot.CGImage;
            violet.birthRate = 2.4;
            violet.lifetime = 12.0;
            violet.velocity = 11.0;
            violet.velocityRange = 14.0;
            violet.scale = 0.022;
            violet.scaleRange = 0.012;
            violet.alphaSpeed = -0.06;
            violet.color = [UIColor colorWithRed:0.72 green:0.02 blue:0.005 alpha:0.72].CGColor;

            _emitter.emitterCells = @[blue, gold, violet];
        }

        [self.layer addSublayer:_emitter];

        [self addGlowWithColor:[UIColor colorWithRed:0.92 green:0.04 blue:0.01 alpha:0.26]
                        center:CGPointMake(0.10, 0.18)
                          size:330
                         delay:0.0];
        [self addGlowWithColor:[UIColor colorWithRed:1.00 green:0.30 blue:0.02 alpha:0.23]
                        center:CGPointMake(0.88, 0.14)
                          size:300
                         delay:0.7];
        [self addGlowWithColor:[UIColor colorWithRed:0.48 green:0.01 blue:0.00 alpha:0.24]
                        center:CGPointMake(0.66, 0.86)
                          size:360
                         delay:1.3];
    }
    return self;
}

+ (UIImage *)particleImage {
    CGSize size = CGSizeMake(24, 24);
    UIGraphicsBeginImageContextWithOptions(size, NO, 0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGContextSetShadowWithColor(ctx, CGSizeZero, 6, UIColor.whiteColor.CGColor);
    CGContextSetFillColorWithColor(ctx, UIColor.whiteColor.CGColor);
    CGContextFillEllipseInRect(ctx, CGRectMake(7, 7, 10, 10));
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
}

- (void)addGlowWithColor:(UIColor *)color
                  center:(CGPoint)relativeCenter
                    size:(CGFloat)size
                   delay:(CFTimeInterval)delay {
    UIView *glow = [[UIView alloc] initWithFrame:CGRectMake(0, 0, size, size)];
    glow.userInteractionEnabled = NO;
    glow.backgroundColor = color;
    glow.layer.cornerRadius = size * 0.5;
    glow.layer.shadowColor = color.CGColor;
    glow.layer.shadowOpacity = 1.0;
    glow.layer.shadowRadius = 90;
    glow.layer.shadowOffset = CGSizeZero;
    glow.tag = 200 + self.subviews.count;
    [self addSubview:glow];

    glow.center = CGPointMake(self.bounds.size.width * relativeCenter.x,
                              self.bounds.size.height * relativeCenter.y);

    CABasicAnimation *pulse = [CABasicAnimation animationWithKeyPath:@"transform.scale"];
    pulse.fromValue = @0.72;
    pulse.toValue = @1.30;
    pulse.duration = 3.0 + delay;
    pulse.autoreverses = YES;
    pulse.repeatCount = HUGE_VALF;
    pulse.beginTime = CACurrentMediaTime() + delay;
    pulse.timingFunction =
        [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [glow.layer addAnimation:pulse forKey:@"appipairaq.glow.pulse"];

    CABasicAnimation *fade = [CABasicAnimation animationWithKeyPath:@"opacity"];
    fade.fromValue = @0.42;
    fade.toValue = @1.0;
    fade.duration = 2.4 + delay;
    fade.autoreverses = YES;
    fade.repeatCount = HUGE_VALF;
    fade.beginTime = CACurrentMediaTime() + delay;
    [glow.layer addAnimation:fade forKey:@"appipairaq.glow.fade"];
}

- (void)layoutSubviews {
    [super layoutSubviews];

    self.gradient.frame = self.bounds;
    self.emitter.frame = self.bounds;
    self.emitter.emitterPosition =
        CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    self.emitter.emitterSize = self.bounds.size;

    NSArray<UIView *> *glows = self.subviews;
    if (glows.count > 0) glows[0].center = CGPointMake(self.bounds.size.width * 0.10, self.bounds.size.height * 0.18);
    if (glows.count > 1) glows[1].center = CGPointMake(self.bounds.size.width * 0.88, self.bounds.size.height * 0.14);
    if (glows.count > 2) glows[2].center = CGPointMake(self.bounds.size.width * 0.66, self.bounds.size.height * 0.86);
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window) return;

    CABasicAnimation *shift = [CABasicAnimation animationWithKeyPath:@"colors"];
    shift.toValue = @[
        (id)[UIColor colorWithRed:0.055 green:0.005 blue:0.004 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.390 green:0.018 blue:0.006 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.180 green:0.010 blue:0.004 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.075 green:0.018 blue:0.008 alpha:1.0].CGColor
    ];
    shift.duration = 4.4;
    shift.autoreverses = YES;
    shift.repeatCount = HUGE_VALF;
    shift.timingFunction =
        [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.gradient addAnimation:shift forKey:@"appipairaq.gradient.shift"];

    CABasicAnimation *locations = [CABasicAnimation animationWithKeyPath:@"locations"];
    locations.fromValue = @[@0.0, @0.26, @0.66, @1.0];
    locations.toValue = @[@0.0, @0.46, @0.82, @1.0];
    locations.duration = 3.8;
    locations.autoreverses = YES;
    locations.repeatCount = HUGE_VALF;
    [self.gradient addAnimation:locations forKey:@"appipairaq.gradient.locations"];

    CAKeyframeAnimation *flow = [CAKeyframeAnimation animationWithKeyPath:@"startPoint"];
    flow.values = @[
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)],
        [NSValue valueWithCGPoint:CGPointMake(0.35, 0.08)],
        [NSValue valueWithCGPoint:CGPointMake(0.12, 0.45)],
        [NSValue valueWithCGPoint:CGPointMake(0.0, 0.0)]
    ];
    flow.duration = 6.0;
    flow.repeatCount = HUGE_VALF;
    [self.gradient addAnimation:flow forKey:@"appipairaq.gradient.flow"];

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.10 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        NSArray<UIView *> *glows = self.subviews;
        for (NSUInteger i = 0; i < glows.count; i++) {
            UIView *glow = glows[i];
            CGPoint p = glow.layer.position;
            CGFloat dx = (i == 0 ? 95.0 : (i == 1 ? -85.0 : 70.0));
            CGFloat dy = (i == 0 ? 115.0 : (i == 1 ? 135.0 : -125.0));

            CAKeyframeAnimation *move = [CAKeyframeAnimation animationWithKeyPath:@"position"];
            move.values = @[
                [NSValue valueWithCGPoint:p],
                [NSValue valueWithCGPoint:CGPointMake(p.x + dx, p.y + dy * 0.45)],
                [NSValue valueWithCGPoint:CGPointMake(p.x - dx * 0.45, p.y + dy)],
                [NSValue valueWithCGPoint:CGPointMake(p.x + dx * 0.30, p.y - dy * 0.35)],
                [NSValue valueWithCGPoint:p]
            ];
            move.keyTimes = @[@0.0, @0.25, @0.55, @0.80, @1.0];
            move.duration = 7.0 + (i * 1.4);
            move.repeatCount = HUGE_VALF;
            move.timingFunction =
                [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
            [glow.layer addAnimation:move forKey:@"appipairaq.glow.move"];
        }
    });
}

@end

@interface AppIpaIraqActionButton : UIControl
@property (nonatomic, strong) UIView *surface;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *mainLabel;
@property (nonatomic, strong) UILabel *detailLabel;
@property (nonatomic, strong) UIImageView *chevron;
@property (nonatomic, strong) CAGradientLayer *accent;
@end

@implementation AppIpaIraqActionButton

- (instancetype)initWithTitle:(NSString *)title
                       detail:(NSString *)detail
                   systemIcon:(NSString *)systemIcon
                 accentColors:(NSArray *)colors {
    self = [super init];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;

        _surface = [UIView new];
        _surface.translatesAutoresizingMaskIntoConstraints = NO;
        _surface.userInteractionEnabled = NO;
        _surface.backgroundColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:0.19];
        _surface.layer.cornerRadius = 20;
        _surface.layer.borderWidth = 1;
        _surface.layer.borderColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:0.44].CGColor;
        [self addSubview:_surface];

        UIView *iconContainer = [UIView new];
        iconContainer.translatesAutoresizingMaskIntoConstraints = NO;
        iconContainer.userInteractionEnabled = NO;
        iconContainer.layer.cornerRadius = 15;
        iconContainer.clipsToBounds = YES;
        [_surface addSubview:iconContainer];

        _accent = [CAGradientLayer layer];
        _accent.colors = colors;
        _accent.startPoint = CGPointMake(0, 0);
        _accent.endPoint = CGPointMake(1, 1);
        [iconContainer.layer insertSublayer:_accent atIndex:0];

        UIImageSymbolConfiguration *cfg =
            [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightSemibold];
        _iconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:systemIcon withConfiguration:cfg]];
        _iconView.translatesAutoresizingMaskIntoConstraints = NO;
        _iconView.tintColor = UIColor.whiteColor;
        _iconView.contentMode = UIViewContentModeScaleAspectFit;
        [iconContainer addSubview:_iconView];

        _mainLabel = [UILabel new];
        _mainLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _mainLabel.text = title;
        _mainLabel.textColor = [UIColor colorWithWhite:0.10 alpha:1.0];
        _mainLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
        _mainLabel.textAlignment = NSTextAlignmentRight;
        [_surface addSubview:_mainLabel];

        _detailLabel = [UILabel new];
        _detailLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _detailLabel.text = detail;
        _detailLabel.textColor = [UIColor colorWithWhite:0.30 alpha:1.0];
        _detailLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
        _detailLabel.textAlignment = NSTextAlignmentRight;
        [_surface addSubview:_detailLabel];

        _chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.left"]];
        _chevron.translatesAutoresizingMaskIntoConstraints = NO;
        _chevron.tintColor = [UIColor colorWithWhite:0.33 alpha:1.0];
        [_surface addSubview:_chevron];

        [NSLayoutConstraint activateConstraints:@[
            [_surface.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_surface.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_surface.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_surface.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],

            [iconContainer.trailingAnchor constraintEqualToAnchor:_surface.trailingAnchor constant:-12],
            [iconContainer.centerYAnchor constraintEqualToAnchor:_surface.centerYAnchor],
            [iconContainer.widthAnchor constraintEqualToConstant:48],
            [iconContainer.heightAnchor constraintEqualToConstant:48],

            [_iconView.centerXAnchor constraintEqualToAnchor:iconContainer.centerXAnchor],
            [_iconView.centerYAnchor constraintEqualToAnchor:iconContainer.centerYAnchor],
            [_iconView.widthAnchor constraintEqualToConstant:23],
            [_iconView.heightAnchor constraintEqualToConstant:23],

            [_mainLabel.trailingAnchor constraintEqualToAnchor:iconContainer.leadingAnchor constant:-12],
            [_mainLabel.topAnchor constraintEqualToAnchor:_surface.topAnchor constant:14],
            [_mainLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_chevron.trailingAnchor constant:10],

            [_detailLabel.trailingAnchor constraintEqualToAnchor:_mainLabel.trailingAnchor],
            [_detailLabel.topAnchor constraintEqualToAnchor:_mainLabel.bottomAnchor constant:3],
            [_detailLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:_chevron.trailingAnchor constant:10],

            [_chevron.leadingAnchor constraintEqualToAnchor:_surface.leadingAnchor constant:16],
            [_chevron.centerYAnchor constraintEqualToAnchor:_surface.centerYAnchor],
            [_chevron.widthAnchor constraintEqualToConstant:9],
        ]];

        [self addTarget:self action:@selector(pressDown) forControlEvents:UIControlEventTouchDown];
        [self addTarget:self action:@selector(pressUp) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchCancel | UIControlEventTouchUpOutside];
    }
    return self;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    UIView *iconContainer = self.iconView.superview;
    self.accent.frame = iconContainer.bounds;
}

- (void)pressDown {
    [UIView animateWithDuration:0.12 animations:^{
        self.transform = CGAffineTransformMakeScale(0.975, 0.975);
        self.surface.backgroundColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:0.35];
    }];
}

- (void)pressUp {
    [UIView animateWithDuration:0.20
                          delay:0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.transform = CGAffineTransformIdentity;
        self.surface.backgroundColor = [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:0.19];
    } completion:nil];
}

@end

static NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *AppIpaIraqLanguageTable(void) {
    static NSDictionary *table = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        table = @{
            @"ar": @{
                @"title": @"مرحباً بك في appipairaq",
                @"subtitle": @"تطبيقات IPA والألعاب المميزة والدعم في مكان واحد.",
                @"library": @"مكتبة التطبيقات والألعاب",
                @"help": @"المساعدة & شراء شهادة",
                @"thanks": @"شكراً 🤍",
                @"subscribeContinue": @"اشترك ثم تابع الاستخدام 🤍",
                @"dontShow": @"لا تظهر هذه الرسالة مجدداً",
                @"chooseLanguage": @"اختر اللغة",
                @"cancel": @"إلغاء"
            },
            @"en": @{
                @"title": @"Welcome to appipairaq",
                @"subtitle": @"IPA apps, premium games, and support in one place.",
                @"library": @"Apps & Games Library",
                @"help": @"Help & Buy a Certificate",
                @"thanks": @"Thank you 🤍",
                @"subscribeContinue": @"Subscribe, then continue 🤍",
                @"dontShow": @"Don't show this message again",
                @"chooseLanguage": @"Choose language",
                @"cancel": @"Cancel"
            },
            @"es": @{
                @"title": @"Bienvenido a appipairaq",
                @"subtitle": @"Apps IPA, juegos destacados y soporte en un solo lugar.",
                @"library": @"Biblioteca de apps y juegos",
                @"help": @"Ayuda y compra de certificados",
                @"thanks": @"Gracias 🤍",
                @"subscribeContinue": @"Suscríbete y continúa 🤍",
                @"dontShow": @"No mostrar este mensaje de nuevo",
                @"chooseLanguage": @"Elegir idioma",
                @"cancel": @"Cancelar"
            },
            @"fr": @{
                @"title": @"Bienvenue sur appipairaq",
                @"subtitle": @"Applications IPA, jeux premium et assistance au même endroit.",
                @"library": @"Bibliothèque d’apps et de jeux",
                @"help": @"Aide et achat de certificat",
                @"thanks": @"Merci 🤍",
                @"subscribeContinue": @"Abonnez-vous puis continuez 🤍",
                @"dontShow": @"Ne plus afficher ce message",
                @"chooseLanguage": @"Choisir la langue",
                @"cancel": @"Annuler"
            },
            @"de": @{
                @"title": @"Willkommen bei appipairaq",
                @"subtitle": @"IPA-Apps, Premium-Spiele und Support an einem Ort.",
                @"library": @"App- und Spielebibliothek",
                @"help": @"Hilfe & Zertifikat kaufen",
                @"thanks": @"Danke 🤍",
                @"subscribeContinue": @"Abonnieren und fortfahren 🤍",
                @"dontShow": @"Diese Nachricht nicht mehr anzeigen",
                @"chooseLanguage": @"Sprache wählen",
                @"cancel": @"Abbrechen"
            },
            @"tr": @{
                @"title": @"appipairaq'ya hoş geldiniz",
                @"subtitle": @"IPA uygulamaları, özel oyunlar ve destek tek yerde.",
                @"library": @"Uygulama ve oyun kütüphanesi",
                @"help": @"Yardım ve sertifika satın al",
                @"thanks": @"Teşekkürler 🤍",
                @"subscribeContinue": @"Abone ol ve devam et 🤍",
                @"dontShow": @"Bu mesajı tekrar gösterme",
                @"chooseLanguage": @"Dil seç",
                @"cancel": @"İptal"
            },
            @"ru": @{
                @"title": @"Добро пожаловать в appipairaq",
                @"subtitle": @"IPA-приложения, премиум-игры и поддержка в одном месте.",
                @"library": @"Библиотека приложений и игр",
                @"help": @"Помощь и покупка сертификата",
                @"thanks": @"Спасибо 🤍",
                @"subscribeContinue": @"Подпишитесь и продолжите 🤍",
                @"dontShow": @"Больше не показывать это сообщение",
                @"chooseLanguage": @"Выберите язык",
                @"cancel": @"Отмена"
            },
            @"fa": @{
                @"title": @"به appipairaq خوش آمدید",
                @"subtitle": @"برنامه‌های IPA، بازی‌های ویژه و پشتیبانی در یک مکان.",
                @"library": @"کتابخانه برنامه‌ها و بازی‌ها",
                @"help": @"راهنمایی و خرید گواهی",
                @"thanks": @"سپاس 🤍",
                @"subscribeContinue": @"عضو شوید و ادامه دهید 🤍",
                @"dontShow": @"این پیام دوباره نمایش داده نشود",
                @"chooseLanguage": @"انتخاب زبان",
                @"cancel": @"لغو"
            },
            @"zh": @{
                @"title": @"欢迎使用 appipairaq",
                @"subtitle": @"IPA 应用、精选游戏和支持，一站式获取。",
                @"library": @"应用与游戏库",
                @"help": @"帮助与购买证书",
                @"thanks": @"谢谢 🤍",
                @"subscribeContinue": @"订阅后继续 🤍",
                @"dontShow": @"不再显示此消息",
                @"chooseLanguage": @"选择语言",
                @"cancel": @"取消"
            },
            @"hi": @{
                @"title": @"appipairaq में आपका स्वागत है",
                @"subtitle": @"IPA ऐप्स, चुनिंदा गेम और सहायता एक ही जगह।",
                @"library": @"ऐप्स और गेम लाइब्रेरी",
                @"help": @"सहायता और प्रमाणपत्र खरीदें",
                @"thanks": @"धन्यवाद 🤍",
                @"subscribeContinue": @"सदस्यता लें और जारी रखें 🤍",
                @"dontShow": @"यह संदेश दोबारा न दिखाएँ",
                @"chooseLanguage": @"भाषा चुनें",
                @"cancel": @"रद्द करें"
            }
        };
    });
    return table;
}

static NSArray<NSDictionary<NSString *, NSString *> *> *AppIpaIraqLanguageChoices(void) {
    return @[
        @{@"code": @"ar", @"name": @"العربية", @"short": @"AR"},
        @{@"code": @"en", @"name": @"English", @"short": @"EN"},
        @{@"code": @"es", @"name": @"Español", @"short": @"ES"},
        @{@"code": @"fr", @"name": @"Français", @"short": @"FR"},
        @{@"code": @"de", @"name": @"Deutsch", @"short": @"DE"},
        @{@"code": @"tr", @"name": @"Türkçe", @"short": @"TR"},
        @{@"code": @"ru", @"name": @"Русский", @"short": @"RU"},
        @{@"code": @"fa", @"name": @"فارسی", @"short": @"FA"},
        @{@"code": @"zh", @"name": @"中文", @"short": @"ZH"},
        @{@"code": @"hi", @"name": @"हिन्दी", @"short": @"HI"}
    ];
}

static BOOL AppIpaIraqLanguageIsRTL(NSString *code) {
    return [code isEqualToString:@"ar"] || [code isEqualToString:@"fa"];
}

static NSString *AppIpaIraqLocalized(NSString *code, NSString *key) {
    NSDictionary *language = AppIpaIraqLanguageTable()[code];
    if (!language) language = AppIpaIraqLanguageTable()[@"ar"];
    NSString *value = language[key];
    if (!value) value = AppIpaIraqLanguageTable()[@"ar"][key];
    return value ?: @"";
}

static NSString *AppIpaIraqShortLanguageCode(NSString *code) {
    for (NSDictionary *item in AppIpaIraqLanguageChoices()) {
        if ([item[@"code"] isEqualToString:code]) return item[@"short"];
    }
    return @"AR";
}

@interface AppIpaIraqOverlayController : UIViewController
@property (nonatomic, strong) AppIpaIraqGlassPanel *panel;
@property (nonatomic, strong) AppIpaIraqVideoView *videoView;
@property (nonatomic, strong) UIView *logoShell;
@property (nonatomic, strong) UISwitch *hideSwitch;
@property (nonatomic, strong) UIButton *languageButton;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *subtitleLabel;
@property (nonatomic, strong) UILabel *preferenceLabel;
@property (nonatomic, strong) UILabel *footerLabel;
@property (nonatomic, strong) AppIpaIraqActionButton *libraryButton;
@property (nonatomic, strong) AppIpaIraqActionButton *helpButton;
@property (nonatomic, strong) UIButton *thanksButton;
@property (nonatomic, copy) NSString *languageCode;
@property (nonatomic, assign) BOOL subscribeVisited;
@property (nonatomic, assign) BOOL awaitingTelegramReturn;
@end

@implementation AppIpaIraqOverlayController

- (void)viewDidLoad {
    [super viewDidLoad];

    NSString *saved = [[NSUserDefaults standardUserDefaults] stringForKey:LANGUAGE_KEY];
    self.languageCode = (saved && AppIpaIraqLanguageTable()[saved]) ? saved : @"ar";
    self.subscribeVisited =
        [[NSUserDefaults standardUserDefaults] boolForKey:SUBSCRIBE_VISITED_KEY];
    self.awaitingTelegramReturn = NO;

    [[NSNotificationCenter defaultCenter]
        addObserver:self
           selector:@selector(appipairaqApplicationDidBecomeActive:)
               name:UIApplicationDidBecomeActiveNotification
             object:nil];

    [self buildModernInterface];
    [self applyLanguageAnimated:NO];
    [self updatePrimaryCTAAnimated:NO];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.videoView startPlayback];
    [self removeHeaderCloseAffordances];
    [self animateEntrance];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self removeHeaderCloseAffordances];
}

- (void)removeHeaderCloseAffordances {
    if (!self.panel) return;

    NSArray *subviews = [self.panel.subviews copy];
    for (UIView *view in subviews) {
        if (![view isKindOfClass:[UIButton class]]) continue;

        UIButton *button = (UIButton *)view;
        NSString *title = [button titleForState:UIControlStateNormal] ?: @"";

        // AppIpaIraq has no icon-only control in the upper-left header anymore.
        // If a stale/injected close affordance appears there, remove it.
        CGRect frame = button.frame;
        BOOL iconOnly = (title.length == 0);
        BOOL compact = frame.size.width <= 52.0 && frame.size.height <= 52.0;
        BOOL headerArea = CGRectGetMinY(frame) <= 64.0 && CGRectGetMinX(frame) <= 64.0;

        if (iconOnly && compact && headerArea) {
            [button removeFromSuperview];
        }
    }
    [subviews release];
}

- (void)buildModernInterface {
    self.view.backgroundColor = UIColor.clearColor;

    AppIpaIraqAuroraView *aurora = [AppIpaIraqAuroraView new];
    aurora.translatesAutoresizingMaskIntoConstraints = NO;
    aurora.alpha = 0.25;
    [self.view addSubview:aurora];

    [NSLayoutConstraint activateConstraints:@[
        [aurora.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [aurora.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [aurora.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [aurora.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
    ]];

    UIView *topGlow = [UIView new];
    topGlow.translatesAutoresizingMaskIntoConstraints = NO;
    topGlow.userInteractionEnabled = NO;
    topGlow.alpha = 0.25;
    topGlow.backgroundColor = [UIColor colorWithRed:0.92 green:0.07 blue:0.015 alpha:0.13];
    topGlow.layer.cornerRadius = 100;
    topGlow.layer.shadowColor = [UIColor colorWithRed:1.00 green:0.16 blue:0.02 alpha:1.0].CGColor;
    topGlow.layer.shadowOpacity = 0.35;
    topGlow.layer.shadowRadius = 50;
    [self.view addSubview:topGlow];

    self.panel = [AppIpaIraqGlassPanel new];
    self.panel.alpha = 0.0;
    self.panel.transform =
        CGAffineTransformConcat(CGAffineTransformMakeTranslation(0, 28),
                                CGAffineTransformMakeScale(0.94, 0.94));
    [self.view addSubview:self.panel];

    UILabel *badge = [UILabel new];
    badge.translatesAutoresizingMaskIntoConstraints = NO;
    badge.text = @"  appipairaq  ";
    badge.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    badge.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    badge.textColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    badge.textAlignment = NSTextAlignmentCenter;
    badge.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.24];
    badge.layer.cornerRadius = 12;
    badge.layer.masksToBounds = YES;
    [self.panel addSubview:badge];

    UIView *logoShell = [UIView new];
    self.logoShell = logoShell;
    logoShell.translatesAutoresizingMaskIntoConstraints = NO;
    logoShell.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.42];
    logoShell.layer.cornerRadius = 30;
    logoShell.layer.borderWidth = 1;
    logoShell.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.42].CGColor;
    logoShell.layer.shadowColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0].CGColor;
    logoShell.layer.shadowOpacity = 0.32;
    logoShell.layer.shadowRadius = 24;
    logoShell.layer.shadowOffset = CGSizeZero;
    [self.panel addSubview:logoShell];

    self.videoView = [AppIpaIraqVideoView new];
    [logoShell addSubview:self.videoView];

    CAShapeLayer *ring = [CAShapeLayer layer];
    ring.fillColor = UIColor.clearColor.CGColor;
    ring.strokeColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.88].CGColor;
    ring.lineWidth = 1.2;
    ring.lineDashPattern = @[@5, @6];
    ring.frame = CGRectMake(0, 0, 118, 118);
    ring.path = [UIBezierPath bezierPathWithOvalInRect:CGRectInset(ring.bounds, 3, 3)].CGPath;
    [logoShell.layer addSublayer:ring];

    CABasicAnimation *rotate = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    rotate.fromValue = @0;
    rotate.toValue = @(M_PI * 2.0);
    rotate.duration = 4.2;
    rotate.repeatCount = HUGE_VALF;
    [ring addAnimation:rotate forKey:@"appipairaq.logo.ring"];

    CABasicAnimation *ringBreath = [CABasicAnimation animationWithKeyPath:@"opacity"];
    ringBreath.fromValue = @0.38;
    ringBreath.toValue = @1.0;
    ringBreath.duration = 1.25;
    ringBreath.autoreverses = YES;
    ringBreath.repeatCount = HUGE_VALF;
    [ring addAnimation:ringBreath forKey:@"appipairaq.logo.ring.breathe"];

    self.languageButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.languageButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.languageButton.tintColor = UIColor.whiteColor;
    self.languageButton.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.48];
    self.languageButton.layer.cornerRadius = 18;
    self.languageButton.layer.borderWidth = 1;
    self.languageButton.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.34].CGColor;
    self.languageButton.titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightBold];
    [self.languageButton setTitleColor:[UIColor colorWithWhite:0.15 alpha:1.0] forState:UIControlStateNormal];
    [self.languageButton addTarget:self action:@selector(showLanguagePicker)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.languageButton];

    self.titleLabel = [UILabel new];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.textColor = [UIColor colorWithWhite:0.08 alpha:1.0];
    self.titleLabel.font = [UIFont systemFontOfSize:26 weight:UIFontWeightBold];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.panel addSubview:self.titleLabel];

    self.subtitleLabel = [UILabel new];
    self.subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.subtitleLabel.textColor = [UIColor colorWithWhite:0.27 alpha:1.0];
    self.subtitleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightRegular];
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    self.subtitleLabel.numberOfLines = 0;
    [self.panel addSubview:self.subtitleLabel];

    self.libraryButton =
        [[AppIpaIraqActionButton alloc] initWithTitle:@""
                                          detail:@"@ipappiraq"
                                      systemIcon:@"gamecontroller.fill"
                                    accentColors:@[
                                        (id)[UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0].CGColor
                                    ]];
    [self.libraryButton addTarget:self action:@selector(openLibrary)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.libraryButton];

    self.helpButton =
        [[AppIpaIraqActionButton alloc] initWithTitle:@""
                                          detail:@"@vipmahd"
                                      systemIcon:@"doc.badge.checkmark"
                                    accentColors:@[
                                        (id)[UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0].CGColor
                                    ]];
    [self.helpButton addTarget:self action:@selector(openHelp)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.helpButton];

    self.thanksButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.thanksButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.thanksButton.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.46];
    self.thanksButton.layer.cornerRadius = 18;
    self.thanksButton.layer.borderWidth = 1;
    self.thanksButton.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.30].CGColor;
    self.thanksButton.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    [self.thanksButton setTitleColor:[UIColor colorWithWhite:0.12 alpha:1.0] forState:UIControlStateNormal];
    [self.thanksButton addTarget:self action:@selector(primaryCTAAction) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.thanksButton];

    UIView *preference = [UIView new];
    preference.translatesAutoresizingMaskIntoConstraints = NO;
    preference.backgroundColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.40];
    preference.layer.cornerRadius = 18;
    preference.layer.borderWidth = 1;
    preference.layer.borderColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:0.24].CGColor;
    [self.panel addSubview:preference];

    UIImageView *eye =
        [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"eye.slash.fill"]];
    eye.translatesAutoresizingMaskIntoConstraints = NO;
    eye.tintColor = [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0];
    [preference addSubview:eye];

    self.preferenceLabel = [UILabel new];
    self.preferenceLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.preferenceLabel.textColor = [UIColor colorWithWhite:0.17 alpha:1.0];
    self.preferenceLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    self.preferenceLabel.numberOfLines = 2;
    [preference addSubview:self.preferenceLabel];

    self.hideSwitch = [UISwitch new];
    self.hideSwitch.translatesAutoresizingMaskIntoConstraints = NO;
    self.hideSwitch.on = NO;
    self.hideSwitch.onTintColor =
        [UIColor colorWithRed:0.70 green:0.75 blue:0.82 alpha:1.0];
    [preference addSubview:self.hideSwitch];

    self.footerLabel = [UILabel new];
    self.footerLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.footerLabel.text = @"appipairaq  •  DESIGNED FOR iOS";
    self.footerLabel.textColor = [UIColor colorWithWhite:0.33 alpha:1.0];
    self.footerLabel.font = [UIFont systemFontOfSize:9.5 weight:UIFontWeightSemibold];
    self.footerLabel.textAlignment = NSTextAlignmentCenter;
    [self.panel addSubview:self.footerLabel];

    [NSLayoutConstraint activateConstraints:@[
        [topGlow.widthAnchor constraintEqualToConstant:200],
        [topGlow.heightAnchor constraintEqualToConstant:200],
        [topGlow.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [topGlow.topAnchor constraintEqualToAnchor:self.view.topAnchor constant:-120],

        [self.panel.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [self.panel.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [self.panel.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [self.panel.topAnchor constraintGreaterThanOrEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [self.panel.bottomAnchor constraintLessThanOrEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],

        [badge.topAnchor constraintEqualToAnchor:self.panel.topAnchor constant:18],
        [badge.centerXAnchor constraintEqualToAnchor:self.panel.centerXAnchor],
        [badge.heightAnchor constraintEqualToConstant:24],

        [logoShell.topAnchor constraintEqualToAnchor:badge.bottomAnchor constant:14],
        [logoShell.centerXAnchor constraintEqualToAnchor:self.panel.centerXAnchor],
        [logoShell.widthAnchor constraintEqualToConstant:118],
        [logoShell.heightAnchor constraintEqualToConstant:118],

        [self.videoView.topAnchor constraintEqualToAnchor:logoShell.topAnchor constant:9],
        [self.videoView.bottomAnchor constraintEqualToAnchor:logoShell.bottomAnchor constant:-9],
        [self.videoView.leadingAnchor constraintEqualToAnchor:logoShell.leadingAnchor constant:9],
        [self.videoView.trailingAnchor constraintEqualToAnchor:logoShell.trailingAnchor constant:-9],

        [self.languageButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.languageButton.centerYAnchor constraintEqualToAnchor:logoShell.centerYAnchor],
        [self.languageButton.widthAnchor constraintEqualToConstant:68],
        [self.languageButton.heightAnchor constraintEqualToConstant:36],

        [self.titleLabel.topAnchor constraintEqualToAnchor:logoShell.bottomAnchor constant:14],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:20],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-20],

        [self.subtitleLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:6],
        [self.subtitleLabel.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:24],
        [self.subtitleLabel.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-24],

        [self.libraryButton.topAnchor constraintEqualToAnchor:self.subtitleLabel.bottomAnchor constant:16],
        [self.libraryButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.libraryButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.libraryButton.heightAnchor constraintEqualToConstant:70],

        [self.helpButton.topAnchor constraintEqualToAnchor:self.libraryButton.bottomAnchor constant:10],
        [self.helpButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.helpButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.helpButton.heightAnchor constraintEqualToConstant:70],

        [self.thanksButton.topAnchor constraintEqualToAnchor:self.helpButton.bottomAnchor constant:10],
        [self.thanksButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.thanksButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.thanksButton.heightAnchor constraintEqualToConstant:52],

        [preference.topAnchor constraintEqualToAnchor:self.thanksButton.bottomAnchor constant:10],
        [preference.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [preference.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [preference.heightAnchor constraintEqualToConstant:58],

        [self.hideSwitch.leadingAnchor constraintEqualToAnchor:preference.leadingAnchor constant:14],
        [self.hideSwitch.centerYAnchor constraintEqualToAnchor:preference.centerYAnchor],

        [eye.trailingAnchor constraintEqualToAnchor:preference.trailingAnchor constant:-14],
        [eye.centerYAnchor constraintEqualToAnchor:preference.centerYAnchor],
        [eye.widthAnchor constraintEqualToConstant:20],
        [eye.heightAnchor constraintEqualToConstant:20],

        [self.preferenceLabel.trailingAnchor constraintEqualToAnchor:eye.leadingAnchor constant:-9],
        [self.preferenceLabel.centerYAnchor constraintEqualToAnchor:preference.centerYAnchor],
        [self.preferenceLabel.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.hideSwitch.trailingAnchor constant:10],

        [self.footerLabel.topAnchor constraintEqualToAnchor:preference.bottomAnchor constant:12],
        [self.footerLabel.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.footerLabel.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.footerLabel.bottomAnchor constraintEqualToAnchor:self.panel.bottomAnchor constant:-14],
    ]];
}

- (void)applyLanguageAnimated:(BOOL)animated {
    NSString *code = self.languageCode ?: @"ar";
    BOOL rtl = AppIpaIraqLanguageIsRTL(code);
    UISemanticContentAttribute semantic =
        rtl ? UISemanticContentAttributeForceRightToLeft
            : UISemanticContentAttributeForceLeftToRight;

    void (^changes)(void) = ^{
        NSString *title = AppIpaIraqLocalized(code, @"title");
        if (rtl) title = [title stringByReplacingOccurrencesOfString:@"appipairaq" withString:@"\u2066appipairaq\u2069"];
        NSMutableParagraphStyle *titleStyle = [[[NSMutableParagraphStyle alloc] init] autorelease];
        titleStyle.alignment = NSTextAlignmentCenter;
        titleStyle.baseWritingDirection = rtl ? NSWritingDirectionRightToLeft : NSWritingDirectionLeftToRight;
        self.titleLabel.attributedText = [[[NSAttributedString alloc] initWithString:title attributes:@{NSParagraphStyleAttributeName:titleStyle, NSFontAttributeName:self.titleLabel.font, NSForegroundColorAttributeName:self.titleLabel.textColor}] autorelease];
        self.subtitleLabel.text = AppIpaIraqLocalized(code, @"subtitle");
        self.preferenceLabel.text = AppIpaIraqLocalized(code, @"dontShow");
        [self.libraryButton.mainLabel setText:AppIpaIraqLocalized(code, @"library")];
        [self.libraryButton.detailLabel setText:@"@ipappiraq"];
        [self.helpButton.mainLabel setText:AppIpaIraqLocalized(code, @"help")];
        [self.helpButton.detailLabel setText:@"@vipmahd"];
        [self.thanksButton setTitle:
            AppIpaIraqLocalized(code, self.subscribeVisited ? @"thanks" : @"subscribeContinue")
                          forState:UIControlStateNormal];
        [self.languageButton setTitle:
            [NSString stringWithFormat:@"🌐 %@", AppIpaIraqShortLanguageCode(code)]
                               forState:UIControlStateNormal];

        self.view.semanticContentAttribute = semantic;
        self.panel.semanticContentAttribute = semantic;
        self.libraryButton.semanticContentAttribute = semantic;
        self.libraryButton.surface.semanticContentAttribute = semantic;
        self.helpButton.semanticContentAttribute = semantic;
        self.helpButton.surface.semanticContentAttribute = semantic;

        self.libraryButton.mainLabel.textAlignment = NSTextAlignmentNatural;
        self.libraryButton.detailLabel.textAlignment = NSTextAlignmentNatural;
        self.helpButton.mainLabel.textAlignment = NSTextAlignmentNatural;
        self.helpButton.detailLabel.textAlignment = NSTextAlignmentNatural;
        self.preferenceLabel.textAlignment = NSTextAlignmentNatural;

            [UIImage systemImageNamed:rtl ? @"chevron.left" : @"chevron.right"];
        self.libraryButton.chevron.image =
            [UIImage systemImageNamed:rtl ? @"chevron.left" : @"chevron.right"];
        self.helpButton.chevron.image =
            [UIImage systemImageNamed:rtl ? @"chevron.left" : @"chevron.right"];
    };

    if (animated) {
        [UIView transitionWithView:self.panel
                          duration:0.22
                           options:UIViewAnimationOptionTransitionCrossDissolve |
                                   UIViewAnimationOptionAllowAnimatedContent
                        animations:changes
                        completion:nil];
    } else {
        changes();
    }
}

- (void)showLanguagePicker {
    NSString *code = self.languageCode ?: @"ar";

    UIAlertController *sheet =
        [UIAlertController alertControllerWithTitle:AppIpaIraqLocalized(code, @"chooseLanguage")
                                            message:nil
                                     preferredStyle:UIAlertControllerStyleActionSheet];

    for (NSDictionary *item in AppIpaIraqLanguageChoices()) {
        NSString *languageCode = item[@"code"];
        NSString *name = item[@"name"];
        BOOL selected = [languageCode isEqualToString:self.languageCode];

        NSString *title = selected
            ? [NSString stringWithFormat:@"✓ %@", name]
            : name;

        [sheet addAction:
            [UIAlertAction actionWithTitle:title
                                     style:UIAlertActionStyleDefault
                                   handler:^(UIAlertAction *action) {
                self.languageCode = languageCode;
                [[NSUserDefaults standardUserDefaults] setObject:languageCode forKey:LANGUAGE_KEY];
                [[NSUserDefaults standardUserDefaults] synchronize];
                [self applyLanguageAnimated:YES];

                UIImpactFeedbackGenerator *feedback =
                    [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
                [feedback impactOccurred];
            }]];
    }

    [sheet addAction:
        [UIAlertAction actionWithTitle:AppIpaIraqLocalized(code, @"cancel")
                                 style:UIAlertActionStyleCancel
                               handler:nil]];

    UIPopoverPresentationController *popover = sheet.popoverPresentationController;
    if (popover) {
        popover.sourceView = self.languageButton;
        popover.sourceRect = self.languageButton.bounds;
        popover.permittedArrowDirections = UIPopoverArrowDirectionAny;
    }

    [self presentViewController:sheet animated:YES completion:nil];
}

- (void)animateEntrance {
    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback prepare];

    [UIView animateWithDuration:0.78
                          delay:0.04
         usingSpringWithDamping:0.78
          initialSpringVelocity:0.55
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.panel.alpha = 1.0;
        self.panel.transform = CGAffineTransformIdentity;
    } completion:^(BOOL finished) {
        [feedback impactOccurred];

        CAKeyframeAnimation *floatLogo =
            [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.y"];
        floatLogo.values = @[@0, @-9, @0, @6, @0];
        floatLogo.keyTimes = @[@0.0, @0.25, @0.50, @0.75, @1.0];
        floatLogo.duration = 3.6;
        floatLogo.repeatCount = HUGE_VALF;
        floatLogo.timingFunction =
            [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [self.logoShell.layer addAnimation:floatLogo forKey:@"appipairaq.logo.float"];

        CABasicAnimation *logoScale =
            [CABasicAnimation animationWithKeyPath:@"transform.scale"];
        logoScale.fromValue = @0.96;
        logoScale.toValue = @1.035;
        logoScale.duration = 1.8;
        logoScale.autoreverses = YES;
        logoScale.repeatCount = HUGE_VALF;
        [self.logoShell.layer addAnimation:logoScale forKey:@"appipairaq.logo.scale"];

        CABasicAnimation *logoGlow =
            [CABasicAnimation animationWithKeyPath:@"shadowOpacity"];
        logoGlow.fromValue = @0.22;
        logoGlow.toValue = @0.72;
        logoGlow.duration = 1.4;
        logoGlow.autoreverses = YES;
        logoGlow.repeatCount = HUGE_VALF;
        [self.logoShell.layer addAnimation:logoGlow forKey:@"appipairaq.logo.glow"];
    }];
}


- (void)updatePrimaryCTAAnimated:(BOOL)animated {
    NSString *code = self.languageCode ?: @"ar";
    NSString *key = self.subscribeVisited ? @"thanks" : @"subscribeContinue";

    void (^changes)(void) = ^{
        [self.thanksButton setTitle:AppIpaIraqLocalized(code, key)
                           forState:UIControlStateNormal];

        if (self.subscribeVisited) {
            self.thanksButton.backgroundColor =
                [UIColor colorWithWhite:1.0 alpha:0.09];
            self.thanksButton.layer.borderColor =
                [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;
        } else {
            self.thanksButton.backgroundColor =
                [UIColor colorWithRed:1.0 green:1.0 blue:1.0 alpha:0.34];
            self.thanksButton.layer.borderColor =
                [UIColor colorWithRed:0.65 green:0.70 blue:0.78 alpha:0.56].CGColor;
        }
    };

    if (animated) {
        [UIView transitionWithView:self.thanksButton
                          duration:0.24
                           options:UIViewAnimationOptionTransitionCrossDissolve |
                                   UIViewAnimationOptionAllowUserInteraction
                        animations:changes
                        completion:nil];
    } else {
        changes();
    }
}

- (void)primaryCTAAction {
    if (self.subscribeVisited) {
        [self close];
        return;
    }

    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [feedback impactOccurred];

    self.awaitingTelegramReturn = YES;

    // A first successful tap is enough to avoid showing the subscribe CTA again.
    self.subscribeVisited = YES;
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:SUBSCRIBE_VISITED_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];

    NSURL *channelURL = [NSURL URLWithString:LIBRARY_URL];
    [[UIApplication sharedApplication] openURL:channelURL
                                       options:@{}
                             completionHandler:^(BOOL success) {
        if (!success) {
            self.awaitingTelegramReturn = NO;
            self.subscribeVisited = NO;
            [[NSUserDefaults standardUserDefaults] setBool:NO forKey:SUBSCRIBE_VISITED_KEY];
            [[NSUserDefaults standardUserDefaults] synchronize];
            [self updatePrimaryCTAAnimated:YES];
        }
    }];
}

- (void)appipairaqApplicationDidBecomeActive:(NSNotification *)notification {
    // Resume only if initial playback has not finished.
    [self.videoView startPlayback];

    if (!self.awaitingTelegramReturn) return;

    self.awaitingTelegramReturn = NO;
    self.subscribeVisited = YES;
    [self updatePrimaryCTAAnimated:YES];

    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleLight];
    [feedback impactOccurred];
}

- (void)openTG {
    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [feedback impactOccurred];

    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:TELEGRAM_URL]
                                       options:@{}
                             completionHandler:nil];
}

- (void)openLibrary {
    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [feedback impactOccurred];

    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:LIBRARY_URL]
                                       options:@{}
                             completionHandler:nil];
}

- (void)openHelp {
    UIImpactFeedbackGenerator *feedback =
        [[UIImpactFeedbackGenerator alloc] initWithStyle:UIImpactFeedbackStyleMedium];
    [feedback impactOccurred];

    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:HELP_URL]
                                       options:@{}
                             completionHandler:nil];
}

- (void)close {
    [self.videoView stopPlayback];
    [[NSUserDefaults standardUserDefaults] setBool:self.hideSwitch.on forKey:SHOW_ONCE_KEY];
    [[NSUserDefaults standardUserDefaults] synchronize];

    [UIView animateWithDuration:0.26
                          delay:0
                        options:UIViewAnimationOptionCurveEaseIn
                     animations:^{
        self.panel.alpha = 0.0;
        self.panel.transform =
            CGAffineTransformConcat(CGAffineTransformMakeTranslation(0, 18),
                                    CGAffineTransformMakeScale(0.96, 0.96));
        self.view.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self dismissViewControllerAnimated:NO completion:nil];
    }];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self
                                                    name:UIApplicationDidBecomeActiveNotification
                                                  object:nil];
    [super dealloc];
}

@end

// ==========================================
// AppIpaIraq mutual integrity guard
// ==========================================

typedef const char *(*AppIpaIraqIdentityFunction)(void);

static NSString *AppIpaIraqFindFrameworkImage(NSString *suffix) {
    uint32_t count = _dyld_image_count();
    for (uint32_t i = 0; i < count; i++) {
        const char *raw = _dyld_get_image_name(i);
        if (!raw) continue;
        NSString *path = [NSString stringWithUTF8String:raw];
        if ([path hasSuffix:suffix]) return path;
    }
    return nil;
}

static BOOL AppIpaIraqFrameworkBundleIsValid(NSString *imagePath,
                                        NSString *expectedIdentifier,
                                        NSString *expectedExecutable) {
    if (!imagePath) return NO;
    NSString *bundlePath = [imagePath stringByDeletingLastPathComponent];
    NSBundle *bundle = [NSBundle bundleWithPath:bundlePath];
    if (!bundle) return NO;

    NSString *identifier = [bundle objectForInfoDictionaryKey:@"CFBundleIdentifier"];
    NSString *executable = [bundle objectForInfoDictionaryKey:@"CFBundleExecutable"];
    return [identifier isEqualToString:expectedIdentifier] &&
           [executable isEqualToString:expectedExecutable];
}

static BOOL AppIpaIraqSymbolMatches(const char *symbolName, const char *expected) {
    AppIpaIraqIdentityFunction fn = (AppIpaIraqIdentityFunction)dlsym(RTLD_DEFAULT, symbolName);
    if (!fn) return NO;
    const char *value = fn();
    return value && strcmp(value, expected) == 0;
}

static BOOL AppIpaIraqVerifyGuardFrameworks(void) {
    NSString *uiRuntimePath =
        AppIpaIraqFindFrameworkImage(@"/UIRuntime.framework/UIRuntime");
    NSString *appSupportPath =
        AppIpaIraqFindFrameworkImage(@"/AppSupportKit.framework/AppSupportKit");

    if (!uiRuntimePath || !appSupportPath) return NO;

    if (!AppIpaIraqFrameworkBundleIsValid(uiRuntimePath,
                                     @"com.appipairaq.guard.UIRuntime",
                                     @"UIRuntime")) return NO;

    if (!AppIpaIraqFrameworkBundleIsValid(appSupportPath,
                                     @"com.appipairaq.guard.AppSupportKit",
                                     @"AppSupportKit")) return NO;

    if (!AppIpaIraqSymbolMatches("UIRuntimeIdentity",
                            "com.appipairaq.guard.UIRuntime.v1.6A3F0C91")) return NO;

    if (!AppIpaIraqSymbolMatches("AppSupportKitIdentity",
                            "com.appipairaq.guard.AppSupportKit.v1.C84E217B")) return NO;

    return YES;
}

static void AppIpaIraqIntegrityTick(void) {
    if (!AppIpaIraqVerifyGuardFrameworks()) {
        abort();
    }

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(1.5 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        AppIpaIraqIntegrityTick();
    });
}

static void AppIpaIraqStartIntegrityWatch(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                                 (int64_t)(3.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        AppIpaIraqIntegrityTick();
    });
}

// ==========================================
// Entry Point
// ==========================================

static void showAdIfNeeded() {
    if ([[NSUserDefaults standardUserDefaults] boolForKey:SHOW_ONCE_KEY]) return;

    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        @try {
            UIWindow *window = nil;

            if (@available(iOS 13.0, *)) {
                for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
                    if (scene.activationState == UISceneActivationStateForegroundActive) {
                        for (UIWindow *w in scene.windows) {
                            if (w.isKeyWindow) { window = w; break; }
                        }
                    }
                }
            }

            if (!window) {
                window = [[[UIApplication sharedApplication] windows] firstObject];
            }

            if (!window || !window.rootViewController) return;

            UIViewController *root = window.rootViewController;
            while (root.presentedViewController) {
                root = root.presentedViewController;
            }

            AppIpaIraqOverlayController *vc = [AppIpaIraqOverlayController new];
            vc.modalPresentationStyle = UIModalPresentationOverFullScreen;
            vc.modalTransitionStyle = UIModalTransitionStyleCrossDissolve;
            [root presentViewController:vc animated:YES completion:nil];

        } @catch (NSException *e) {
            NSLog(@"[AppIpaIraq] Error: %@", e);
        }
    });
}

__attribute__((constructor))
static void initialize() {
    // Decode/write the local media before the overlay is shown so APPIPAIRAQ appears instantly.
    (void)AppIpaIraqPreparedPosterImage();
    (void)AppIpaIraqPreparedVideoURL();

    AppIpaIraqStartIntegrityWatch();

    [[NSNotificationCenter defaultCenter]
        addObserverForName:UIWindowDidBecomeKeyNotification
        object:nil
        queue:[NSOperationQueue mainQueue]
        usingBlock:^(NSNotification *note) {
            static dispatch_once_t once;
            dispatch_once(&once, ^{
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW,
                    (int64_t)(3.0 * NSEC_PER_SEC)),
                    dispatch_get_main_queue(), ^{
                    showAdIfNeeded();
                });
            });
        }];
}
