## What is Nova Video Player?

NOVA is an opeN sOurce Video plAyer designed for Android devices (tablets, phones and TVs).  
This application is based on a fork of Archos Video Player open-source release, intended to support new features with an enhanced stability.

NOVA is published on [GooglePlay](https://play.google.com/store/apps/details?id=org.courville.nova) or on [Amazon Appstore](https://www.amazon.fr/dp/B07P1Q1DG9) or on [F-Droid](https://f-droid.org/en/packages/org.courville.nova/) or on [IzzyOnDroid](https://apt.izzysoft.de/fdroid/index/apk/org.courville.nova) or directly on [github](https://github.com/nova-video-player/aos-AVP/releases). 
Latest changes are tracked [here](https://github.com/nova-video-player/aos-AVP/blob/nova/CHANGELOG.md).

Please note that NOVA is free and consists in a small community effort done on personal time.

## Which settings does Nova’s author recommend for better browsing and playback?

Please consider enabling the first three options below in **Preferences**. As these features were added over several releases, we kept them off by default to preserve the experience longtime users knew. That also makes them easy to miss. My fourth recommendation, **Playback speed**, is already enabled.

* **User Interface → Smart recent categories** gives each show one spot in **Keep watching**. Even after I watch several episodes in a row, I see just the last episode I played from that show, leaving room for my other shows.
* **User Interface → Ignore initial articles when sorting** keeps titles starting with *The*, *A* or *An* from crowding the **T** and **A** sections. When I browse alphabetically, I find *The Matrix* under **M** and *A Quiet Place* under **Q**.
* **Video → Enable projector mode** moves a widescreen picture to the top of the screen, leaving more room below for subtitles.
* **Audio → Playback speed** defaults to **Balanced (FFmpeg atempo)**, which preserves audio pitch. I speed up scenes without dialogue and switch back to 1× when someone speaks. When binge-watching, I sometimes keep a slightly faster pace to fit more episodes into an evening.

## I have just downloaded Nova Video Player and it shows no video.

On a fresh start, the discovery process for videos stored on local storage can take some time.  
Nova Video Player is just a video player and does not point to any streaming service. If you do not have already video content on your device no videos will be displayed.

Network shares can also be added as video sources.

## What are the differences between the audio passthrough modes?

Audio passthrough transmits compressed multi-channel audio directly over HDMI or S/PDIF to your AV receiver or soundbar for decoding. It is a feature targeted for Android TV or TV boxes connected to an external audio system.  
In Nova, open **Preferences → Audio → Audio passthrough**. The default is **Disabled (recommended)**. Three passthrough modes are available:

* **Nova encapsulation** (experimental): spdif/IEC61937 encapsulation is done by Nova opening directly an IEC61937 audio track;
* **System encapsulation**: Android performs the encapsulation;
* **Universal (AC3 recoding)**: targets TV setups linked to an AV receiver through ARC that cannot sustain multi-channel PCM payload (i.e. ARC non eARC), recoding the original sound track to AC3 5.1 and dynamically selecting Nova encapsulation (Mode 1) or System encapsulation (Mode 2) depending on route IEC capability.

You might have to try the various modes and figure out what suits you best depending on the multi-channel audio codec used in your video files.

Note that:

* when using an Android TV box (not an Android TV TV) directly connected via HDMI to your AV multichannel receiver and thus not through ARC, multichannel support can be achieved through multichannel PCM which is natively supported by Nova without the need to activate passthrough;
* multichannel PCM or AAC is not supported via ARC (eARC is required) resulting in stereo output;
* positive A/V delay (delaying video) is supported during passthrough to align video with receiver audio latency, whereas negative A/V delay (delaying audio) is not supported on compressed bitstreams.

The audio capabilities visible to Nova are reported by the Android TV, TV box, or other Android playback device, not queried directly from the AV receiver or soundbar. In some configurations, Android can omit a format that the connected receiver actually supports. Nova may then avoid that format or use a compatible lower-quality fallback (for example, DTS-HD or DTS:X may be sent as legacy DTS). Enabling **Preferences → Audio → Force audio passthrough** (disabled by default) overrides the capabilities reported by Android and can restore the original format when the receiver genuinely supports it. This option cannot add support to the hardware: forcing a format that the receiver does not support can result in silence, noise, failed playback, or an incorrectly decoded stream. It should therefore only be enabled when the capabilities of the complete HDMI/ARC/eARC chain are known.

Note that playback speed is not supported when using audio passthrough.

## Some videos play really slowly on my device.

Nova Video Player relies on the hardware acceleration capabilities of the product it runs on. For instance some products do not support HEVC(H.265) hardware decoding and revert to software decoding yielding to a choppy video playback.  

In **Preferences → Video**, leave **Force software decoding** off. If advanced preferences are enabled, select **Choose decoder → Default** instead.

On some devices (e.g. Chromecast with Google TV) trying to play dolby vision videos on a non dolby vision capable display/TV results in choppy video playback. If this happens, select **Preferences → Video → Dolby Vision mode → Disable dolby vision** to use a non-Dolby Vision codec.

## Which network shares are supported?

Several network share protocols are supported by Nova:

* SMB: server message block version 1 to 3 usually on port 445. This is the recommended protocol to play videos;
* UPnP: universal plug and play (some servers not supported, verified to work with synology and minidlna);
* FTP: file transfer protocol on port 21 by default (some server types not supported);
* FTPS: FTP secure on port 21 by default (some server types not supported);
* SFTP: secure FTP on port 22 by default. This is the recommended protocol to play videos when using remote access;
* WEBDAV: web-based distributed authoring and versioning over http (port 80 or 5005 on a synology)
* WEBDAVS: webdav over https (port 443 or 5006 on a synology)

Note that:

* Nova is only compatible with ftp(s) servers supporting "recent" 2007 MLST command ([RFC3659](https://tools.ietf.org/html/rfc3659)), e.g. with proftpd but NOT with vsftpd;
* Nova has UPnP support but issues can be experienced with remote subtitles support (UPnP has no native support for srt files). Nova is reported not to be compatible with Serviio media server;
* Two types of SMB protocol clients are supported: jcifs-ng (default) and smbj. jcifs-ng is the preferred and most robust mode, featuring automatic SMB protocol level negotiations (SMB1 to SMB3); on Nova releases higher than 6.4.45, a custom jcifs-ng release is used to support higher throughput. smbj is an alternate, more experimental SMB implementation supporting SMB2+ protocols;
* sshj seems to be a faster implementation for sftp (around 20% gain expected).

## What is the best network protocol to play high bitrate video files?

According to benchmarks, sftp and webdav are the best network protocols to play high bitrate video files (e.g. large 4k).

Current default SMB implementation based on jcifs-ng is the preferred and most robust mode, automatically negotiating SMB protocol levels per server (SMB1 to SMB3); on Nova releases higher than 6.4.45, a custom jcifs-ng release is included that supports higher throughput. smbj is an alternate, more experimental SMB implementation which supports SMB servers with protocol version higher than 2 (SMB1 will not work with smbj).

## I cannot connect to a webdav server.

When adding/browsing a webdav network shortcut, you need to fill the following dialog inputs:

* dropdown menu: to select webdav or webdavs network protocol (i.e.: http or https);
* server address: hostname/IP address (i.e. not a URL) without specifying the path (e.g. [my.webdav.com](https://my.webdav.com));
* port: usually 443 for webdavs and 80 for webdav (on Synology NAS it is 5006 or 5005);
* path: url path for the server starting with a slash (e.g. `/dav`).

## How multimedia information is retrieved?

Nova relies on [The Movie Database TMDB](https://www.themoviedb.org/) external services to retrieve multimedia information (descriptions and posters/backdrops) based on your video collection both for movies and TV shows.

Note that on Sony Android TVs, a rescan of USB disk is triggered at each power up/return from suspend and it is a Sony bug (cf. [here](https://github.com/nova-video-player/aos-AVP/issues/354)).

## What does the badge/counter next to the clock mean on Android TV?

On the TV UI (Leanback), a small badge and counter enclosed in a spinner can appear in the top-right corner, next to the clock, to report background library activity that used to spin silently with no feedback. The badge is `<domain>:<phase>`:

* **`L`**/**`N`**: Local storage or Network share is being processed;
* **`S`**/**`D`**: Scan (indexing new files) or Delete (cleanup) phase;
* **`I`**: Identify phase, i.e. metadata/artwork scraping (no domain prefix, applies globally).

During the Scan phase, the counter (shown in a dimmer color) reflects the number of files being scanned/considered. During the Delete phase (`L:D`/`N:D`), Nova is only removing the database/library entries and metadata of files it has detected as removed or deleted by the user (from local storage or network shares) — the actual video files are never deleted by Nova.

For example `L:S` means local storage is being scanned, `N:D` means stale network library entries are being pruned. The counter counts down remaining items for Delete/Identify, and counts up/down discovered/considered items while scanning.

## Nova Video Player can’t find information on some of my videos, I’d like to add them manually.

Nova Video Player supports NFO file description format that follows the [Kodi specification](https://kodi.wiki/view/NFO_files/Movies). Advanced users can manually create them or use a dedicated tool for this task. More details are available [here](https://github.com/nova-video-player/aos-AVP/wiki/NFO-files).
Note that Nova only supports The Movie Database identifiers (tmdbid).

Nova also supports local artwork files placed alongside video files or in show/season folders (`poster.jpg`, `fanart.jpg`, `seasonNN-poster.jpg`, `season-all-poster.jpg`).

## What type of subtitles are supported?

SRT, SUB, VOBSUB, PGS subtitles are supported. SSA support is rudimentary.
Nova supports up to 128 subtitle tracks and 32 audio tracks per video file.

## Blue screen starting nova.

If you get an empty blue screen at application start, just reboot your device to get in a sane state.

## Resume points are not working.

Private mode stops Nova from saving resume points. On TV, check the **Private mode** tile in the home screen’s **Preferences** row. On a phone or tablet, open the main menu and choose **Deactivate private mode** if it is active.

## Is this possible to synchronize video resume points between devices?

Enable **Preferences → Network shares → Resume points and position bookmarks on network**. When you play `video.mkv` on a writable share, Nova saves the resume point in `.video.mkv.archos.resume.xml` alongside it.
This file is recognized between devices accessing the same network share.

You can also sync through [Trakt](https://trakt.tv/). Open **Preferences → Trakt → Sign In**, then enable **Live scrobbler** and **Sync trakt resume position** on each device.
Note that only the last 100 played entries are synced from trakt to reduce network overhead.

## Trakt complains about no Internet connection.

Trakt can report that there is no Internet connection when you use specific adblocking (Pi-hole or AdGuard). In order to overcome this issue you need to whitelist these domains:

```
static.criteo.net
www.google-analytics.com
stats.g.doubleclick.net
```

With AdGuard you need to add the following corresponding personalized filtering rules:

```
@@||static.criteo.net^
@@||www.google-analytics.com^
@@||stats.g.doubleclick.net^
```

## What are the different play modes.

Nova is able to play video files sequentially by choosing a play mode. During playback, open the player menu and select **Play mode**. The various available play modes are:

* Single (default one): play a single video and then stop;
* Folder: play all the files sequentially in the folder of the file that initiated the playback and stop after the last one has been played;
* Repeat single: repeat in loop the video played;
* Repeat folder: play all the files sequentially in the folder of the file that initiated the playback, and repeat this process in loop;
* Binge watching: play TV show episodes sequentially even if they are not located in the same folder and stop at the last one of the last season available.

## How does automatic intro/outro skipping work?

When enabled (off by default, toggle **"Skip intro/outro"** in the Play mode menu/tile, accessible via the playback menu on Phone/Tablet UI or via D-Pad Up/Menu on TV UI), Nova fetches crowd-sourced intro/recap/credits/outro/preview timestamps for the playing episode from the theintrodb.org and introdb.app community databases and automatically seeks past them during playback. Intro, credits, outro and preview are skipped whenever the option is on; the recap is only skipped while binge watching (Binge watching play mode, on an episode auto-played after the previous one), so the first episode you start keeps its recap. A short toast confirms each skip.

## What are home screen categories and smart category decluttering?

Home screen categories can be customized under **Preferences → User Interface**: **Hide watched videos** hides completed videos from home and category views; **Smart recent categories** (Phone/Tablet & TV) turns the standard rows into decluttered smart rows, i.e. **New to watch** (replaces *Recently added*, showing only unwatched content grouped by show/movie) and **Keep watching** (replaces *Recently played*, grouping episodes by show and keeping only the most recently played one per show).

In **Preferences → TV User Interface**, enable **Separate animations from movies and TV shows** for a dedicated row. The same screen controls which rows appear and the sort order of the movie, TV show and animation rows.

## How does alphabetical sorting work and how are initial articles handled?

Nova Video Player (v6.4.59+) supports ignoring leading grammatical articles (e.g., *"The"*, *"A"*, *"An"*, *"Le"*, *"La"*, *"Der"*, *"Die"*, *"El"*, etc.) across 20+ supported languages when sorting movies, TV shows, and collections alphabetically. This option is configurable under **Preferences → User Interface → Ignore initial articles when sorting** (disabled by default).

* **How it works:** When content is scraped, Nova detects the title language and strips leading articles to build a normalized sort key (e.g., *"The Matrix"* sorts under **M** as *"Matrix, The"*).
* **Migrating from older versions:** For libraries scraped prior to v6.4.59, Nova applies a fallback heuristic using your device's system language and English rules.
* **Getting the most accurate sorting:** Newly scraped items benefit from richer TMDb metadata (original language, localized translations, and franchise prefix matching). For optimal sorting accuracy across an existing library, you can:
  * Trigger **Preferences → Posters & info → Recreate sort titles** to recompute sort keys instantly without re-downloading artwork/metadata, or
  * Trigger **Preferences → Posters & info → Rescrape all** to update the full metadata with the latest TMDb language tags.

## Dolby Vision and HDR.

Dolby Vision and HDR support on Android TV depends on your TV capabilities, AV receiver passthrough compatibility and TV box hardware specification. This multifactor dependency is prone for confusion. 

Note that specific patches have been integrated in Nova v6.0.33 to improve DOVI support.

Dolby Vision requires specific HW support and TV box manufacturers in certain cases have to pay a specific license to benefit from this feature. This is the case for Amlogic S905Xx based hardware. Cheap chinese non certified hardware might not fullfil this requirement.

## Washy colors on the TV.

It can happen that the bottom and top bars instead of being black are with a greyish color and that video seems to have a kind a veil that makes the image washy.

This is due to a wrong HDMI display mode selected that has a color space not compatible with the video color format.

On devices such as NVIDIA SHIELD, select **Preferences → Video → Enable automatic refresh rate switch → Disabled** in Nova. Then use the device’s advanced display settings to choose a display mode that matches the content’s color space.

Most often the washy colors happen using RGB8 and not with YUV420 (RGB/8/Rec.709 NOK, YUV420/8/Rec.709 OK, YUV422/12/Rec.2020/hdr OK, YUV422/10/Rec.2020/hdr OK).

One can check the compatible display modes of your device through `adb shell dumpsys SurfaceFlinger`. The video color format used can be checked with FFMpeg `ffprobe` command.

Best is to use HDMI 2.1 compatible devices and be aware that you can deteriorate the experience if you have a sound bar that would be only HDMI 1.4 capable between your Android TV box and your TV.

## How can I avoid judder and get smooth playback on my TV?

Motion looks smoother when each video frame stays on screen for the same number of refreshes. In Nova, open **Preferences → Video → Enable automatic refresh rate switch** and choose one of three modes:

* **Display mode selection** lets Nova choose a supported refresh rate that matches the video, such as 24 Hz for a 24 fps film. Playback stays at its original speed.
* **Android 12+ frame rate matching** lets Android choose the display mode. Nova supplies the video’s frame rate and keeps the original playback speed.
* **Switch to 50 Hz** — In Android TV settings, **set the video display mode to 50 Hz**. In Nova, select a speed filter under **Preferences → Audio → Playback speed**. Nova plays 23.976 or 24 fps films at 25 fps, increasing audio speed by about 4%. The speedup is usually barely noticeable, and video plays smoothly because each frame spans exactly two refreshes.

On **Fire TV Stick**, open **Settings → Display & Sounds → Display**. Set **Video Resolution** to **Auto (up to 4K Ultra HD)**, turn on **Match Original Frame Rate**, and set **Dynamic Range Settings** to **Adaptive** or **Disable HDR**. Adaptive can limit the Fire TV interface to 1080p.

## How to adjust video aspect ratio and enable projector mode?

Nova Video Player provides options to adapt video playback to your display or projector setup:

**Aspect Ratio Modes:**
While playing a video, you can cycle through aspect ratio modes via the video player menu or by pressing the **`F`** key shortcut. Supported modes include:
* **Original**: Preserves the original video aspect ratio;
* **Fullscreen**: Fills the display keeping the aspect ratio, cropping the sides or the top and bottom;
* **Stretched**: Stretches the video to the display size, distorting it;
* **4:3 / 16:9 / 1.85:1 / 2.39:1**: Displays the video as if it had this aspect ratio, to correct videos with wrong aspect metadata (it distorts correctly flagged videos);
* **Optimized**: Half-crops videos much wider than the screen (only offered then).

Note that Nova prioritizes container-level sample aspect ratio metadata (such as Matroska DisplayWidth/DisplayHeight) over stream codec headers to properly render anamorphic videos.

**Zoom (black bars baked into the video):**
A proportional zoom (50–200%, 1% steps) applies on top of the selected mode: pinch on phones/tablets, long press on the format button or **Format → Zoom** on TV, or the keys below. Examples for a 2.39 film inside a 16:9 frame: **Original + 134%** fills the screen by cropping the sides; **Force 4:3 + 134%** fills it by stretching vertically. The format icon shows a magnifier while zoomed, the first press on it resets the zoom, and any format change resets it too. The same dialog has **Width** and **Height** stretches (50–200%), applied after the zoom: they change the picture shape on purpose, e.g. **Original + Height 134%** removes the bars of a 2.39 film baked into a 16:9 frame without cropping its sides, at the cost of a taller picture. Pinching only changes the zoom. Zoom and stretch are remembered per video, on this device only. In the dialog, the D-pad or arrow keys move between rows and change the focused value by 1%; −/+ also step it and Backspace resets it.

**Projector Mode:**
Turn on **Preferences → Video → Enable projector mode**. This mode aligns widescreen videos to the top of the screen (concentrating black bars at the bottom) rather than centering them vertically. This is particularly useful for projector setups to align the image frame with screen borders.

## How to use playback speed.

Open **Preferences → Audio → Playback speed** and select **System native (AudioTrack)**, **Balanced (FFmpeg atempo)** or **Voice & speech (Sonic)**. Playback speed is unavailable with audio passthrough.

During playback, open **Audio tracks → Playback speed** on TV, or **Playback speed** in the phone or tablet player menu. The range is 0.50× to 2.00× in steps of 0.05×.

You can also use the keyboard shortcuts listed below or the next/previous track buttons on some remotes (e.g. Ugoos UR02 BT remote).

It might not work when you are using an AV receiver (e.g. nvidia shield with samsung soundbar).
It might cause choppy video playback on some hardware due to funky audiotrack implementation (e.g. Mediatek based Google streamer).

## Visibility of external USB drive on Nvidia Shield.

Nova relies on Android media scanning for local and USB storage. On SHIELD, enable **Settings → Device Preferences → Storage → Scan for media automatically** so videos on the drive appear in Nova.

To share the attached USB drive over SMB, enable **Transfer files over local network** on the same SHIELD storage screen, then add the share in Nova. [NVIDIA SHIELD user guide](https://www.nvidia.com/en-us/shield/support/shield-tv-pro/how-to-transfer-content-to-shield/)

## Nova shuts down my Wi-Fi.

On some devices due to some manufacturer Wi-Fi driver instability (e.g. Fire 10 HD), Nova's UDP SMB discovery process may cause Wi-Fi to switch off. 
In order to avoid this issue, enable **Preferences → Network shares → Disable SMB UDP discovery**.

## Opensubtitles login issues after v6.2.40.

In **Preferences → Subtitles → OpenSubtitles credentials**, enter your opensubtitles.com username (not your email address) and password.

Opensubtitles has announced to all app developers that starting January 2024, XML-RPC will not be supported anymore and that REST-API needs to be used (cf. https://github.com/nova-video-player/aos-AVP/issues/852).

As a consequence, old opensubtitles.org logins will not be supported anymore and users need to register an account at opensubtitles.com to continue to use the service with nova.

Note that there is a download quota of 5 subs per IP and per 24 hours without inputting credentials and 10-20 with a registered account.

The remaining quota will be reported when downloading subs by nova.

I managed to get 20 subs quota per day (instead of the 10 I had initially) by clicking on the "IF YOUR DOWNLOAD LIMIT IS WRONG, CLICK HERE TO FIX IT" found at https://www.opensubtitles.com/fr/users/profile. It might work for you too if you are in this situation (could be a sign-in before 2024 boost).

## Some files located on local/USB storage are not seen by nova a.k.a. API31 debacle.

For good reasons Google restricts `MANAGE_EXTERNAL_STORAGE` permission since API31.
Nova thus switched to MediaStore API.
As a consequence nova is only able to see files registered as Media files by Google (missing video/subtitles formats such as ASS, NFO, torrent files).
These files are not modifiable nor visible from nova when using local storage (incl. USB HDDs).
This creates loss of functionality & incomprehension from nova users.
Numerous appeals were issued & proper request filed for being granted the permission with explanation video.
Only got default "no answers"/"not compliant" without having a Google support taking time to understand/review the case properly.
Note that many other video players have the wanted `MANAGE_EXTERNAL_STORAGE` permission: e.g. VLC, mx player, video player all format, Video Player KMP, kodi...
I consider this as unfair treatment and discrimination.
Sad that an app that has more than 500k active users and 2M downloads on Google Play cannot get proper attention from Google.

## Where NFO files, posters/banners are located.

Due to Android storage restrictions for API31, local NFO/JPG media information files for videos stored on local/HDD storage have been moved to nova public application folder located `/sdcard/Android/data/org.courville.nova/files/nfoPoster`.

Note that due to API31 restrictions, NFO files co-located with videos on local storage are invisible to nova since Google refuses to grant `MANAGE_EXTERNAL_STORAGE` permission to nova (cf. section above).

## How to exclude some folders from media indexing?

For local storage or remote network shares, creating a `.nomedia` empty file in a folder will instruct nova to not index the video files included in this folder.
Note that this is a global Android practice and since nova is relying on Android multimedia indexing for local storage, it is inherently supported.

## Audio boost effect acts temporarily

On devices with a **Select formats** menu, open the device’s **Settings → Display & Sound → Advanced sound settings → Select formats** and select PCM if available.
This option removes the adaptive normalization of the sound that seems to be Android TV default behavior canceling nova's boost mode after a while.

## What are the touch zones and gestures in the video player?

Nova Video Player supports multiple touch gestures and zones for different controls:

<div style="text-align: center; margin: 20px 0;">
  <div style="display: inline-block; border: 2px solid #333; background: #f8f8f8; font-family: monospace; position: relative;">
    <div style="background: #333; color: white; padding: 8px; text-align: center; font-weight: bold;">
      NOVA VIDEO PLAYER TOUCH ZONES
    </div>
    <table style="border-collapse: collapse; width: 500px; height: 350px;">
      <tr>
        <td style="width: 25%; padding: 0;">
          <table style="border-collapse: collapse; width: 100%; height: 350px;">
            <tr style="height: 75%; border-bottom: 2px solid #ff6b6b;">
              <td style="border: 1px solid #666; text-align: center; background: #e8f4fd; vertical-align: middle;">
                <strong>LEFT TOP</strong><br>
                <small>☀️ SCROLL: Brightness</small><br><br>
                <strong>⏪ DOUBLE TAP:</strong><br>
                <strong>Rewind 10s</strong>
              </td>
            </tr>
            <tr style="height: 25%;">
              <td style="border: 1px solid #666; text-align: center; background: #f0e8ff; vertical-align: middle;">
                <strong>LEFT BOTTOM</strong><br>
                <strong>🔽 DOUBLE TAP:</strong><br>
                <strong>Speed Down (-0.05×)</strong><br>
                <small>(enable Playback speed in Audio preferences)</small>
              </td>
            </tr>
          </table>
        </td>
        <td style="border: 1px solid #666; text-align: center; background: #fff2e8; width: 50%; vertical-align: middle;">
          <strong>CENTRAL ZONE</strong><br>
          <small>(middle 1/3 of screen - FULL HEIGHT)</small><br><br>
          <strong>📱 SINGLE TAP:</strong><br>
          • If playing ▶️: Pause ⏸️ + Show OSD<br>
          • If paused ⏸️: Resume ▶️ + Hide OSD<br><br>
          <small style="color: #666;">Outside zones: Single tap = OSD toggle only</small><br><br>
          <small style="color: #999;">No 75%/25% split here</small>
        </td>
        <td style="width: 25%; padding: 0;">
          <table style="border-collapse: collapse; width: 100%; height: 350px;">
            <tr style="height: 75%; border-bottom: 2px solid #ff6b6b;">
              <td style="border: 1px solid #666; text-align: center; background: #e8f4fd; vertical-align: middle;">
                <strong>RIGHT TOP</strong><br>
                <small>🔊 SCROLL: Volume</small><br><br>
                <strong>⏩ DOUBLE TAP:</strong><br>
                <strong>Forward 10s</strong>
              </td>
            </tr>
            <tr style="height: 25%;">
              <td style="border: 1px solid #666; text-align: center; background: #f0e8ff; vertical-align: middle;">
                <strong>RIGHT BOTTOM</strong><br>
                <strong>🔼 DOUBLE TAP:</strong><br>
                <strong>Speed Up (+0.05×)</strong><br>
                <small>(enable Playback speed in Audio preferences)</small>
              </td>
            </tr>
          </table>
        </td>
      </tr>
    </table>
    <div style="position: absolute; right: -120px; top: 120px; font-size: 12px; color: #666;">
      ← TOP 75%
    </div>
    <div style="position: absolute; right: -140px; top: 290px; font-size: 12px; color: #666;">
      ← BOTTOM 25%
    </div>
  </div>
</div>


**Gesture Summary:**

- **Single Tap Central Zone**: Toggle pause/play (pause shows OSD, resume hides OSD)
- **Single Tap Outside**: Toggle OSD controls only (no pause/play change)
- **Double Tap Top 75% Left**: Rewind 10 seconds
- **Double Tap Top 75% Right**: Fast forward 10 seconds
- **Double Tap Bottom 25% Left**: Decrease audio playback speed (-0.05×)
- **Double Tap Bottom 25% Right**: Increase audio playback speed (+0.05×)
- **Pinch**: Zoom the picture by 1% (a short vibration at 100%)
- **Scroll Left Side**: Adjust screen brightness
- **Scroll Right Side**: Adjust volume

**Notes:**

- To use the speed gestures, select a filter in **Preferences → Audio → Playback speed**.
- When the player is locked, all gestures show unlock instructions instead
- The central zone spans the middle third of the screen horizontally (full height)
- Central zone behavior is based on playback state, not OSD visibility

## What keyboard shortcuts are available?

Nova Video Player supports various keyboard shortcuts for different input devices:

**Playback Controls:**

- **Space/P/Enter**: Toggle play/pause
- **D-Pad Right/Left**: Seek forward/backward 
- **0-9**: Jump to 0-90% of video timeline

**Volume Controls:**

- **Volume Up/U, Volume Down/D**: Adjust volume
- **M**: Mute
- **\* (Star)**: Increase volume
- **/ (Slash)**: Decrease volume

**Video/Audio/Subtitle Controls:**

- **F / green / gamepad X**: Switch video format (resets the zoom and stretch first if adjusted; long press: zoom dialog)
- **W/E**, **Alt+−/Alt++**: Zoom out/in by 1%
- **Alt+Backspace**: Reset zoom and stretch
- **O**: Toggle overlays
- **A/#**: Switch audio track
- **S/J**: Switch subtitle track
- **V**: Hide/show subtitles
- **Z/X**: Adjust subtitle delay
- **−/+**: Adjust audio delay (100 ms)

**Navigation:**

- **Menu/D-Pad Up**: Show/hide TV menu
- **Escape/Back**: Close TV menu

**Playback Speed** (select a filter in **Preferences → Audio → Playback speed**):

- **Channel Up/H/]**: Increase speed (+0.05×)
- **Channel Down/G/[**: Decrease speed (-0.05×)
- **Backspace**: Reset speed to 1.0×

For the complete list of shortcuts including TV remote controls, see the [keyboard shortcuts wiki](https://github.com/nova-video-player/aos-AVP/wiki/Keyboard-shortcuts).

## I'd like to request a new feature.

Feel free to join our [Reddit community](https://www.reddit.com/r/NovaVideoPlayer) or open a feature request on [github project issue](https://github.com/nova-video-player/aos-AVP/issues).

## I'd like to report a bug.

When discussing an issue on reddit, it is best also to report it on [github project issue](https://github.com/nova-video-player/aos-AVP/issues) with details about your specific configuration/setup/hardware/Android version and if possible a way or link or sample to reproduce the problem. It is also best to include logs to help figuring out the problem ([debugging procedure](https://github.com/nova-video-player/aos-AVP/wiki/Debugging)).

## How can I contribute in the development?

Source code is available on [github](https://github.com/nova-video-player/aos-AVP) and associated repositories and pull requests are welcome.

## The application does not support my language, how can I help?

You are welcome to contribute to the translation of the application via [crowdin platform](https://crowdin.com/project/nova-video-player).

## Where to find Nova Video Player application privacy policy?

Nova application privacy policy can be found [here](https://home.courville.org/nova_video_player-faq/privacy.html).

## I want to sponsor Nova.

You are always welcome to show your gratitude and appreciation to the developers of this application through a donation via [paypal](https://www.paypal.com/cgi-bin/webscr?cmd=_donations&business=software%40courville.org&lc=US&item_name=Nova+Video+Player+Donation&no_note=0&no_shipping=1&currency_code=EUR), or [liberapay](https://liberapay.com/NovaVideoPlayer/donate) or [github sponsor](https://github.com/sponsors/courville) or [opencollective](https://opencollective.com/novavideoplayer).
