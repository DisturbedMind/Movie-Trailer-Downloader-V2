<p align="center">
  <img alt="Python" src="https://img.shields.io/badge/Python-3.14-3776AB?logo=python&logoColor=white">
  <img alt="GUI" src="https://img.shields.io/badge/GUI-Tkinter-0f766e">
  <img alt="yt-dlp" src="https://img.shields.io/badge/Downloader-yt--dlp-2EA043">
  <img alt="FFmpeg" src="https://img.shields.io/badge/FFmpeg-required-007808?logo=ffmpeg&logoColor=white">
  <img alt="Media Servers" src="https://img.shields.io/badge/Media-Emby%20%7C%20Plex%20%7C%20Jellyfin-ffc230">
  <img alt="License" src="https://img.shields.io/badge/License-MIT-blue">
  <img alt="Platform" src="https://img.shields.io/badge/Platform-Windows-0078D4?logo=windows&logoColor=white">
</p>

Movie Trailer Downloader V2.0
=============================

![Moonlit wolf banner](assets/wolf-banner.png)

A polite little workhorse for home-cinema libraries: this tool searches public
trailer sources, downloads one trailer per movie, converts it to a clean MP4
when FFmpeg is available, and places it exactly where media servers expect to
find it.

It is especially useful for Emby, Plex, and Jellyfin libraries because it saves
trailers beside the movie using the familiar local trailer naming pattern:

    C:\movies\Movie (2026)\Movie (2026)-trailer.mp4

That means your media server can discover the trailer from the movie folder
instead of relying on online metadata, plugins, or whatever mood the internet
is in that day. It also keeps the library restartable: existing trailers are
skipped by default, successful downloads are remembered, and total re-download
mode is available when you want to refresh everything.

Bring Your Own API Keys:

This project does not include shared API keys. Each user should bring their
own free or personal API credentials. This keeps the downloader reliable,
avoids one public key being rate-limited or revoked for everyone, and lets each
user control their own quota.

Recommended keys:

    TMDb
        Used to match the correct movie and year, then discover official
        trailer records from TMDb metadata. Create a TMDb account, open your
        account settings, go to the API section, accept the terms, and create
        an API key or API Read Access Token:
        https://developer.themoviedb.org/docs/getting-started
        https://developer.themoviedb.org/docs/authentication-application

    KinoCheck
        Used as a trailer source for official movie footage. Request access
        through KinoCheck's API site and use the key they assign to you:
        https://api.kinocheck.com/
        https://kinocheck.com/api-terms-of-use

    YouTube Data API v3
        Optional, but useful for cleaner official YouTube search results before
        yt-dlp downloads the selected video. Create or select a Google Cloud
        project, enable the YouTube Data API v3, then create an API key under
        Credentials:
        https://developers.google.com/youtube/registering_an_application
        https://developers.google.com/youtube/v3/getting-started

In the GUI, paste these into Settings -> Search profile. On the command line,
use --tmdb-token, --kinocheck-token, and --youtube-api-key, or set the matching
environment variables described below.

Quality, Time, And Disk Space:

By default, the downloader tries to get the best trailer quality available.
That is great for home-cinema libraries, but it can also mean large downloads.
4K/1440p trailers may take much longer to download, take longer for FFmpeg to
normalize and convert, use more CPU/GPU while processing, and consume much more
disk space than 720p or 1080p trailers.

If bandwidth, processing time, or drive space matters, set a quality cap before
running a large batch. In the GUI, use Settings -> Search profile -> Maximum
video quality. On the command line, use --max-height 1080, --max-height 720, or
another cap that fits the user's setup.

Install Requirements:

    powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1

The installer checks what is missing, uses winget first, falls back to
Chocolatey when needed, and installs/updates:

    Python 3.14
    yt-dlp[default,curl-cffi]
    FFmpeg
    Deno

    python -m pip install -U "yt-dlp[default,curl-cffi]"
    winget install Gyan.FFmpeg
    winget install DenoLand.Deno

Manual install commands are still shown above for troubleshooting, but the
preferred setup path is install.ps1. In the GUI, use the Run tab button named
"Install / Repair Dependencies".

FFmpeg must be available on PATH for the preferred output pipeline. The script
downloads the best available video/audio that yt-dlp can access, then converts
the result to H.264/AAC MP4 and normalizes trailer audio with FFmpeg.

Deno is recommended for YouTube EJS challenge solving. Node.js also works, but
yt-dlp currently requires Node 22 or newer for this path.

Preview First:

    python movie_trailer_downloader.py --root C:\movies --dry-run --include-vevo

Run for Real:

    python movie_trailer_downloader.py --root C:\movies --include-vevo

Run With Saved Settings:

    python movie_trailer_downloader.py --settings-file movie_trailer_downloader.settings.json

The GUI saves reusable settings to movie_trailer_downloader.settings.json beside
the script. CLI runs also load that file automatically when it exists, so this
also works once the file has your preferred library path, source order, API
keys, quality cap, cookies file, and results file:

    python movie_trailer_downloader.py --limit 2

Command-line options always win over the settings file, which is handy for
one-off runs such as --dry-run, --limit 2, or --redownload-existing.

Watch Progress in a Log File:

    python movie_trailer_downloader.py --settings-file movie_trailer_downloader.settings.json

CLI and GUI runs write progress to movie_trailer_downloader.log by default.
The log contains the same status text shown in the console or GUI run window,
including the movie currently being processed, candidate attempts, conversion
steps, skips, retries, and failures. To watch it live in another PowerShell
window:

    Get-Content .\movie_trailer_downloader.log -Wait -Tail 80

Use a different path, or disable file logging for a run:

    python movie_trailer_downloader.py --log-file
    python movie_trailer_downloader.py --log-file C:\logs\trailers.log
    python movie_trailer_downloader.py --log-file ""

Avoid Google/YouTube Completely:

    python movie_trailer_downloader.py --root C:\movies --source-order tmdb,hd-trailers,kinocheck,internet-archive

Use the Default TMDb + KinoCheck Source Order:

    python movie_trailer_downloader.py --root C:\movies --source-order tmdb,kinocheck,youtube-api,hd-trailers,internet-archive,youtube

Use a Specific Results/History File:

    python movie_trailer_downloader.py --root C:\movies --results-file trailer-results.json --include-vevo

Re-Download Everything, Including Movie Folders That Already Have Trailers:

    python movie_trailer_downloader.py --root C:\movies --include-vevo --redownload-existing

Generate a Reusable Cookies File:

    python movie_trailer_downloader.py --extract-cookies-from-browser edge --cookies-file youtube-cookies.txt

Use That Cookies File:

    python movie_trailer_downloader.py --root C:\movies --cookies-file youtube-cookies.txt --include-vevo

Open the GUI:

    python movie_trailer_downloader.py

    or:

    python movie_trailer_downloader.py --gui

GUI Controls:

    Preview
        Run without downloading or renaming.

    Download
        Start the trailer scan/download run.

    Install / Repair Dependencies
        Check and install missing tools with install.ps1.

    Cancel Task
        Cancels the current yt-dlp/FFmpeg operation, restores any .old trailer
        backup, cleans the temp folder, and keeps the app open.

    Exit
        Closes the app when idle. If a task is running, asks whether to cancel
        the active task first and keeps the app open.

Useful Options:

    --check-deps
        Print dependency status and exit.

    --install-deps
        Run the bundled install.ps1 dependency bootstrapper and exit.

    --settings-file movie_trailer_downloader.settings.json
        Load CLI defaults from a JSON settings file. The default path is
        movie_trailer_downloader.settings.json beside the script. Any option
        typed on the command line overrides the file for that run.

    --include-vevo
        Add VEVO-flavoured searches where available.

    --source-order tmdb,kinocheck,youtube-api,hd-trailers,internet-archive,youtube
        Choose the source priority. The default uses TMDb to identify the movie,
        KinoCheck for verified trailer candidates, YouTube Data API v3 for
        official API-backed YouTube search, then HD-Trailers direct Apple-hosted
        files, Internet Archive, and yt-dlp YouTube search as the final fallback.
        Remove youtube from the list to avoid Google-hosted video entirely.
        Dailymotion may require yt-dlp's curl_cffi impersonation support and is
        available as an optional fallback, filtered to official trailer/teaser
        titles with real 720p-or-better formats.

    --tmdb-token TOKEN
        Optional free TMDb read token or v3 API key. The script also reads
        TMDB_BEARER_TOKEN, TMDB_ACCESS_TOKEN, or TMDB_API_KEY from the
        environment. TMDb can return Vimeo and YouTube trailer records; Vimeo
        is ranked above YouTube. TMDb entries below 720p are skipped.

    --kinocheck-token TOKEN
        Optional KinoCheck API key. The script also reads KINOCHECK_API_KEY or
        KINOCHECK_TOKEN from the environment. KinoCheck is preferred when it
        returns a verified trailer for the matched TMDb movie.

    --youtube-api-key TOKEN
        Optional YouTube Data API v3 key. The script also reads YOUTUBE_API_KEY
        or YOUTUBE_DATA_API_KEY from the environment. This is used for cleaner
        official YouTube search results; yt-dlp still performs the best-quality
        download from the selected video URL.

    --cookies-file youtube-cookies.txt
        Use a Netscape-format cookies file. If the file exists, the downloader
        prefers it over direct browser cookie extraction.

    --results-file trailer-results.json
        Store successful trailer results in a JSON file. The default is
        trailer-results.json beside the script.

    --log-file movie_trailer_downloader.log
        Write progress to a log file as well as the console or GUI run window.
        The default is movie_trailer_downloader.log beside the script.
        --log-file by itself uses the default path. Use --log-file "" to
        disable file logging for a run.

    --extract-cookies-from-browser edge
        Generate the cookies file from a browser, then exit. Supported values
        include edge, chrome, chromium, firefox, brave, vivaldi, and opera.

    --limit 2
        Process only the first two movie folders while testing.

    --redownload-existing
        Total re-download mode. Without this option, folders that already have
        a current Movie (2026)-trailer.* file are skipped so the script can be
        restarted safely and only new movie folders are processed.

    --ignore-success-history
        Do not use trailer-results.json when deciding what to skip.

    --search-delay 2
        Seconds to wait between YouTube search queries. Default: 2. This is
        not applied to every internal yt-dlp HTTP request.

    --candidate-attempts 5
        Number of ranked trailer candidates to try before giving up on a movie.
        The first successful download is saved; the rest are skipped.

    --max-height 0
        Cap downloaded trailer height. Use 2160, 1440, 1080, 720, or 480 to
        keep bandwidth and disk use lower. The default 0 means unlimited.
        In the GUI, use Settings -> Search profile -> Maximum video quality.
        Higher quality is not free: 4K/1440p trailers can mean much longer
        downloads, longer FFmpeg normalization/conversion, heavier CPU/GPU use,
        and a large increase in disk space per trailer.

        Before trying candidates, the downloader lightly probes the highest
        ranked URLs for available video height. 4K/2160p, 1440p, and 1080p
        availability boosts ranking, so a 4K trailer can jump ahead of a
        lower-resolution match without making 720p/1080p a hard requirement.

        Localized uploads with language markers such as Spanish, Deutsch,
        Filipino/Tagalog, Russian/RUS, Hindi, Tamil, Telugu, and similar terms
        are filtered out unless that word is part of the movie title.
        3D-marked trailer uploads are also filtered out unless 3D is part of
        the actual movie title.

    --movie-delay 5
        Seconds to wait between movie folders that actually searched YouTube.
        Skipped folders do not wait. Default: 5.

    --download-sleep-min 3 --download-sleep-max 8
        Let yt-dlp sleep before downloads using a random delay in this range.
        Defaults: 3 to 8 seconds.

    --ffmpeg-threads 2
        Maximum FFmpeg threads for MP4 conversion. Lower values reduce CPU/RAM
        use and keep the computer responsive. Default: 2.

    --ffmpeg-preset veryfast
        FFmpeg CPU x264 preset. Faster presets use less CPU but can make
        slightly larger files. Default: veryfast.

    --ffmpeg-crf 22
        FFmpeg quality value. CPU uses x264 CRF; GPU encoders map this to
        their closest quality setting. Lower is higher quality/larger/slower;
        higher is smaller/lighter. Typical range is 18 to 23. Default: 22.

    --ffmpeg-encoder cpu
        Video encoder for MP4 conversion. Choices: cpu, auto, nvidia, intel,
        amd. CPU is safest. Auto tries NVIDIA NVENC, Intel Quick Sync, AMD AMF,
        then CPU. A selected GPU encoder can harness your graphics card for
        video conversion and spare the CPU; if FFmpeg cannot use it, the script
        falls back to CPU.

    --js-runtime node
        JavaScript runtime used by yt-dlp for YouTube challenges. Node is used
        automatically when Node 22 or newer is found on PATH. Deno is preferred
        when available. You can also provide a direct runtime path, for example
        --js-runtime node:C:\Tools\node\node.exe. Multiple runtimes can be
        comma-separated.

    --remote-components ejs:github
        Lets yt-dlp fetch current EJS challenge solver components from GitHub.
        Leave blank to disable this.

    --cookies-from-browser edge
        Let yt-dlp use browser cookies if YouTube asks for sign-in or age checks.
        You can also use chrome instead of edge.
        Leave this blank unless it is needed. On some Windows systems, browser
        cookie decryption can fail with a DPAPI error; the script will retry
        without browser cookies when that happens.

GUI Cookies Flow:

    1. Open the Settings tab.
    2. Choose the Cookies file path, for example youtube-cookies.txt.
    3. Pick Edge or Chrome under Extract cookies from.
    4. Click Extract Cookies.
    5. Leave Direct browser fallback blank unless the cookies file is not enough.

403 Forbidden Handling:

    YouTube sometimes blocks yt-dlp API/search/download requests with
    "HTTP Error 403: Forbidden". The script automatically retries with
    alternate YouTube client profiles, and if cookies look stale it retries
    without them.

    If it still fails, refresh the cookies file from the GUI Settings tab or:

        python movie_trailer_downloader.py --extract-cookies-from-browser edge --cookies-file youtube-cookies.txt

YouTube n Challenge / Only Images Available:

    If yt-dlp reports "n challenge solving failed", install/update the EJS
    challenge solver support:

        python -m pip install -U "yt-dlp[default,curl-cffi]"

    The script also sets yt-dlp to use Deno or Node when a supported runtime is
    installed, and it can use remote EJS components with ejs:github. If YouTube still reports
    "n challenge solving failed", install/update Deno or Node.js 22+, then
    leave JS runtime blank so the script can auto-detect it, or set JS runtime
    to deno / node:C:\path\to\node.exe. In the GUI, see Settings -> Cookies ->
    JS runtime and Remote EJS components.

    If candidate #1 still fails with "Only images are available" or "Requested
    format is not available", the script retries that candidate with alternate
    format selectors, then tries the next ranked candidates before giving up.

Dailymotion Impersonation Error:

    If Dailymotion fails with:

        The extractor is attempting impersonation, but none of these impersonate targets are available

    install yt-dlp with curl_cffi support:

        python -m pip install -U "yt-dlp[default,curl-cffi]"

    Or run:

        powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1

Best-Quality MP4 Conversion:

    The downloader no longer forces YouTube to provide MP4 during the download.
    It first asks yt-dlp for the best available streams, no matter the source
    extension, then FFmpeg converts the successful download to:

        Movie (2026)-trailer.mp4

    Direct trailer files are also treated this way. A 4K/lossless/ProRes .mov,
    .m2ts, .mkv, .webm, .wmv, or .ts candidate is preferred over a lower-quality
    MP4 because FFmpeg handles the final conversion.

    Dailymotion candidates are probed before download. Anything below 720p is
    skipped, and real 1080p/2160p candidates are ranked above lower-quality
    matches.

    The FFmpeg output is H.264 video, AAC audio, yuv420p-compatible MP4,
    faststart metadata, and loudnorm audio normalization. The default conversion
    profile is intentionally gentle: CPU encoder, 2 FFmpeg threads, veryfast
    preset, and quality 22. If FFmpeg is missing or conversion fails, the
    original downloaded file is saved instead and the log explains what happened.

CPU/RAM/GPU Tuning:

    If conversion still uses too much CPU, set FFmpeg encoder to auto or choose
    your GPU directly in the GUI Settings tab: nvidia for NVENC, intel for Quick
    Sync, or amd for AMF. Hardware encoding lets the script harness the GPU for
    video conversion so the CPU stays freer for the rest of the system. If the
    selected hardware encoder is not available, FFmpeg falls back to CPU. For
    CPU-only conversion, set FFmpeg threads to 1.
    If you want smaller files and do not mind heavier CPU use, raise the preset
    to fast or medium and lower quality toward 18.

Rate Limiting:

    The script uses polite pacing by default so YouTube sees fewer back-to-back
    requests. You can tune Search delay, Delay between movies, and Download
    sleep min/max in the GUI Settings tab. All timing values are seconds.

How Files Are Named:

    C:\movies\Movie (2026)\Movie (2026)-trailer.mp4

Only one trailer is saved per movie folder. With FFmpeg installed, the final
file is normalized and converted to MP4.

Emby Troubleshooting: Local Trailers Vs Remote Trailers:

    This tool's main job is simple: put a real trailer file beside the movie:

        \\server\cinema\movies\Movie (2026)\Movie (2026)-trailer.mp4

    Emby, Plex, and Jellyfin can all discover this local-trailer layout. If
    Emby plays the local file, it behaves like a normal Emby media item. If the
    player shows "YouTube Movies" in the top-left corner, Emby is not playing
    this downloaded file; it is using a remote trailer URL from metadata.

    The most common places remote trailer URLs come from are:

        Movie NFO files:
            <trailer>plugin://plugin.video.youtube/play/?video_id=...</trailer>

        Metadata managers:
            Radarr, tinyMediaManager, MediaElch, Media Companion, or another
            Kodi/NFO writer can recreate those <trailer> tags after you delete
            them unless trailer writing is disabled there too.

        Emby's internal database:
            programdata\data\library.db
            table: MediaItems
            column: RemoteTrailers

    The database field is the sneaky one. Deleting local trailer files, deleting
    NFO files, disabling the NFO reader, refreshing metadata, or uninstalling
    the Trailers / Cinema Intros plugins may still leave RemoteTrailers inside
    library.db. In that case Emby can keep opening YouTube even though your
    local Movie (2026)-trailer.mp4 file is present and valid.

    Recommended cleanup order:

        1. Stop tools that write metadata, especially Radarr's Kodi/NFO
           metadata writer if it is enabled.
        2. Remove NFO trailer tags.
        3. Stop Emby Server.
        4. Clear Emby's RemoteTrailers database field.
        5. Start Emby Server and run Scan Library Files.

    To remove NFO trailer tags only, dry-run first:

        powershell -ExecutionPolicy Bypass -File ".\tools\remove-nfo-trailers.ps1" -Root "\\server\cinema\movies"

    Then apply:

        powershell -ExecutionPolicy Bypass -File ".\tools\remove-nfo-trailers.ps1" -Root "\\server\cinema\movies" -Apply

    To clear Emby's cached remote trailer URLs, stop Emby Server first. This is
    important because library.db is a live SQLite database and editing it while
    Emby is running can corrupt it.

    Dry-run:

        powershell -ExecutionPolicy Bypass -File ".\tools\clear-emby-remote-trailers.ps1" -EmbyProgramData "\\server\embyserver\programdata" -IStoppedEmby

    Apply:

        powershell -ExecutionPolicy Bypass -File ".\tools\clear-emby-remote-trailers.ps1" -EmbyProgramData "\\server\embyserver\programdata" -IStoppedEmby -Apply

    To run the cleanup automatically on the Emby server every day at 2 AM,
    open PowerShell as Administrator on the Emby server and register the
    scheduled task:

        powershell -ExecutionPolicy Bypass -File ".\tools\install-emby-cleanup-task.ps1" -EmbyProgramData "C:\Path\To\embyserver\programdata"

    The task runs as SYSTEM, so you do not need to enter or store a login
    password. Use the server's local path to programdata, not a UNC path, when
    registering the task locally.

    The Emby helper copies library.db to a local temp folder, clears
    MediaItems.RemoteTrailers there, backs up the original database beside
    library.db, copies the cleaned database back, and removes stale
    library.db-wal / library.db-shm files.

    After clearing RemoteTrailers:

        1. Start Emby Server.
        2. Run Scan Library Files.
        3. Test a movie that has Movie (2026)-trailer.mp4 beside the movie.

    This troubleshooting section exists only to keep Emby pointed at the local
    files created by Movie Trailer Downloader. It is not required for Plex,
    Jellyfin, or Emby libraries that already prefer local trailer files.

Restart Behavior:

    By default, successful downloads are written to trailer-results.json.
    On later runs, a verified success record with an existing trailer file is
    skipped before searching. Existing trailer files are also treated as
    complete and recorded into the results file.

    Use --redownload-existing, or tick Total re-download existing trailers in
    the GUI Settings tab, when you want to refresh the whole library.

Before downloading, existing trailer files are temporarily preserved:

    Movie (2026)-trailer.mp4 -> Movie (2026)-trailer.mp4.old

Matching .old trailer backups are deleted on rerun, and any backup created
during the current run is deleted after a new trailer downloads successfully.

Open or Locked Files:

    If Windows reports that an existing trailer is open in another program, the
    script skips that movie, continues with the rest of the queue, then retries
    the skipped movie once after the first pass is finished.

    If the file is still locked on the retry, the movie is skipped cleanly and
    the run finishes. Close the player or file browser preview that is using
    the trailer, then run the downloader again.

Notes:

    The script now prefers non-Google sources before touching YouTube:

        HD-Trailers.net pages with direct Apple movietrailers.apple.com files
        TMDb video metadata when a free TMDb token/key is configured
        KinoCheck metadata when a TMDb match is available
        YouTube Data API v3 search when configured
        Internet Archive movie_trailers collection direct media files
        Dailymotion public video search API

    YouTube is still available as a final fallback by default. The script uses
    this playlist before falling back to broader public YouTube searches:

        https://www.youtube.com/playlist?list=PL74FM0HYj5I2bv8w1Xa8_BuEcNcBZtrT9

    Remove youtube from --source-order if you want the run to stay away from
    Google-hosted trailers entirely.
