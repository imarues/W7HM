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
    @synchronized ([NSFileManager class]) {
        if (preparedURL && [[NSFileManager defaultManager] fileExistsAtPath:preparedURL.path]) return preparedURL;
        NSData *data = [[NSData alloc] initWithBase64EncodedString:EMBEDDED_APPIPAIRAQ_VIDEO_BASE64 options:0];
        NSString *filename = [NSString stringWithFormat:@"appipairaq-%s.mp4", APPIPAIRAQ_VIDEO_SHA256_C];
        NSString *path = [NSTemporaryDirectory() stringByAppendingPathComponent:filename];
        NSError *error = nil;
        if (data.length == APPIPAIRAQ_VIDEO_BYTE_COUNT && [data writeToFile:path options:NSDataWritingAtomic error:&error]) {
            [preparedURL release];
            preparedURL = [[NSURL fileURLWithPath:path] retain];
            NSLog(@"[appipairaq] Local intro ready: %lu bytes", (unsigned long)data.length);
        } else {
            NSLog(@"[appipairaq] Intro write failed: %lu bytes, %@", (unsigned long)data.length, error);
        }
        [data release];
        return preparedURL;
    }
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

static UIImage *AppIpaIraqFirstFrameImage(void) {
    static UIImage *firstFrame = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSData *data = [[NSData alloc] initWithBase64EncodedString:EMBEDDED_APPIPAIRAQ_FIRST_FRAME_BASE64 options:0];
        firstFrame = [[UIImage imageWithData:data] retain];
        [data release];
    });
    return firstFrame;
}

@interface AppIpaIraqVideoView : UIView
@property (nonatomic, retain) AVPlayer *player;
@property (nonatomic, retain) AVPlayerLayer *movieLayer;
@property (nonatomic, retain) UIImageView *posterView;
@property (nonatomic, retain) id playbackObserver;
@property (nonatomic, assign) BOOL started;
@property (nonatomic, assign) BOOL finished;
@property (nonatomic, assign) BOOL ownsAudioSession;
@property (nonatomic, copy) NSString *previousAudioCategory;
@property (nonatomic, copy) NSString *previousAudioMode;
@property (nonatomic, assign) AVAudioSessionCategoryOptions previousAudioOptions;
- (void)startPlayback;
- (void)stopPlayback;
@end

@implementation AppIpaIraqVideoView
- (instancetype)init { return [self initWithFrame:CGRectZero]; }
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (!self) return nil;
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.backgroundColor = [UIColor colorWithRed:0.84 green:0.81 blue:0.75 alpha:1.0];
    self.clipsToBounds = YES;
    self.layer.cornerRadius = 28.0;
    self.userInteractionEnabled = NO;
    self.posterView = [[[UIImageView alloc] initWithFrame:self.bounds] autorelease];
    self.posterView.userInteractionEnabled = NO;
    self.posterView.contentMode = UIViewContentModeScaleAspectFill;
    self.posterView.image = AppIpaIraqFirstFrameImage() ?: AppIpaIraqPreparedPosterImage();
    self.posterView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    self.posterView.hidden = NO;
    [self addSubview:self.posterView];
    [self preparePlayer];
    return self;
}
- (void)layoutSubviews {
    [super layoutSubviews];
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    self.movieLayer.frame = self.bounds;
    [CATransaction commit];
    self.posterView.frame = self.bounds;
}
- (BOOL)preparePlayer {
    if (self.player) return YES;
    NSURL *url = AppIpaIraqPreparedVideoURL();
    if (!url) return NO;
    AVPlayerItem *item = [AVPlayerItem playerItemWithURL:url];
    self.player = [AVPlayer playerWithPlayerItem:item];
    self.player.muted = NO;
    self.player.volume = 1.0;
    self.player.automaticallyWaitsToMinimizeStalling = YES;
    self.player.actionAtItemEnd = AVPlayerActionAtItemEndPause;
    self.movieLayer = [AVPlayerLayer playerLayerWithPlayer:self.player];
    self.movieLayer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    self.movieLayer.frame = self.bounds;
    [self.layer insertSublayer:self.movieLayer atIndex:0];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(videoEnded:) name:AVPlayerItemDidPlayToEndTimeNotification object:item];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(videoFailed:) name:AVPlayerItemFailedToPlayToEndTimeNotification object:item];
    return YES;
}
- (void)configureAudio {
    AVAudioSession *session = [AVAudioSession sharedInstance];
    if (!self.ownsAudioSession) {
        self.previousAudioCategory = session.category;
        self.previousAudioMode = session.mode;
        self.previousAudioOptions = session.categoryOptions;
    }
    NSError *error = nil;
    BOOL configured = [session setCategory:AVAudioSessionCategoryPlayback mode:AVAudioSessionModeMoviePlayback options:0 error:&error];
    if (!configured) {
        NSLog(@"[appipairaq] Audio mix setup: %@", error);
        configured = [session setCategory:AVAudioSessionCategoryPlayback error:&error];
    }
    if (configured) {
        self.ownsAudioSession = YES;
        if (![session setActive:YES error:&error]) NSLog(@"[appipairaq] Audio activation: %@", error);
    } else NSLog(@"[appipairaq] Audio configuration: %@", error);
    self.player.muted = NO;
    self.player.volume = 1.0;
}
- (void)checkPlaybackReadiness:(NSUInteger)attempt {
    if (self.finished || !self.started) return;
    AVPlayerItem *item = self.player.currentItem;
    if (item.status == AVPlayerItemStatusFailed) {
        [self videoFailed:nil];
        return;
    }
    if (self.movieLayer.readyForDisplay && CMTimeGetSeconds(self.player.currentTime) > 0.0) {
        self.posterView.hidden = YES;
        return;
    }
    if (attempt >= 100) {
        NSLog(@"[appipairaq] Intro did not become ready: %@, status=%ld", item.error, (long)item.status);
        [self videoFailed:nil];
        return;
    }
    if (attempt == 15 || attempt == 40) {
        [self configureAudio];
        [self.player playImmediatelyAtRate:1.0];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.10 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self checkPlaybackReadiness:attempt+1];
    });
}
- (void)startPlayback {
    if (self.finished || !self.window) return;
    if (![self preparePlayer]) { self.posterView.hidden = NO; return; }
    if (self.started) {
        if (self.player.rate == 0.0) {
            [self configureAudio];
            [self.player playImmediatelyAtRate:1.0];
        }
        return;
    }
    self.started = YES;
    [self configureAudio];
    self.posterView.hidden = NO;
    [self.player playImmediatelyAtRate:1.0];
    [self checkPlaybackReadiness:0];
    NSLog(@"[appipairaq] Intro started: status=%ld", (long)self.player.currentItem.status);
}
- (void)restoreAudioSession {
    if (!self.ownsAudioSession) return;
    self.ownsAudioSession = NO;
    AVAudioSession *session = [AVAudioSession sharedInstance];
    if (self.previousAudioCategory && [session.category isEqualToString:AVAudioSessionCategoryPlayback])
        [session setCategory:self.previousAudioCategory mode:self.previousAudioMode ?: AVAudioSessionModeDefault options:self.previousAudioOptions error:NULL];
}
- (void)removePlaybackObserver {
    if (self.playbackObserver && self.player) {
        [self.player removeTimeObserver:self.playbackObserver];
        self.playbackObserver = nil;
    }
}
- (void)videoEnded:(NSNotification *)notification {
    if (![NSThread isMainThread]) { dispatch_async(dispatch_get_main_queue(), ^{ [self videoEnded:notification]; }); return; }
    if (self.finished) return;
    self.finished = YES;
    [self.player pause];
    [self removePlaybackObserver];
    self.posterView.image = AppIpaIraqPreparedPosterImage();
    self.posterView.hidden = NO;
    [self bringSubviewToFront:self.posterView];
    [self restoreAudioSession];
    NSLog(@"[appipairaq] Intro completed; final frame retained");
}
- (void)videoFailed:(NSNotification *)notification {
    if (![NSThread isMainThread]) { dispatch_async(dispatch_get_main_queue(), ^{ [self videoFailed:notification]; }); return; }
    NSLog(@"[appipairaq] Intro failed: %@ %@", notification.userInfo, self.player.currentItem.error);
    [self stopPlayback];
    self.posterView.image = AppIpaIraqPreparedPosterImage();
    self.posterView.hidden = NO;
}
- (void)stopPlayback {
    self.finished = YES;
    [self.player pause];
    [self removePlaybackObserver];
    [self restoreAudioSession];
}
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self stopPlayback];
    self.movieLayer.player = nil;
    [_player release]; [_movieLayer release]; [_posterView release];
    [_playbackObserver release]; [_previousAudioCategory release]; [_previousAudioMode release];
    [super dealloc];
}
@end


// ==========================================
// AppIpaIraq Modern Experience UI
// ==========================================

// ==========================================
// Roman / Silver theme (matched to the appipairaq crest)
// ==========================================

#define APPIPAIRAQ_SILVER(a)    [UIColor colorWithRed:0.76 green:0.78 blue:0.83 alpha:(a)]
#define APPIPAIRAQ_PEARL(a)     [UIColor colorWithRed:0.96 green:0.96 blue:0.98 alpha:(a)]
#define APPIPAIRAQ_STEEL(a)     [UIColor colorWithRed:0.52 green:0.55 blue:0.62 alpha:(a)]
#define APPIPAIRAQ_PARCHMENT(a) [UIColor colorWithRed:0.90 green:0.86 blue:0.79 alpha:(a)]
#define APPIPAIRAQ_OBSIDIAN(a)  [UIColor colorWithRed:0.07 green:0.07 blue:0.08 alpha:(a)]

// Roman inscription style (Copperplate) with safe fallbacks.
static UIFont *AppIpaIraqRomanFont(CGFloat size, BOOL bold) {
    return [UIFont systemFontOfSize:size weight:bold ? UIFontWeightSemibold : UIFontWeightRegular];
}
static UIFont *AppIpaIraqBookFont(CGFloat size, BOOL italic) {
    return [UIFont systemFontOfSize:size weight:UIFontWeightRegular];
}

// Self-contained vector art: no dependency on SF Symbols versions or fonts.
static UIImage *AppIpaIraqButtonGlyph(BOOL certificate) {
    UIGraphicsImageRenderer *renderer = [[[UIGraphicsImageRenderer alloc] initWithSize:CGSizeMake(32,32)] autorelease];
    return [renderer imageWithActions:^(UIGraphicsImageRendererContext *ctx) {
        UIColor *ink = [UIColor colorWithRed:0.16 green:0.19 blue:0.25 alpha:1];
        [ink setStroke]; [ink setFill];
        if (certificate) {
            UIBezierPath *doc = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(5,3,19,23) cornerRadius:3];
            doc.lineWidth = 1.9; [doc stroke];
            UIBezierPath *lines = [UIBezierPath bezierPath];
            [lines moveToPoint:CGPointMake(9,9)]; [lines addLineToPoint:CGPointMake(20,9)];
            [lines moveToPoint:CGPointMake(9,13)]; [lines addLineToPoint:CGPointMake(18,13)];
            [lines moveToPoint:CGPointMake(9,17)]; [lines addLineToPoint:CGPointMake(14,17)];
            lines.lineWidth=1.8; lines.lineCapStyle=kCGLineCapRound; [lines stroke];
            UIBezierPath *ribbon = [UIBezierPath bezierPath];
            [ribbon moveToPoint:CGPointMake(18,22)]; [ribbon addLineToPoint:CGPointMake(16,30)];
            [ribbon addLineToPoint:CGPointMake(21,27)]; [ribbon addLineToPoint:CGPointMake(26,30)];
            [ribbon addLineToPoint:CGPointMake(24,22)]; [ribbon closePath]; [ribbon fill];
            [[UIColor colorWithRed:0.96 green:0.97 blue:0.99 alpha:1] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(14.5,15,13,13)] fill];
            [ink setStroke];
            UIBezierPath *seal = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(15,15.5,12,12)];
            seal.lineWidth=1.7; [seal stroke];
            UIBezierPath *check=[UIBezierPath bezierPath];
            [check moveToPoint:CGPointMake(18,21)]; [check addLineToPoint:CGPointMake(20.5,23.5)]; [check addLineToPoint:CGPointMake(24,19.5)];
            check.lineWidth=1.8; check.lineCapStyle=kCGLineCapRound; check.lineJoinStyle=kCGLineJoinRound; [check stroke];
        } else {
            UIBezierPath *pad=[UIBezierPath bezierPath];
            [pad moveToPoint:CGPointMake(9,8)]; [pad addLineToPoint:CGPointMake(23,8)];
            [pad addQuadCurveToPoint:CGPointMake(30,21) controlPoint:CGPointMake(28,8)];
            [pad addQuadCurveToPoint:CGPointMake(24,25) controlPoint:CGPointMake(31,28)];
            [pad addLineToPoint:CGPointMake(19,20)]; [pad addLineToPoint:CGPointMake(13,20)];
            [pad addLineToPoint:CGPointMake(8,25)]; [pad addQuadCurveToPoint:CGPointMake(2,21) controlPoint:CGPointMake(1,28)];
            [pad addQuadCurveToPoint:CGPointMake(9,8) controlPoint:CGPointMake(4,8)]; [pad closePath];
            pad.lineWidth=2.0; pad.lineJoinStyle=kCGLineJoinRound; [pad stroke];
            UIBezierPath *cross=[UIBezierPath bezierPath];
            [cross moveToPoint:CGPointMake(6.5,15)]; [cross addLineToPoint:CGPointMake(13.5,15)];
            [cross moveToPoint:CGPointMake(10,11.5)]; [cross addLineToPoint:CGPointMake(10,18.5)];
            cross.lineWidth=2; cross.lineCapStyle=kCGLineCapRound; [cross stroke];
            for (NSValue *value in @[[NSValue valueWithCGPoint:CGPointMake(22,12)], [NSValue valueWithCGPoint:CGPointMake(25,16)]]) {
                CGPoint p=value.CGPointValue; [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(p.x-1.6,p.y-1.6,3.2,3.2)] fill];
            }
        }
    }];
}

// ——— ✦ ——— divider, same motif as under the crest.
static UIView *AppIpaIraqOrnamentView(void) {
    UIView *root = [UIView new];
    root.translatesAutoresizingMaskIntoConstraints = NO;
    root.userInteractionEnabled = NO;

    UIView *diamond = [UIView new];
    diamond.translatesAutoresizingMaskIntoConstraints = NO;
    diamond.backgroundColor = APPIPAIRAQ_OBSIDIAN(0.88);
    diamond.transform = CGAffineTransformMakeRotation(M_PI_4);
    diamond.layer.shadowColor = APPIPAIRAQ_PEARL(1.0).CGColor;
    diamond.layer.shadowOpacity = 1.0;
    diamond.layer.shadowRadius = 3.0;
    diamond.layer.shadowOffset = CGSizeZero;
    [root addSubview:diamond];

    [NSLayoutConstraint activateConstraints:@[
        [diamond.centerXAnchor constraintEqualToAnchor:root.centerXAnchor],
        [diamond.centerYAnchor constraintEqualToAnchor:root.centerYAnchor],
        [diamond.widthAnchor constraintEqualToConstant:7],
        [diamond.heightAnchor constraintEqualToConstant:7],
    ]];

    for (int i = 0; i < 2; i++) {
        UIView *line = [UIView new];
        line.translatesAutoresizingMaskIntoConstraints = NO;
        line.backgroundColor = APPIPAIRAQ_STEEL(0.70);
        [root addSubview:line];

        NSLayoutConstraint *edge =
            (i == 0) ? [line.trailingAnchor constraintEqualToAnchor:diamond.leadingAnchor constant:-9]
                     : [line.leadingAnchor constraintEqualToAnchor:diamond.trailingAnchor constant:9];
        [NSLayoutConstraint activateConstraints:@[
            edge,
            [line.centerYAnchor constraintEqualToAnchor:root.centerYAnchor],
            [line.heightAnchor constraintEqualToConstant:1],
            [line.widthAnchor constraintEqualToConstant:58],
        ]];
    }
    return root;
}

// ==========================================
// Liquid-glass panel (pearl / parchment / silver rim)
// ==========================================

@interface AppIpaIraqGlassPanel : UIView
@property (nonatomic, strong) UIVisualEffectView *blurView;
@property (nonatomic, strong) CAGradientLayer *borderGradient;
@property (nonatomic, strong) CAShapeLayer *borderMask;
@property (nonatomic, strong) CAGradientLayer *shimmerLayer;
@property (nonatomic, strong) CAGradientLayer *specularLayer;
@property (nonatomic, strong) CAGradientLayer *depthLayer;
@end

#define APPIPAIRAQ_PANEL_RADIUS 36.0

@implementation AppIpaIraqGlassPanel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.translatesAutoresizingMaskIntoConstraints = NO;
        self.backgroundColor = UIColor.clearColor;
        self.layer.cornerRadius = APPIPAIRAQ_PANEL_RADIUS;
        self.layer.shadowColor = APPIPAIRAQ_SILVER(1.0).CGColor;
        self.layer.shadowOpacity = 0.34;
        self.layer.shadowRadius = 34.0;
        self.layer.shadowOffset = CGSizeMake(0, 16);

        UIBlurEffect *blur = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterialLight];
        _blurView = [[UIVisualEffectView alloc] initWithEffect:blur];
        _blurView.translatesAutoresizingMaskIntoConstraints = NO;
        _blurView.layer.cornerRadius = APPIPAIRAQ_PANEL_RADIUS;
        _blurView.layer.masksToBounds = YES;
        [self addSubview:_blurView];

        // warm parchment tint (the crest background)
        UIView *tint = [UIView new];
        tint.translatesAutoresizingMaskIntoConstraints = NO;
        tint.userInteractionEnabled = NO;
        tint.backgroundColor = APPIPAIRAQ_PARCHMENT(0.30);
        [_blurView.contentView addSubview:tint];

        // glass depth: bright top, clear middle, steel bottom
        _depthLayer = [CAGradientLayer layer];
        _depthLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.30].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor,
            (id)APPIPAIRAQ_STEEL(0.18).CGColor
        ];
        _depthLayer.locations = @[@0.0, @0.48, @1.0];
        _depthLayer.startPoint = CGPointMake(0.5, 0.0);
        _depthLayer.endPoint = CGPointMake(0.5, 1.0);
        [_blurView.contentView.layer addSublayer:_depthLayer];

        // liquid-glass specular highlight on the upper half
        _specularLayer = [CAGradientLayer layer];
        _specularLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.52].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.16].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor
        ];
        _specularLayer.locations = @[@0.0, @0.40, @1.0];
        _specularLayer.startPoint = CGPointMake(0.25, 0.0);
        _specularLayer.endPoint = CGPointMake(0.75, 1.0);
        [_blurView.contentView.layer addSublayer:_specularLayer];

        // soft metallic glint that sweeps across the glass
        _shimmerLayer = [CAGradientLayer layer];
        _shimmerLayer.colors = @[
            (id)APPIPAIRAQ_PEARL(0.00).CGColor,
            (id)APPIPAIRAQ_PEARL(0.16).CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.46].CGColor,
            (id)APPIPAIRAQ_PEARL(0.16).CGColor,
            (id)APPIPAIRAQ_PEARL(0.00).CGColor
        ];
        _shimmerLayer.locations = @[@0.0, @0.34, @0.50, @0.66, @1.0];
        _shimmerLayer.startPoint = CGPointMake(0, 0.25);
        _shimmerLayer.endPoint = CGPointMake(1, 0.75);
        [_blurView.contentView.layer addSublayer:_shimmerLayer];

        // polished silver rim light
        _borderGradient = [CAGradientLayer layer];
        _borderGradient.colors = @[
            (id)APPIPAIRAQ_PEARL(1.0).CGColor,
            (id)APPIPAIRAQ_SILVER(0.90).CGColor,
            (id)APPIPAIRAQ_PEARL(1.0).CGColor,
            (id)APPIPAIRAQ_STEEL(0.80).CGColor,
            (id)APPIPAIRAQ_PEARL(1.0).CGColor
        ];
        _borderGradient.locations = @[@0.0, @0.24, @0.52, @0.76, @1.0];
        _borderGradient.startPoint = CGPointMake(0, 0);
        _borderGradient.endPoint = CGPointMake(1, 1);

        _borderMask = [CAShapeLayer layer];
        _borderMask.fillColor = UIColor.clearColor.CGColor;
        _borderMask.strokeColor = UIColor.whiteColor.CGColor;
        _borderMask.lineWidth = 1.8;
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
        [UIBezierPath bezierPathWithRoundedRect:self.bounds cornerRadius:APPIPAIRAQ_PANEL_RADIUS].CGPath;

    self.borderGradient.frame = self.bounds;
    self.borderMask.frame = self.bounds;
    self.borderMask.path =
        [UIBezierPath bezierPathWithRoundedRect:CGRectInset(self.bounds, 0.9, 0.9)
                                    cornerRadius:APPIPAIRAQ_PANEL_RADIUS - 0.9].CGPath;

    CGFloat w = MAX(self.bounds.size.width, 1.0);
    CGFloat h = self.bounds.size.height;
    self.depthLayer.frame = self.bounds;
    self.specularLayer.frame = CGRectMake(0, 0, w, h * 0.46);
    self.shimmerLayer.frame = CGRectMake(-w * 0.70, 0, w * 0.60, h);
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

    // glint crosses the glass, then rests, then crosses again
    CGFloat travel = MAX(self.bounds.size.width, 320.0) * 1.9;
    CAKeyframeAnimation *sweep = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    sweep.values = @[@0, @(travel), @(travel)];
    sweep.keyTimes = @[@0.0, @0.56, @1.0];
    sweep.duration = 4.8;
    sweep.beginTime = CACurrentMediaTime() + 0.6;
    sweep.repeatCount = HUGE_VALF;
    sweep.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.shimmerLayer addAnimation:sweep forKey:@"appipairaq.panel.shimmer"];

    CABasicAnimation *shadowPulse = [CABasicAnimation animationWithKeyPath:@"shadowOpacity"];
    shadowPulse.fromValue = @0.20;
    shadowPulse.toValue = @0.58;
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
            (id)[UIColor colorWithRed:0.014 green:0.014 blue:0.017 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.085 green:0.090 blue:0.105 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.270 green:0.280 blue:0.310 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.040 green:0.040 blue:0.047 alpha:1.0].CGColor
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
            blue.color = [UIColor colorWithRed:0.93 green:0.95 blue:1.00 alpha:0.88].CGColor;

            CAEmitterCell *gold = [CAEmitterCell emitterCell];
            gold.contents = (__bridge id)dot.CGImage;
            gold.birthRate = 3.2;
            gold.lifetime = 10.0;
            gold.velocity = 13.0;
            gold.velocityRange = 16.0;
            gold.scale = 0.024;
            gold.scaleRange = 0.014;
            gold.alphaSpeed = -0.07;
            gold.color = [UIColor colorWithRed:0.97 green:0.92 blue:0.82 alpha:0.80].CGColor;

            CAEmitterCell *violet = [CAEmitterCell emitterCell];
            violet.contents = (__bridge id)dot.CGImage;
            violet.birthRate = 2.4;
            violet.lifetime = 12.0;
            violet.velocity = 11.0;
            violet.velocityRange = 14.0;
            violet.scale = 0.022;
            violet.scaleRange = 0.012;
            violet.alphaSpeed = -0.06;
            violet.color = [UIColor colorWithRed:0.62 green:0.66 blue:0.74 alpha:0.70].CGColor;

            // rare warm sword-spark
            CAEmitterCell *spark = [CAEmitterCell emitterCell];
            spark.contents = (__bridge id)dot.CGImage;
            spark.birthRate = 1.4;
            spark.lifetime = 5.0;
            spark.velocity = 30.0;
            spark.velocityRange = 22.0;
            spark.yAcceleration = -6.0;
            spark.scale = 0.018;
            spark.scaleRange = 0.010;
            spark.alphaSpeed = -0.20;
            spark.color = [UIColor colorWithRed:1.00 green:0.78 blue:0.45 alpha:0.90].CGColor;

            _emitter.emitterCells = @[blue, gold, violet, spark];
        }

        [self.layer addSublayer:_emitter];

        [self addGlowWithColor:[UIColor colorWithRed:0.86 green:0.88 blue:0.95 alpha:0.24]
                        center:CGPointMake(0.10, 0.18)
                          size:330
                         delay:0.0];
        [self addGlowWithColor:[UIColor colorWithRed:0.96 green:0.90 blue:0.78 alpha:0.20]
                        center:CGPointMake(0.88, 0.14)
                          size:300
                         delay:0.7];
        [self addGlowWithColor:[UIColor colorWithRed:0.55 green:0.60 blue:0.70 alpha:0.24]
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
        (id)[UIColor colorWithRed:0.045 green:0.045 blue:0.055 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.310 green:0.320 blue:0.370 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.120 green:0.125 blue:0.145 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.060 green:0.060 blue:0.070 alpha:1.0].CGColor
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
@property (nonatomic, strong) CAGradientLayer *sheen;
@property (nonatomic, strong) CAGradientLayer *glint;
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
        _surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.26];
        _surface.layer.cornerRadius = 22;
        _surface.layer.borderWidth = 1.2;
        _surface.layer.borderColor = APPIPAIRAQ_PEARL(0.80).CGColor;
        _surface.clipsToBounds = YES;
        [self addSubview:_surface];

        // glass highlight on the upper half
        _sheen = [CAGradientLayer layer];
        _sheen.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.46].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor
        ];
        _sheen.startPoint = CGPointMake(0.5, 0.0);
        _sheen.endPoint = CGPointMake(0.5, 1.0);
        [_surface.layer addSublayer:_sheen];

        // metallic glint that slides across now and then
        _glint = [CAGradientLayer layer];
        _glint.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.62].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor
        ];
        _glint.locations = @[@0.0, @0.5, @1.0];
        _glint.startPoint = CGPointMake(0.0, 0.3);
        _glint.endPoint = CGPointMake(1.0, 0.7);
        [_surface.layer addSublayer:_glint];

        UIView *iconContainer = [UIView new];
        iconContainer.translatesAutoresizingMaskIntoConstraints = NO;
        iconContainer.userInteractionEnabled = NO;
        iconContainer.layer.cornerRadius = 16;
        iconContainer.layer.borderWidth = 1;
        iconContainer.layer.borderColor = APPIPAIRAQ_PEARL(0.95).CGColor;
        iconContainer.clipsToBounds = YES;
        [_surface addSubview:iconContainer];

        _accent = [CAGradientLayer layer];
        _accent.colors = @[(id)[UIColor colorWithWhite:1.0 alpha:0.90].CGColor, (id)[UIColor colorWithRed:0.76 green:0.80 blue:0.87 alpha:0.72].CGColor];
        _accent.startPoint = CGPointMake(0, 0);
        _accent.endPoint = CGPointMake(1, 1);
        [iconContainer.layer insertSublayer:_accent atIndex:0];

        _iconView = [[UIImageView alloc] initWithImage:AppIpaIraqButtonGlyph(![systemIcon isEqualToString:@"gamecontroller.fill"])];
        _iconView.translatesAutoresizingMaskIntoConstraints = NO;
        _iconView.tintColor = APPIPAIRAQ_OBSIDIAN(0.92);
        _iconView.contentMode = UIViewContentModeScaleAspectFit;
        [iconContainer addSubview:_iconView];

        _mainLabel = [UILabel new];
        _mainLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _mainLabel.text = title;
        _mainLabel.textColor = APPIPAIRAQ_OBSIDIAN(1.0);
        _mainLabel.font = AppIpaIraqRomanFont(15, YES);
        _mainLabel.adjustsFontSizeToFitWidth = YES;
        _mainLabel.minimumScaleFactor = 0.75;
        _mainLabel.textAlignment = NSTextAlignmentRight;
        [_surface addSubview:_mainLabel];

        _detailLabel = [UILabel new];
        _detailLabel.translatesAutoresizingMaskIntoConstraints = NO;
        _detailLabel.text = detail;
        _detailLabel.textColor = [UIColor colorWithWhite:0.28 alpha:1.0];
        _detailLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
        _detailLabel.textAlignment = NSTextAlignmentRight;
        [_surface addSubview:_detailLabel];

        _chevron = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"chevron.left"]];
        _chevron.translatesAutoresizingMaskIntoConstraints = NO;
        _chevron.tintColor = [UIColor colorWithWhite:0.30 alpha:1.0];
        [_surface addSubview:_chevron];

        [NSLayoutConstraint activateConstraints:@[
            [_surface.topAnchor constraintEqualToAnchor:self.topAnchor],
            [_surface.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
            [_surface.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
            [_surface.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],

            [iconContainer.trailingAnchor constraintEqualToAnchor:_surface.trailingAnchor constant:-12],
            [iconContainer.centerYAnchor constraintEqualToAnchor:_surface.centerYAnchor],
            [iconContainer.widthAnchor constraintEqualToConstant:44],
            [iconContainer.heightAnchor constraintEqualToConstant:44],

            [_iconView.centerXAnchor constraintEqualToAnchor:iconContainer.centerXAnchor],
            [_iconView.centerYAnchor constraintEqualToAnchor:iconContainer.centerYAnchor],
            [_iconView.widthAnchor constraintEqualToConstant:30],
            [_iconView.heightAnchor constraintEqualToConstant:30],

            [_mainLabel.trailingAnchor constraintEqualToAnchor:iconContainer.leadingAnchor constant:-12],
            [_mainLabel.topAnchor constraintEqualToAnchor:_surface.topAnchor constant:13],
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
    self.sheen.frame = CGRectMake(0, 0, self.bounds.size.width, self.bounds.size.height * 0.5);
    self.glint.frame = CGRectMake(-70, 0, 70, self.bounds.size.height);
}

- (void)didMoveToWindow {
    [super didMoveToWindow];
    if (!self.window) return;

    [self.glint removeAnimationForKey:@"appipairaq.btn.glint"];
    CGFloat travel = MAX(self.bounds.size.width, 300.0) + 150.0;
    CAKeyframeAnimation *sweep = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    sweep.values = @[@0, @(travel), @(travel)];
    sweep.keyTimes = @[@0.0, @0.42, @1.0];
    sweep.duration = 5.4;
    sweep.repeatCount = HUGE_VALF;
    sweep.beginTime = CACurrentMediaTime() + 1.1 + (CGFloat)(self.hash % 3) * 0.7;
    sweep.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.glint addAnimation:sweep forKey:@"appipairaq.btn.glint"];
}

- (void)pressDown {
    [UIView animateWithDuration:0.12 animations:^{
        self.transform = CGAffineTransformMakeScale(0.975, 0.975);
        self.surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.44];
    }];
}

- (void)pressUp {
    [UIView animateWithDuration:0.20
                          delay:0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.transform = CGAffineTransformIdentity;
        self.surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.26];
    } completion:nil];
}

@end

static NSDictionary<NSString *, NSDictionary<NSString *, NSString *> *> *AppIpaIraqLanguageTable(void) {
    static NSDictionary *table = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        table = [@{
            @"ar": @{
                @"title": @"مرحباً بك في appipairaq",
                @"subtitle": @"تطبيقات IPA والألعاب المميزة والدعم في مكان واحد.",
                @"library": @"مكتبة التطبيقات والألعاب",
                @"help": @"للمساعدة & شراء شهادة",
                @"thanks": @"شكراً 🖤",
                @"subscribeContinue": @"اشترك ثم تابع الاستخدام 🖤",
                @"dontShow": @"لا تظهر هذه الرسالة مجدداً",
                @"chooseLanguage": @"اختر اللغة",
                @"cancel": @"إلغاء"
            },
            @"en": @{
                @"title": @"Welcome to appipairaq",
                @"subtitle": @"IPA apps, premium games, and support in one place.",
                @"library": @"Apps & Games Library",
                @"help": @"Help & Buy a Certificate",
                @"thanks": @"Thank you 🖤",
                @"subscribeContinue": @"Subscribe, then continue 🖤",
                @"dontShow": @"Don't show this message again",
                @"chooseLanguage": @"Choose language",
                @"cancel": @"Cancel"
            },
            @"es": @{
                @"title": @"Bienvenido a appipairaq",
                @"subtitle": @"Apps IPA, juegos destacados y soporte en un solo lugar.",
                @"library": @"Biblioteca de apps y juegos",
                @"help": @"Ayuda y compra de certificados",
                @"thanks": @"Gracias 🖤",
                @"subscribeContinue": @"Suscríbete y continúa 🖤",
                @"dontShow": @"No mostrar este mensaje de nuevo",
                @"chooseLanguage": @"Elegir idioma",
                @"cancel": @"Cancelar"
            },
            @"fr": @{
                @"title": @"Bienvenue sur appipairaq",
                @"subtitle": @"Applications IPA, jeux premium et assistance au même endroit.",
                @"library": @"Bibliothèque d’apps et de jeux",
                @"help": @"Aide et achat de certificat",
                @"thanks": @"Merci 🖤",
                @"subscribeContinue": @"Abonnez-vous puis continuez 🖤",
                @"dontShow": @"Ne plus afficher ce message",
                @"chooseLanguage": @"Choisir la langue",
                @"cancel": @"Annuler"
            },
            @"de": @{
                @"title": @"Willkommen bei appipairaq",
                @"subtitle": @"IPA-Apps, Premium-Spiele und Support an einem Ort.",
                @"library": @"App- und Spielebibliothek",
                @"help": @"Hilfe & Zertifikat kaufen",
                @"thanks": @"Danke 🖤",
                @"subscribeContinue": @"Abonnieren und fortfahren 🖤",
                @"dontShow": @"Diese Nachricht nicht mehr anzeigen",
                @"chooseLanguage": @"Sprache wählen",
                @"cancel": @"Abbrechen"
            },
            @"tr": @{
                @"title": @"appipairaq'ya hoş geldiniz",
                @"subtitle": @"IPA uygulamaları, özel oyunlar ve destek tek yerde.",
                @"library": @"Uygulama ve oyun kütüphanesi",
                @"help": @"Yardım ve sertifika satın al",
                @"thanks": @"Teşekkürler 🖤",
                @"subscribeContinue": @"Abone ol ve devam et 🖤",
                @"dontShow": @"Bu mesajı tekrar gösterme",
                @"chooseLanguage": @"Dil seç",
                @"cancel": @"İptal"
            },
            @"ru": @{
                @"title": @"Добро пожаловать в appipairaq",
                @"subtitle": @"IPA-приложения, премиум-игры и поддержка в одном месте.",
                @"library": @"Библиотека приложений и игр",
                @"help": @"Помощь и покупка сертификата",
                @"thanks": @"Спасибо 🖤",
                @"subscribeContinue": @"Подпишитесь и продолжите 🖤",
                @"dontShow": @"Больше не показывать это сообщение",
                @"chooseLanguage": @"Выберите язык",
                @"cancel": @"Отмена"
            },
            @"fa": @{
                @"title": @"به appipairaq خوش آمدید",
                @"subtitle": @"برنامه‌های IPA، بازی‌های ویژه و پشتیبانی در یک مکان.",
                @"library": @"کتابخانه برنامه‌ها و بازی‌ها",
                @"help": @"راهنمایی و خرید گواهی",
                @"thanks": @"سپاس 🖤",
                @"subscribeContinue": @"عضو شوید و ادامه دهید 🖤",
                @"dontShow": @"این پیام دوباره نمایش داده نشود",
                @"chooseLanguage": @"انتخاب زبان",
                @"cancel": @"لغو"
            },
            @"zh": @{
                @"title": @"欢迎使用 appipairaq",
                @"subtitle": @"IPA 应用、精选游戏和支持，一站式获取。",
                @"library": @"应用与游戏库",
                @"help": @"帮助与购买证书",
                @"thanks": @"谢谢 🖤",
                @"subscribeContinue": @"订阅后继续 🖤",
                @"dontShow": @"不再显示此消息",
                @"chooseLanguage": @"选择语言",
                @"cancel": @"取消"
            },
            @"hi": @{
                @"title": @"appipairaq में आपका स्वागत है",
                @"subtitle": @"IPA ऐप्स, चुनिंदा गेम और सहायता एक ही जगह।",
                @"library": @"ऐप्स और गेम लाइब्रेरी",
                @"help": @"सहायता और प्रमाणपत्र खरीदें",
                @"thanks": @"धन्यवाद 🖤",
                @"subscribeContinue": @"सदस्यता लें और जारी रखें 🖤",
                @"dontShow": @"यह संदेश दोबारा न दिखाएँ",
                @"chooseLanguage": @"भाषा चुनें",
                @"cancel": @"रद्द करें"
            }
        } retain];
    });
    return table;
}

static NSArray<NSDictionary<NSString *, NSString *> *> *AppIpaIraqLanguageChoices(void) {
    static NSArray *choices = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
    choices = [@[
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
    ] retain];
    });
    return choices;
}

static BOOL AppIpaIraqLanguageIsRTL(NSString *code) {
    return [code isEqualToString:@"ar"] || [code isEqualToString:@"fa"];
}

static NSString *AppIpaIraqLocalized(NSString *code, NSString *key) {
    NSDictionary *language = AppIpaIraqLanguageTable()[code ?: @"ar"];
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
@property (nonatomic, strong) CAGradientLayer *ringGradient;
@property (nonatomic, strong) CAGradientLayer *ctaGradient;
@property (nonatomic, strong) CAGradientLayer *ctaGlint;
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
@property (nonatomic, retain) UIView *languageOverlay;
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
    [self removeHeaderCloseAffordances];
    [self.videoView startPlayback];
    if (self.panel.alpha < 0.99) [self animateEntrance];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    [self removeHeaderCloseAffordances];

    CGRect cta = self.thanksButton.bounds;
    self.ctaGradient.frame = cta;
    self.ctaGlint.frame = CGRectMake(-80, 0, 80, cta.size.height);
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
    self.view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.66];

    AppIpaIraqAuroraView *aurora = [AppIpaIraqAuroraView new];
    aurora.translatesAutoresizingMaskIntoConstraints = NO;
    aurora.alpha = 0.18;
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
    topGlow.alpha = 0.24;
    topGlow.backgroundColor = APPIPAIRAQ_PEARL(0.16);
    topGlow.layer.cornerRadius = 100;
    topGlow.layer.shadowColor = APPIPAIRAQ_SILVER(1.0).CGColor;
    topGlow.layer.shadowOpacity = 0.50;
    topGlow.layer.shadowRadius = 56;
    [self.view addSubview:topGlow];

    self.panel = [AppIpaIraqGlassPanel new];
    self.panel.alpha = 0.0;
    self.panel.transform =
        CGAffineTransformConcat(CGAffineTransformMakeTranslation(0, 28),
                                CGAffineTransformMakeScale(0.94, 0.94));
    [self.view addSubview:self.panel];

    // ---- wordmark: appipairaq (Roman inscription face, engraved look) ----
    NSShadow *emboss = [NSShadow new];
    emboss.shadowColor = APPIPAIRAQ_PEARL(0.95);
    emboss.shadowOffset = CGSizeMake(0, 1.2);
    emboss.shadowBlurRadius = 0.6;

    UILabel *wordmark = [UILabel new];
    wordmark.translatesAutoresizingMaskIntoConstraints = NO;
    wordmark.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    wordmark.textAlignment = NSTextAlignmentCenter;
    wordmark.adjustsFontSizeToFitWidth = YES;
    wordmark.minimumScaleFactor = 0.6;
    wordmark.attributedText =
        [[NSAttributedString alloc] initWithString:@"appipairaq"
                                        attributes:@{
            NSFontAttributeName: AppIpaIraqRomanFont(31, YES),
            NSForegroundColorAttributeName: APPIPAIRAQ_OBSIDIAN(1.0),
            NSKernAttributeName: @(2.6),
            NSShadowAttributeName: emboss
        }];
    [self.panel addSubview:wordmark];

    UIView *ornament = AppIpaIraqOrnamentView();
    [self.panel addSubview:ornament];

    // ---- logo medallion with a rotating polished-silver rim ----
    UIView *logoShell = [UIView new];
    self.logoShell = logoShell;
    logoShell.translatesAutoresizingMaskIntoConstraints = NO;
    logoShell.backgroundColor = APPIPAIRAQ_PARCHMENT(0.42);
    logoShell.layer.cornerRadius = 35;
    logoShell.layer.shadowColor = APPIPAIRAQ_SILVER(1.0).CGColor;
    logoShell.layer.shadowOpacity = 0.36;
    logoShell.layer.shadowRadius = 26;
    logoShell.layer.shadowOffset = CGSizeZero;
    [self.panel addSubview:logoShell];

    self.videoView = [[[AppIpaIraqVideoView alloc] initWithFrame:CGRectZero] autorelease];
    [logoShell addSubview:self.videoView];

    CAGradientLayer *ringGrad = [CAGradientLayer layer];
    ringGrad.type = kCAGradientLayerConic;
    ringGrad.frame = CGRectMake(0, 0, 124, 124);
    ringGrad.colors = @[
        (id)APPIPAIRAQ_PEARL(1.0).CGColor,
        (id)APPIPAIRAQ_STEEL(1.0).CGColor,
        (id)[UIColor colorWithWhite:0.22 alpha:1.0].CGColor,
        (id)APPIPAIRAQ_STEEL(1.0).CGColor,
        (id)APPIPAIRAQ_PEARL(1.0).CGColor,
        (id)APPIPAIRAQ_STEEL(1.0).CGColor,
        (id)[UIColor colorWithWhite:0.22 alpha:1.0].CGColor,
        (id)APPIPAIRAQ_STEEL(1.0).CGColor,
        (id)APPIPAIRAQ_PEARL(1.0).CGColor
    ];
    ringGrad.startPoint = CGPointMake(0.5, 0.5);
    ringGrad.endPoint = CGPointMake(0.5, 0.0);

    CAShapeLayer *ringMask = [CAShapeLayer layer];
    ringMask.frame = ringGrad.bounds;
    ringMask.fillColor = UIColor.clearColor.CGColor;
    ringMask.strokeColor = UIColor.whiteColor.CGColor;
    ringMask.lineWidth = 3.2;
    ringMask.path =
        [UIBezierPath bezierPathWithRoundedRect:CGRectInset(ringGrad.bounds, 1.6, 1.6)
                                    cornerRadius:33.4].CGPath;
    ringGrad.mask = ringMask;
    [logoShell.layer addSublayer:ringGrad];
    self.ringGradient = ringGrad;

    CAKeyframeAnimation *spin = [CAKeyframeAnimation animationWithKeyPath:@"endPoint"];
    spin.values = @[
        [NSValue valueWithCGPoint:CGPointMake(0.50, 0.00)],
        [NSValue valueWithCGPoint:CGPointMake(0.85, 0.15)],
        [NSValue valueWithCGPoint:CGPointMake(1.00, 0.50)],
        [NSValue valueWithCGPoint:CGPointMake(0.85, 0.85)],
        [NSValue valueWithCGPoint:CGPointMake(0.50, 1.00)],
        [NSValue valueWithCGPoint:CGPointMake(0.15, 0.85)],
        [NSValue valueWithCGPoint:CGPointMake(0.00, 0.50)],
        [NSValue valueWithCGPoint:CGPointMake(0.15, 0.15)],
        [NSValue valueWithCGPoint:CGPointMake(0.50, 0.00)]
    ];
    spin.duration = 6.0;
    spin.repeatCount = HUGE_VALF;
    [ringGrad addAnimation:spin forKey:@"appipairaq.logo.ring"];

    // ---- language pill ----
    self.languageButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.languageButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.languageButton.tintColor = APPIPAIRAQ_OBSIDIAN(1.0);
    self.languageButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.34];
    self.languageButton.layer.cornerRadius = 18;
    self.languageButton.layer.borderWidth = 1;
    self.languageButton.layer.borderColor = APPIPAIRAQ_PEARL(0.85).CGColor;
    self.languageButton.titleLabel.font = AppIpaIraqRomanFont(11, YES);
    [self.languageButton setTitleColor:APPIPAIRAQ_OBSIDIAN(1.0) forState:UIControlStateNormal];
    [self.languageButton addTarget:self action:@selector(showLanguagePicker)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.languageButton];

    // ---- welcome line + subtitle ----
    self.titleLabel = [UILabel new];
    self.titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.titleLabel.textColor = APPIPAIRAQ_OBSIDIAN(0.92);
    self.titleLabel.font = AppIpaIraqRomanFont(17, YES);
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    self.titleLabel.numberOfLines = 2;
    self.titleLabel.adjustsFontSizeToFitWidth = YES;
    self.titleLabel.minimumScaleFactor = 0.8;
    [self.panel addSubview:self.titleLabel];

    self.subtitleLabel = [UILabel new];
    self.subtitleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.subtitleLabel.textColor = [UIColor colorWithWhite:0.22 alpha:1.0];
    self.subtitleLabel.font = AppIpaIraqBookFont(14, NO);
    self.subtitleLabel.textAlignment = NSTextAlignmentCenter;
    self.subtitleLabel.numberOfLines = 0;
    [self.panel addSubview:self.subtitleLabel];

    // ---- action buttons (polished silver icon plates) ----
    NSArray *metal = @[
        (id)APPIPAIRAQ_PEARL(1.0).CGColor,
        (id)APPIPAIRAQ_SILVER(1.0).CGColor,
        (id)APPIPAIRAQ_STEEL(1.0).CGColor,
        (id)APPIPAIRAQ_SILVER(1.0).CGColor
    ];

    self.libraryButton =
        [[AppIpaIraqActionButton alloc] initWithTitle:@""
                                          detail:@"@ipappiraq"
                                      systemIcon:@"gamecontroller.fill"
                                    accentColors:metal];
    [self.libraryButton addTarget:self action:@selector(openLibrary)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.libraryButton];

    self.helpButton =
        [[AppIpaIraqActionButton alloc] initWithTitle:@""
                                          detail:@"@vipmahd"
                                      systemIcon:@"doc.badge.checkmark"
                                    accentColors:metal];
    [self.helpButton addTarget:self action:@selector(openHelp)
                  forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.helpButton];

    // ---- primary CTA: brushed-silver pill with a travelling glint ----
    self.thanksButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.thanksButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.thanksButton.layer.cornerRadius = 20;
    self.thanksButton.layer.masksToBounds = YES;
    self.thanksButton.layer.borderWidth = 1.4;
    self.thanksButton.layer.borderColor = APPIPAIRAQ_PEARL(1.0).CGColor;
    self.thanksButton.titleLabel.font = AppIpaIraqRomanFont(15, YES);
    [self.thanksButton setTitleColor:APPIPAIRAQ_OBSIDIAN(1.0) forState:UIControlStateNormal];
    [self.thanksButton addTarget:self action:@selector(primaryCTAAction) forControlEvents:UIControlEventTouchUpInside];
    [self.panel addSubview:self.thanksButton];

    self.ctaGradient = [CAGradientLayer layer];
    self.ctaGradient.colors = @[
        (id)APPIPAIRAQ_PEARL(1.0).CGColor,
        (id)APPIPAIRAQ_SILVER(1.0).CGColor,
        (id)[UIColor colorWithRed:0.97 green:0.97 blue:0.99 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.66 green:0.69 blue:0.76 alpha:1.0].CGColor,
        (id)APPIPAIRAQ_PEARL(1.0).CGColor
    ];
    self.ctaGradient.locations = @[@0.0, @0.28, @0.50, @0.78, @1.0];
    self.ctaGradient.startPoint = CGPointMake(0, 0);
    self.ctaGradient.endPoint = CGPointMake(1, 1);
    [self.thanksButton.layer insertSublayer:self.ctaGradient atIndex:0];

    self.ctaGlint = [CAGradientLayer layer];
    self.ctaGlint.colors = @[
        (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:0.75].CGColor,
        (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor
    ];
    self.ctaGlint.locations = @[@0.0, @0.5, @1.0];
    self.ctaGlint.startPoint = CGPointMake(0.0, 0.3);
    self.ctaGlint.endPoint = CGPointMake(1.0, 0.7);
    [self.thanksButton.layer insertSublayer:self.ctaGlint atIndex:1];

    CAKeyframeAnimation *ctaSweep = [CAKeyframeAnimation animationWithKeyPath:@"transform.translation.x"];
    ctaSweep.values = @[@0, @900, @900];
    ctaSweep.keyTimes = @[@0.0, @0.50, @1.0];
    ctaSweep.duration = 4.2;
    ctaSweep.repeatCount = HUGE_VALF;
    ctaSweep.beginTime = CACurrentMediaTime() + 1.2;
    ctaSweep.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
    [self.ctaGlint addAnimation:ctaSweep forKey:@"appipairaq.cta.glint"];

    // ---- "don't show again" row ----
    UIView *preference = [UIView new];
    preference.translatesAutoresizingMaskIntoConstraints = NO;
    preference.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.30];
    preference.layer.cornerRadius = 18;
    preference.layer.borderWidth = 1;
    preference.layer.borderColor = APPIPAIRAQ_PEARL(0.70).CGColor;
    [self.panel addSubview:preference];

    UIImageSymbolConfiguration *eyeConfig = [UIImageSymbolConfiguration configurationWithPointSize:19 weight:UIImageSymbolWeightMedium];
    UIImageView *eye = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"eye.slash" withConfiguration:eyeConfig]];
    eye.contentMode = UIViewContentModeScaleAspectFit;
    eye.translatesAutoresizingMaskIntoConstraints = NO;
    eye.tintColor = [UIColor colorWithWhite:0.30 alpha:1.0];
    [preference addSubview:eye];

    self.preferenceLabel = [UILabel new];
    self.preferenceLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.preferenceLabel.textColor = [UIColor colorWithWhite:0.15 alpha:1.0];
    self.preferenceLabel.font = AppIpaIraqBookFont(13, NO);
    self.preferenceLabel.numberOfLines = 2;
    [preference addSubview:self.preferenceLabel];

    self.hideSwitch = [UISwitch new];
    self.hideSwitch.translatesAutoresizingMaskIntoConstraints = NO;
    self.hideSwitch.on = NO;
    self.hideSwitch.onTintColor = [UIColor colorWithRed:0.42 green:0.46 blue:0.54 alpha:1.0];
    [preference addSubview:self.hideSwitch];

    self.footerLabel = [UILabel new];
    self.footerLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.footerLabel.textAlignment = NSTextAlignmentCenter;
    self.footerLabel.attributedText =
        [[NSAttributedString alloc] initWithString:@"appipairaq  \u2726  DESIGNED FOR iOS"
                                        attributes:@{
            NSFontAttributeName: AppIpaIraqRomanFont(9.5, YES),
            NSForegroundColorAttributeName: APPIPAIRAQ_OBSIDIAN(0.55),
            NSKernAttributeName: @(1.6)
        }];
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

        [wordmark.topAnchor constraintEqualToAnchor:self.panel.topAnchor constant:20],
        [wordmark.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:20],
        [wordmark.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-20],

        [ornament.topAnchor constraintEqualToAnchor:wordmark.bottomAnchor constant:6],
        [ornament.centerXAnchor constraintEqualToAnchor:self.panel.centerXAnchor],
        [ornament.widthAnchor constraintEqualToConstant:160],
        [ornament.heightAnchor constraintEqualToConstant:10],

        [logoShell.topAnchor constraintEqualToAnchor:ornament.bottomAnchor constant:12],
        [logoShell.centerXAnchor constraintEqualToAnchor:self.panel.centerXAnchor],
        [logoShell.widthAnchor constraintEqualToConstant:124],
        [logoShell.heightAnchor constraintEqualToConstant:124],

        [self.videoView.topAnchor constraintEqualToAnchor:logoShell.topAnchor constant:7],
        [self.videoView.bottomAnchor constraintEqualToAnchor:logoShell.bottomAnchor constant:-7],
        [self.videoView.leadingAnchor constraintEqualToAnchor:logoShell.leadingAnchor constant:7],
        [self.videoView.trailingAnchor constraintEqualToAnchor:logoShell.trailingAnchor constant:-7],

        [self.languageButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.languageButton.centerYAnchor constraintEqualToAnchor:logoShell.centerYAnchor],
        [self.languageButton.widthAnchor constraintEqualToConstant:68],
        [self.languageButton.heightAnchor constraintEqualToConstant:36],

        [self.titleLabel.topAnchor constraintEqualToAnchor:logoShell.bottomAnchor constant:14],
        [self.titleLabel.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:20],
        [self.titleLabel.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-20],

        [self.subtitleLabel.topAnchor constraintEqualToAnchor:self.titleLabel.bottomAnchor constant:5],
        [self.subtitleLabel.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:24],
        [self.subtitleLabel.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-24],

        [self.libraryButton.topAnchor constraintEqualToAnchor:self.subtitleLabel.bottomAnchor constant:14],
        [self.libraryButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.libraryButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.libraryButton.heightAnchor constraintEqualToConstant:64],

        [self.helpButton.topAnchor constraintEqualToAnchor:self.libraryButton.bottomAnchor constant:10],
        [self.helpButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.helpButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.helpButton.heightAnchor constraintEqualToConstant:64],

        [self.thanksButton.topAnchor constraintEqualToAnchor:self.helpButton.bottomAnchor constant:10],
        [self.thanksButton.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [self.thanksButton.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [self.thanksButton.heightAnchor constraintEqualToConstant:52],

        [preference.topAnchor constraintEqualToAnchor:self.thanksButton.bottomAnchor constant:10],
        [preference.leadingAnchor constraintEqualToAnchor:self.panel.leadingAnchor constant:18],
        [preference.trailingAnchor constraintEqualToAnchor:self.panel.trailingAnchor constant:-18],
        [preference.heightAnchor constraintEqualToConstant:56],

        [self.hideSwitch.leadingAnchor constraintEqualToAnchor:preference.leadingAnchor constant:14],
        [self.hideSwitch.centerYAnchor constraintEqualToAnchor:preference.centerYAnchor],

        [eye.trailingAnchor constraintEqualToAnchor:preference.trailingAnchor constant:-14],
        [eye.centerYAnchor constraintEqualToAnchor:preference.centerYAnchor],
        [eye.widthAnchor constraintEqualToConstant:22],
        [eye.heightAnchor constraintEqualToConstant:22],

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
        [self.languageButton setImage:[UIImage systemImageNamed:@"globe"] forState:UIControlStateNormal];
        [self.languageButton setTitle:
            [NSString stringWithFormat:@" %@", AppIpaIraqShortLanguageCode(code)]
                               forState:UIControlStateNormal];

        self.view.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
        self.panel.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
        UISemanticContentAttribute layout = rtl ? UISemanticContentAttributeForceLeftToRight : UISemanticContentAttributeForceRightToLeft;
        self.libraryButton.semanticContentAttribute = layout;
        self.libraryButton.surface.semanticContentAttribute = layout;
        self.helpButton.semanticContentAttribute = layout;
        self.helpButton.surface.semanticContentAttribute = layout;

        self.libraryButton.mainLabel.textAlignment = rtl ? NSTextAlignmentRight : NSTextAlignmentLeft;
        self.libraryButton.detailLabel.textAlignment = rtl ? NSTextAlignmentRight : NSTextAlignmentLeft;
        self.helpButton.mainLabel.textAlignment = rtl ? NSTextAlignmentRight : NSTextAlignmentLeft;
        self.helpButton.detailLabel.textAlignment = rtl ? NSTextAlignmentRight : NSTextAlignmentLeft;
        self.preferenceLabel.textAlignment = rtl ? NSTextAlignmentRight : NSTextAlignmentLeft;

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

- (void)closeLanguagePicker {
    [self.languageOverlay removeFromSuperview];
    self.languageOverlay = nil;
    self.panel.userInteractionEnabled = YES;
}
- (void)selectLanguageButton:(UIButton *)sender {
    NSArray *choices = AppIpaIraqLanguageChoices();
    NSInteger index = sender.tag - 1000;
    if (index < 0 || index >= (NSInteger)choices.count) return;
    NSString *code = choices[index][@"code"];
    if (!AppIpaIraqLanguageTable()[code]) return;
    self.languageCode = code;
    [[NSUserDefaults standardUserDefaults] setObject:code forKey:LANGUAGE_KEY];
    [self closeLanguagePicker];
    [self applyLanguageAnimated:NO];
    [self updatePrimaryCTAAnimated:NO];
}
- (void)showLanguagePicker {
    if (self.languageOverlay || !self.view.window) return;
    UIView *overlay = [[[UIView alloc] initWithFrame:self.view.bounds] autorelease];
    overlay.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    overlay.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.52];
    overlay.semanticContentAttribute = UISemanticContentAttributeForceLeftToRight;
    self.languageOverlay = overlay;
    self.panel.userInteractionEnabled = NO;
    [self.view addSubview:overlay];
    UIView *box = [[[UIView alloc] init] autorelease];
    box.translatesAutoresizingMaskIntoConstraints = NO;
    box.backgroundColor = [UIColor colorWithWhite:0.97 alpha:1.0];
    box.layer.cornerRadius = 26;
    box.layer.borderWidth = 1.2;
    box.layer.borderColor = UIColor.whiteColor.CGColor;
    box.clipsToBounds = YES;
    [overlay addSubview:box];
    UILabel *heading = [[[UILabel alloc] init] autorelease];
    heading.translatesAutoresizingMaskIntoConstraints = NO;
    heading.text = AppIpaIraqLocalized(self.languageCode ?: @"ar", @"chooseLanguage");
    heading.font = [UIFont systemFontOfSize:20 weight:UIFontWeightSemibold];
    heading.textColor = [UIColor colorWithWhite:0.12 alpha:1];
    heading.textAlignment = NSTextAlignmentCenter;
    [box addSubview:heading];
    UIScrollView *scroll = [[[UIScrollView alloc] init] autorelease];
    scroll.translatesAutoresizingMaskIntoConstraints = NO;
    [box addSubview:scroll];
    UIStackView *stack = [[[UIStackView alloc] init] autorelease];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    stack.axis = UILayoutConstraintAxisVertical;
    stack.spacing = 6;
    [scroll addSubview:stack];
    NSArray *choices = AppIpaIraqLanguageChoices();
    for (NSUInteger i=0;i<choices.count;i++) {
        NSDictionary *item=choices[i];
        BOOL selected=[item[@"code"] isEqualToString:self.languageCode];
        UIButton *button=[UIButton buttonWithType:UIButtonTypeSystem];
        button.tag=1000+(NSInteger)i;
        button.titleLabel.font=[UIFont systemFontOfSize:16 weight:selected ? UIFontWeightSemibold : UIFontWeightRegular];
        [button setTitle:[NSString stringWithFormat:@"%@  %@",item[@"name"],selected ? @"✓" : @""] forState:UIControlStateNormal];
        [button setTitleColor:[UIColor colorWithWhite:0.12 alpha:1] forState:UIControlStateNormal];
        button.backgroundColor=selected ? [UIColor colorWithRed:0.82 green:0.87 blue:0.94 alpha:1] : [UIColor colorWithWhite:0.90 alpha:1];
        button.layer.cornerRadius=12;
        [button.heightAnchor constraintEqualToConstant:43].active=YES;
        [button addTarget:self action:@selector(selectLanguageButton:) forControlEvents:UIControlEventTouchUpInside];
        [stack addArrangedSubview:button];
    }
    UIButton *cancel=[UIButton buttonWithType:UIButtonTypeSystem];
    cancel.translatesAutoresizingMaskIntoConstraints=NO;
    cancel.titleLabel.font=[UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    [cancel setTitle:AppIpaIraqLocalized(self.languageCode ?: @"ar",@"cancel") forState:UIControlStateNormal];
    [cancel setTitleColor:[UIColor colorWithWhite:0.2 alpha:1] forState:UIControlStateNormal];
    [cancel addTarget:self action:@selector(closeLanguagePicker) forControlEvents:UIControlEventTouchUpInside];
    [box addSubview:cancel];
    NSLayoutConstraint *height=[box.heightAnchor constraintEqualToConstant:594];
    height.priority=UILayoutPriorityDefaultHigh;
    [NSLayoutConstraint activateConstraints:@[
        [box.centerXAnchor constraintEqualToAnchor:overlay.centerXAnchor],
        [box.centerYAnchor constraintEqualToAnchor:overlay.centerYAnchor],
        [box.leadingAnchor constraintGreaterThanOrEqualToAnchor:overlay.leadingAnchor constant:24],
        [box.trailingAnchor constraintLessThanOrEqualToAnchor:overlay.trailingAnchor constant:-24],
        [box.widthAnchor constraintEqualToAnchor:overlay.widthAnchor multiplier:0.85],
        [box.topAnchor constraintGreaterThanOrEqualToAnchor:overlay.safeAreaLayoutGuide.topAnchor constant:12],
        [box.bottomAnchor constraintLessThanOrEqualToAnchor:overlay.safeAreaLayoutGuide.bottomAnchor constant:-12],
        height,
        [heading.topAnchor constraintEqualToAnchor:box.topAnchor constant:18],
        [heading.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:12],
        [heading.trailingAnchor constraintEqualToAnchor:box.trailingAnchor constant:-12],
        [scroll.topAnchor constraintEqualToAnchor:heading.bottomAnchor constant:14],
        [scroll.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:14],
        [scroll.trailingAnchor constraintEqualToAnchor:box.trailingAnchor constant:-14],
        [scroll.bottomAnchor constraintEqualToAnchor:cancel.topAnchor constant:-8],
        [stack.topAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.topAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:scroll.contentLayoutGuide.trailingAnchor],
        [stack.widthAnchor constraintEqualToAnchor:scroll.frameLayoutGuide.widthAnchor],
        [cancel.leadingAnchor constraintEqualToAnchor:box.leadingAnchor constant:12],
        [cancel.trailingAnchor constraintEqualToAnchor:box.trailingAnchor constant:-12],
        [cancel.bottomAnchor constraintEqualToAnchor:box.bottomAnchor constant:-10],
        [cancel.heightAnchor constraintEqualToConstant:44]
    ]];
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
        if (!self.view.window) return;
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
            self.ctaGradient.opacity = 0.42;
            self.ctaGlint.opacity = 0.0;
            self.thanksButton.layer.borderColor = APPIPAIRAQ_PEARL(0.55).CGColor;
        } else {
            self.ctaGradient.opacity = 1.0;
            self.ctaGlint.opacity = 1.0;
            self.thanksButton.layer.borderColor = APPIPAIRAQ_PEARL(1.0).CGColor;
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
    // Resume only if the initial playback has not finished.
    if (self.view.window && self.panel.alpha > 0.5) [self.videoView startPlayback];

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
    [self closeLanguagePicker];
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
    [self.videoView stopPlayback];
    [_languageOverlay release];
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
    // Decode media lazily on the main thread when the visible overlay starts.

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
