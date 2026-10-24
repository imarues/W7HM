from pathlib import Path

path = Path('Tweak.x')
text = path.read_text(encoding='utf-8')


def rep(old, new, expected=None):
    global text
    count = text.count(old)
    if expected is not None and count != expected:
        raise SystemExit(f'Expected {expected} occurrences but found {count}: {old[:80]!r}')
    if count == 0:
        raise SystemExit(f'Anchor not found: {old[:100]!r}')
    text = text.replace(old, new)


# Robust video restart after returning from Telegram / external apps.
rep("""- (void)startPlayback {
    [self.player play];
}""", """- (void)startPlayback {
    if (!self.player) return;

    AVPlayerLayer *layer = [self playerLayer];
    layer.player = self.player;
    layer.videoGravity = AVLayerVideoGravityResizeAspectFill;
    layer.contentsScale = [UIScreen mainScreen].scale;

    // Always restore a visible poster while AVFoundation re-primes after app switching.
    self.posterView.hidden = NO;
    self.posterView.alpha = 1.0;

    // Rebuild the looper instead of relying on a queue that may stay stalled after app switching.
    [self.looper disableLooping];
    self.looper = nil;
    [self.player pause];
    [self.player removeAllItems];

    NSURL *url = WahmPreparedVideoURL();
    if (!url) return;

    AVURLAsset *asset = [AVURLAsset URLAssetWithURL:url
                                           options:@{AVURLAssetPreferPreciseDurationAndTimingKey: @YES}];
    AVPlayerItem *templateItem = [AVPlayerItem playerItemWithAsset:asset];
    self.looper = [AVPlayerLooper playerLooperWithPlayer:self.player templateItem:templateItem];

    if (@available(iOS 10.0, *)) {
        [self.player playImmediatelyAtRate:1.0];
    } else {
        [self.player play];
    }
}""", 1)

rep("""- (void)wahmApplicationDidBecomeActive:(NSNotification *)notification {
    if (!self.awaitingTelegramReturn) return;

    self.awaitingTelegramReturn = NO;""", """- (void)wahmApplicationDidBecomeActive:(NSNotification *)notification {
    // Re-prime the video on every return from Telegram or any other external app.
    [self.videoView startPlayback];

    if (!self.awaitingTelegramReturn) return;

    self.awaitingTelegramReturn = NO;""", 1)

# Fire / dragon-inspired palette: charcoal, blood red, ember orange, muted gold.
rep('self.layer.shadowColor = [UIColor colorWithRed:0.08 green:0.64 blue:1.0 alpha:1.0].CGColor;',
    'self.layer.shadowColor = [UIColor colorWithRed:0.95 green:0.16 blue:0.03 alpha:1.0].CGColor;', 1)
rep('tint.backgroundColor = [UIColor colorWithWhite:0.04 alpha:0.28];',
    'tint.backgroundColor = [UIColor colorWithRed:0.055 green:0.012 blue:0.008 alpha:0.46];', 1)

rep("""        _shimmerLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:0.00 green:0.82 blue:1.00 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:0.22 green:0.88 blue:1.00 alpha:0.22].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.34].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.70 blue:0.12 alpha:0.16].CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.00].CGColor
        ];""", """        _shimmerLayer.colors = @[
            (id)[UIColor colorWithRed:0.35 green:0.00 blue:0.00 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:0.86 green:0.04 blue:0.01 alpha:0.00].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.19 blue:0.02 alpha:0.30].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.55 blue:0.10 alpha:0.42].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.24 blue:0.02 alpha:0.24].CGColor,
            (id)[UIColor colorWithRed:0.35 green:0.00 blue:0.00 alpha:0.00].CGColor
        ];""", 1)

rep("""        _borderGradient.colors = @[
            (id)[UIColor colorWithRed:0.00 green:0.92 blue:1.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.18 green:0.45 blue:1.00 alpha:0.78].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.66 blue:0.08 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.28 green:1.00 blue:0.74 alpha:0.92].CGColor,
            (id)[UIColor colorWithRed:0.00 green:0.92 blue:1.00 alpha:1.0].CGColor
        ];""", """        _borderGradient.colors = @[
            (id)[UIColor colorWithRed:0.58 green:0.01 blue:0.00 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.96 green:0.08 blue:0.01 alpha:0.95].CGColor,
            (id)[UIColor colorWithRed:1.00 green:0.43 blue:0.05 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.78 green:0.17 blue:0.01 alpha:0.96].CGColor,
            (id)[UIColor colorWithRed:0.34 green:0.00 blue:0.00 alpha:1.0].CGColor
        ];""", 1)

rep("""        _gradient.colors = @[
            (id)[UIColor colorWithRed:0.010 green:0.025 blue:0.075 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.010 green:0.120 blue:0.210 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.120 green:0.030 blue:0.170 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.030 green:0.025 blue:0.075 alpha:1.0].CGColor
        ];""", """        _gradient.colors = @[
            (id)[UIColor colorWithRed:0.012 green:0.006 blue:0.006 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.145 green:0.012 blue:0.008 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.310 green:0.025 blue:0.010 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0.045 green:0.012 blue:0.008 alpha:1.0].CGColor
        ];""", 1)

rep('blue.color = [UIColor colorWithRed:0.00 green:0.78 blue:1.00 alpha:0.88].CGColor;',
    'blue.color = [UIColor colorWithRed:1.00 green:0.08 blue:0.01 alpha:0.88].CGColor;', 1)
rep('gold.color = [UIColor colorWithRed:1.00 green:0.69 blue:0.12 alpha:0.78].CGColor;',
    'gold.color = [UIColor colorWithRed:1.00 green:0.42 blue:0.05 alpha:0.82].CGColor;', 1)
rep('violet.color = [UIColor colorWithRed:0.55 green:0.30 blue:1.00 alpha:0.68].CGColor;',
    'violet.color = [UIColor colorWithRed:0.72 green:0.02 blue:0.005 alpha:0.72].CGColor;', 1)

rep('[self addGlowWithColor:[UIColor colorWithRed:0.00 green:0.68 blue:1.00 alpha:0.23]',
    '[self addGlowWithColor:[UIColor colorWithRed:0.92 green:0.04 blue:0.01 alpha:0.26]', 1)
rep('[self addGlowWithColor:[UIColor colorWithRed:1.00 green:0.54 blue:0.06 alpha:0.19]',
    '[self addGlowWithColor:[UIColor colorWithRed:1.00 green:0.30 blue:0.02 alpha:0.23]', 1)
rep('[self addGlowWithColor:[UIColor colorWithRed:0.39 green:0.14 blue:1.00 alpha:0.20]',
    '[self addGlowWithColor:[UIColor colorWithRed:0.48 green:0.01 blue:0.00 alpha:0.24]', 1)

rep("""    shift.toValue = @[
        (id)[UIColor colorWithRed:0.030 green:0.015 blue:0.110 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.010 green:0.190 blue:0.230 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.180 green:0.035 blue:0.110 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.015 green:0.030 blue:0.090 alpha:1.0].CGColor
    ];""", """    shift.toValue = @[
        (id)[UIColor colorWithRed:0.055 green:0.005 blue:0.004 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.390 green:0.018 blue:0.006 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.180 green:0.010 blue:0.004 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0.075 green:0.018 blue:0.008 alpha:1.0].CGColor
    ];""", 1)

# Warm glass controls and header.
rep('_surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.075];',
    '_surface.backgroundColor = [UIColor colorWithRed:0.16 green:0.025 blue:0.012 alpha:0.42];', 1)
rep('_surface.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.10].CGColor;',
    '_surface.layer.borderColor = [UIColor colorWithRed:0.88 green:0.18 blue:0.04 alpha:0.26].CGColor;', 1)
rep('self.surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.12];',
    'self.surface.backgroundColor = [UIColor colorWithRed:0.30 green:0.045 blue:0.015 alpha:0.58];', 1)
rep('self.surface.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.075];',
    'self.surface.backgroundColor = [UIColor colorWithRed:0.16 green:0.025 blue:0.012 alpha:0.42];', 1)

rep('topGlow.backgroundColor = [UIColor colorWithRed:0.00 green:0.73 blue:1.0 alpha:0.10];',
    'topGlow.backgroundColor = [UIColor colorWithRed:0.92 green:0.07 blue:0.015 alpha:0.13];', 1)
rep('topGlow.layer.shadowColor = [UIColor colorWithRed:0.00 green:0.72 blue:1.0 alpha:1.0].CGColor;',
    'topGlow.layer.shadowColor = [UIColor colorWithRed:1.00 green:0.16 blue:0.02 alpha:1.0].CGColor;', 1)
rep('badge.textColor = [UIColor colorWithRed:0.45 green:0.88 blue:1.0 alpha:1.0];',
    'badge.textColor = [UIColor colorWithRed:1.00 green:0.55 blue:0.18 alpha:1.0];', 1)
rep('badge.backgroundColor = [UIColor colorWithRed:0.04 green:0.48 blue:0.72 alpha:0.16];',
    'badge.backgroundColor = [UIColor colorWithRed:0.45 green:0.025 blue:0.008 alpha:0.24];', 1)

rep('logoShell.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.045];',
    'logoShell.backgroundColor = [UIColor colorWithRed:0.12 green:0.018 blue:0.008 alpha:0.42];', 1)
rep('logoShell.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.15].CGColor;',
    'logoShell.layer.borderColor = [UIColor colorWithRed:0.92 green:0.19 blue:0.04 alpha:0.42].CGColor;', 1)
rep('logoShell.layer.shadowColor = [UIColor colorWithRed:0.00 green:0.74 blue:1.0 alpha:1.0].CGColor;',
    'logoShell.layer.shadowColor = [UIColor colorWithRed:1.00 green:0.13 blue:0.01 alpha:1.0].CGColor;', 1)
rep('ring.strokeColor = [UIColor colorWithRed:0.10 green:0.78 blue:1.0 alpha:0.80].CGColor;',
    'ring.strokeColor = [UIColor colorWithRed:1.00 green:0.29 blue:0.03 alpha:0.88].CGColor;', 1)

rep('self.languageButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.085];',
    'self.languageButton.backgroundColor = [UIColor colorWithRed:0.18 green:0.025 blue:0.012 alpha:0.48];', 1)
rep('self.languageButton.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.13].CGColor;',
    'self.languageButton.layer.borderColor = [UIColor colorWithRed:0.90 green:0.18 blue:0.04 alpha:0.34].CGColor;', 1)
rep('self.subtitleLabel.textColor = [UIColor colorWithWhite:0.69 alpha:1.0];',
    'self.subtitleLabel.textColor = [UIColor colorWithRed:0.82 green:0.72 blue:0.66 alpha:1.0];', 1)

# Three action icon gradients.
rep("""                                        (id)[UIColor colorWithRed:0.00 green:0.76 blue:1.0 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.07 green:0.38 blue:0.96 alpha:1.0].CGColor""",
    """                                        (id)[UIColor colorWithRed:0.98 green:0.07 blue:0.01 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.58 green:0.01 blue:0.00 alpha:1.0].CGColor""", 1)
rep("""                                        (id)[UIColor colorWithRed:1.0 green:0.69 blue:0.10 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:1.0 green:0.37 blue:0.08 alpha:1.0].CGColor""",
    """                                        (id)[UIColor colorWithRed:1.0 green:0.50 blue:0.06 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.84 green:0.09 blue:0.01 alpha:1.0].CGColor""", 1)
rep("""                                        (id)[UIColor colorWithRed:0.49 green:0.30 blue:1.0 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:0.16 green:0.63 blue:1.0 alpha:1.0].CGColor""",
    """                                        (id)[UIColor colorWithRed:0.72 green:0.02 blue:0.005 alpha:1.0].CGColor,
                                        (id)[UIColor colorWithRed:1.00 green:0.25 blue:0.02 alpha:1.0].CGColor""", 1)

rep('self.thanksButton.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.09];',
    'self.thanksButton.backgroundColor = [UIColor colorWithRed:0.17 green:0.025 blue:0.012 alpha:0.46];')
rep('self.thanksButton.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.12].CGColor;',
    'self.thanksButton.layer.borderColor = [UIColor colorWithRed:0.88 green:0.18 blue:0.04 alpha:0.30].CGColor;')
rep('preference.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.045];',
    'preference.backgroundColor = [UIColor colorWithRed:0.11 green:0.018 blue:0.010 alpha:0.40];', 1)
rep('preference.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.075].CGColor;',
    'preference.layer.borderColor = [UIColor colorWithRed:0.70 green:0.12 blue:0.025 alpha:0.24].CGColor;', 1)
rep('eye.tintColor = [UIColor colorWithWhite:0.62 alpha:1.0];',
    'eye.tintColor = [UIColor colorWithRed:0.78 green:0.49 blue:0.36 alpha:1.0];', 1)
rep('self.preferenceLabel.textColor = [UIColor colorWithWhite:0.86 alpha:1.0];',
    'self.preferenceLabel.textColor = [UIColor colorWithRed:0.92 green:0.82 blue:0.76 alpha:1.0];', 1)
rep('[UIColor colorWithRed:0.04 green:0.67 blue:0.96 alpha:1.0];',
    '[UIColor colorWithRed:0.88 green:0.08 blue:0.015 alpha:1.0];', 1)
rep('self.footerLabel.textColor = [UIColor colorWithWhite:0.38 alpha:1.0];',
    'self.footerLabel.textColor = [UIColor colorWithRed:0.53 green:0.30 blue:0.22 alpha:1.0];', 1)

# Primary CTA before subscription glows like an ember.
rep('[UIColor colorWithRed:0.02 green:0.54 blue:0.78 alpha:0.24];',
    '[UIColor colorWithRed:0.56 green:0.025 blue:0.008 alpha:0.34];', 1)
rep('[UIColor colorWithRed:0.12 green:0.80 blue:1.0 alpha:0.46].CGColor;',
    '[UIColor colorWithRed:1.00 green:0.25 blue:0.025 alpha:0.56].CGColor;', 1)

# Exactly five seconds after the app window becomes key, with no extra inner delay.
delay = '(int64_t)(0.3 * NSEC_PER_SEC)'
if text.count(delay) != 2:
    raise SystemExit(f'Expected 2 popup delay anchors, found {text.count(delay)}')
first = text.find(delay)
text = text[:first] + '(int64_t)(0.0 * NSEC_PER_SEC)' + text[first + len(delay):]
second = text.find(delay)
text = text[:second] + '(int64_t)(5.0 * NSEC_PER_SEC)' + text[second + len(delay):]

path.write_text(text, encoding='utf-8')
print('Patched Tweak.x successfully')
