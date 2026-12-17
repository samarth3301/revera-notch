#import <Foundation/Foundation.h>
#import <dlfcn.h>

typedef void (*GetInfo)(dispatch_queue_t, void (^)(CFDictionaryRef));
typedef void (*GetIsPlaying)(dispatch_queue_t, void (^)(Boolean));
typedef void (*GetClient)(dispatch_queue_t, void (^)(id));
typedef CFStringRef (*ClientString)(id);
typedef void (*RegisterForNotifications)(dispatch_queue_t);
typedef Boolean (*SendCommand)(uint32_t, CFDictionaryRef);
typedef void (*SetElapsedTime)(double);

static GetInfo getInfo;
static GetIsPlaying getIsPlaying;
static GetClient getClient;
static ClientString clientBundleID;
static ClientString clientParentBundleID;
static SendCommand sendCommand;
static SetElapsedTime setElapsedTime;

static NSData *lastArtwork;

static NSString *infoKey(NSString *suffix) {
    return [@"kMRMediaRemoteNowPlayingInfo" stringByAppendingString:suffix];
}

// NSJSONSerialization throws on infinity, which live streams can report as their duration.
static NSNumber *finiteNumber(NSNumber *number) {
    return isfinite(number.doubleValue) ? number : nil;
}

static void writeLine(NSDictionary *message) {
    NSData *json = [NSJSONSerialization dataWithJSONObject:message options:0 error:nil];
    if (!json) return;
    fwrite(json.bytes, 1, json.length, stdout);
    fputc('\n', stdout);
    fflush(stdout);
}

static void emit(NSDictionary *info, BOOL isPlaying, NSString *bundleID) {
    NSMutableDictionary *message = [NSMutableDictionary dictionary];
    message[@"isPlaying"] = @(isPlaying);
    message[@"bundleID"] = bundleID;
    message[@"title"] = info[infoKey(@"Title")];
    message[@"artist"] = info[infoKey(@"Artist")];
    message[@"album"] = info[infoKey(@"Album")];
    message[@"duration"] = finiteNumber(info[infoKey(@"Duration")]);
    message[@"elapsed"] = finiteNumber(info[infoKey(@"ElapsedTime")]);
    message[@"rate"] = finiteNumber(info[infoKey(@"PlaybackRate")]);
    NSDate *timestamp = info[infoKey(@"Timestamp")];
    if (timestamp) message[@"timestamp"] = @(timestamp.timeIntervalSince1970);

    NSData *artwork = info[infoKey(@"ArtworkData")];
    if (artwork != lastArtwork && ![artwork isEqualToData:lastArtwork]) {
        message[@"artwork"] = artwork ? [artwork base64EncodedStringWithOptions:0] : @"";
        lastArtwork = artwork;
    }
    writeLine(message);
}

static void refresh(void) {
    dispatch_queue_t main = dispatch_get_main_queue();
    getInfo(main, ^(CFDictionaryRef rawInfo) {
        NSDictionary *info = [(__bridge NSDictionary *)rawInfo copy] ?: @{};
        getIsPlaying(main, ^(Boolean isPlaying) {
            getClient(main, ^(id client) {
                NSString *bundleID = nil;
                if (client) {
                    bundleID = (__bridge NSString *)clientParentBundleID(client)
                        ?: (__bridge NSString *)clientBundleID(client);
                }
                emit(info, isPlaying, bundleID);
            });
        });
    });
}

static void scheduleRefresh(void) {
    static NSUInteger generation = 0;
    NSUInteger scheduled = ++generation;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 60 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{
        if (scheduled == generation) refresh();
    });
}

static void handleCommand(NSString *line) {
    NSArray<NSString *> *parts = [line componentsSeparatedByString:@" "];
    if (parts.count != 2) return;
    if ([parts[0] isEqualToString:@"command"]) {
        sendCommand((uint32_t)parts[1].intValue, NULL);
    } else if ([parts[0] isEqualToString:@"seek"]) {
        setElapsedTime(parts[1].doubleValue);
    }
}

static void readCommands(void) {
    NSMutableData *buffer = [NSMutableData data];
    NSFileHandle *input = NSFileHandle.fileHandleWithStandardInput;
    input.readabilityHandler = ^(NSFileHandle *handle) {
        NSData *chunk = handle.availableData;
        // Closed stdin means Revera is gone.
        if (chunk.length == 0) exit(0);
        [buffer appendData:chunk];

        NSData *newline = [NSData dataWithBytes:"\n" length:1];
        NSRange found;
        while ((found = [buffer rangeOfData:newline options:0 range:NSMakeRange(0, buffer.length)]).location != NSNotFound) {
            NSData *lineData = [buffer subdataWithRange:NSMakeRange(0, found.location)];
            [buffer replaceBytesInRange:NSMakeRange(0, NSMaxRange(found)) withBytes:NULL length:0];
            NSString *line = [[NSString alloc] initWithData:lineData encoding:NSUTF8StringEncoding];
            if (line) dispatch_async(dispatch_get_main_queue(), ^{ handleCommand(line); });
        }
    };
}

static BOOL loadMediaRemote(void) {
    void *framework = dlopen("/System/Library/PrivateFrameworks/MediaRemote.framework/MediaRemote", RTLD_NOW);
    if (!framework) return NO;
    getInfo = dlsym(framework, "MRMediaRemoteGetNowPlayingInfo");
    getIsPlaying = dlsym(framework, "MRMediaRemoteGetNowPlayingApplicationIsPlaying");
    getClient = dlsym(framework, "MRMediaRemoteGetNowPlayingClient");
    clientBundleID = dlsym(framework, "MRNowPlayingClientGetBundleIdentifier");
    clientParentBundleID = dlsym(framework, "MRNowPlayingClientGetParentAppBundleIdentifier");
    sendCommand = dlsym(framework, "MRMediaRemoteSendCommand");
    setElapsedTime = dlsym(framework, "MRMediaRemoteSetElapsedTime");
    RegisterForNotifications registerForNotifications = dlsym(framework, "MRMediaRemoteRegisterForNowPlayingNotifications");
    if (!getInfo || !getIsPlaying || !getClient || !clientBundleID || !clientParentBundleID || !sendCommand || !setElapsedTime || !registerForNotifications) return NO;
    registerForNotifications(dispatch_get_main_queue());
    return YES;
}

__attribute__((visibility("default"))) void revera_now_playing_main(void) {
    @autoreleasepool {
        if (!loadMediaRemote()) {
            fputs("MediaRemote is unavailable\n", stderr);
            exit(1);
        }
        for (NSString *name in @[
                 @"kMRMediaRemoteNowPlayingInfoDidChangeNotification",
                 @"kMRMediaRemoteNowPlayingApplicationIsPlayingDidChangeNotification",
                 @"kMRMediaRemoteNowPlayingApplicationDidChangeNotification",
             ]) {
            [NSNotificationCenter.defaultCenter addObserverForName:name object:nil queue:NSOperationQueue.mainQueue usingBlock:^(NSNotification *note) {
                scheduleRefresh();
            }];
        }
        readCommands();
        refresh();
        [NSRunLoop.mainRunLoop run];
    }
}
