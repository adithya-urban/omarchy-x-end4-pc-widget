import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import qs.Commons
import qs.Commons as Commons

Item {
  id: root

  property var shell: null
  property var manifest: null

  readonly property string home: Quickshell.env("HOME")
  readonly property string stateDir: home + "/.local/state/omarchy"
  readonly property string statePath: stateDir + "/widget-studio.json"
  readonly property string username: Quickshell.env("USER") || "user"

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  // Catalog of all 13 desktop widgets + 10 floating overlay tools from end4-pC
  readonly property var catalog: [
    // Desktop widgets (13)
    { id: "clock", kind: "desktop", name: "Desktop Clock", desc: "Clean digital time & date on wallpaper", category: "Time", icon: "\u{F0954}", bin: "", pkg: "", defaultX: 48, defaultY: 64 },
    { id: "worldClock", kind: "desktop", name: "World Clock", desc: "Multiple timezones at a glance", category: "Time", icon: "\u{F0150}", bin: "", pkg: "", defaultX: 48, defaultY: 220 },
    { id: "calendar", kind: "desktop", name: "Calendar", desc: "Interactive month calendar card", category: "Time", icon: "\u{F00ED}", bin: "", pkg: "", defaultX: 48, defaultY: 420 },
    { id: "weather", kind: "desktop", name: "Weather", desc: "Live conditions, feels-like, wind & forecast", category: "Info", icon: "\u{F0599}", bin: "curl", pkg: "curl", defaultX: 330, defaultY: 64 },
    { id: "media", kind: "desktop", name: "Media & Lyrics", desc: "MPRIS player with album art & synced lyrics", category: "Media", icon: "\u{F075A}", bin: "", pkg: "", defaultX: 330, defaultY: 250 },
    { id: "visualizer", kind: "desktop", name: "Audio Visualizer", desc: "Live Cava spectrum bars along bottom edge", category: "Media", icon: "\u{F0128}", bin: "cava", pkg: "cava", defaultX: 48, defaultY: 680 },
    { id: "resources", kind: "desktop", name: "System Resources", desc: "CPU, RAM, and root disk meters", category: "System", icon: "\u{F04C5}", bin: "", pkg: "", defaultX: 660, defaultY: 64 },
    { id: "todo", kind: "desktop", name: "Todo List", desc: "Persistent desktop checklist", category: "Productivity", icon: "\u{F0132}", bin: "", pkg: "", defaultX: 660, defaultY: 250 },
    { id: "notes", kind: "desktop", name: "Desktop Notes", desc: "Quick editable sticky note", category: "Productivity", icon: "\u{F039A}", bin: "", pkg: "", defaultX: 660, defaultY: 490 },
    { id: "timers", kind: "desktop", name: "Timers", desc: "Quick countdown presets on desktop", category: "Time", icon: "\u{F051B}", bin: "", pkg: "", defaultX: 980, defaultY: 64 },
    { id: "userCard", kind: "desktop", name: "User Card", desc: "Profile badge, host, and uptime", category: "System", icon: "\u{F0004}", bin: "", pkg: "", defaultX: 980, defaultY: 240 },
    { id: "customText", kind: "desktop", name: "Custom Text", desc: "Editable quote or label on wallpaper", category: "Decor", icon: "\u{F0284}", bin: "", pkg: "", defaultX: 980, defaultY: 390 },
    { id: "pinnedImage", kind: "desktop", name: "Pinned Image", desc: "Frame an image or artwork on desktop", category: "Decor", icon: "\u{F02E9}", bin: "", pkg: "", defaultX: 980, defaultY: 500 },

    // Floating overlays (10)
    { id: "dropShelf", kind: "overlay", name: "Drop Shelf", desc: "Drag-and-drop temporary file staging shelf", category: "Tools", icon: "\u{F0169}", bin: "", pkg: "", defaultX: 0, defaultY: 0 },
    { id: "overlayNotes", kind: "overlay", name: "Scratchpad", desc: "Toggleable floating notes popup", category: "Productivity", icon: "\u{F0E2E}", bin: "", pkg: "", defaultX: 0, defaultY: 0 },
    { id: "pomodoro", kind: "overlay", name: "Pomodoro", desc: "Focus & break interval timer window", category: "Time", icon: "\u{F051A}", bin: "", pkg: "", defaultX: 0, defaultY: 0 },
    { id: "volumeMixer", kind: "overlay", name: "Volume Mixer", desc: "Master & per-app PipeWire volume sliders", category: "Media", icon: "\u{F057E}", bin: "wpctl", pkg: "wireplumber", defaultX: 0, defaultY: 0 },
    { id: "screenRecorder", kind: "overlay", name: "Screen Recorder", desc: "Record screen or region via gpu-screen-recorder", category: "Tools", icon: "\u{F044B}", bin: "gpu-screen-recorder", pkg: "gpu-screen-recorder", defaultX: 0, defaultY: 0 },
    { id: "football", kind: "overlay", name: "Football Tracker", desc: "Live scores & fixtures across top leagues", category: "Info", icon: "\u{F04AE}", bin: "curl", pkg: "curl", defaultX: 0, defaultY: 0 },
    { id: "crosshair", kind: "overlay", name: "Crosshair", desc: "Crisp centered screen crosshair overlay", category: "Gaming", icon: "\u{F01A4}", bin: "", pkg: "", defaultX: 0, defaultY: 0 },
    { id: "screenFrame", kind: "overlay", name: "Screen Frame", desc: "Subtle rounded edge frame around monitor", category: "Decor", icon: "\u{F0131}", bin: "", pkg: "", defaultX: 0, defaultY: 0 },
    { id: "equalizer", kind: "overlay", name: "Equalizer", desc: "EasyEffects audio EQ preset controller", category: "Media", icon: "\u{F0249}", bin: "easyeffects", pkg: "easyeffects", defaultX: 0, defaultY: 0 },
    { id: "songRec", kind: "overlay", name: "Song Recognition", desc: "Identify playing audio via SongRec", category: "Media", icon: "\u{F0387}", bin: "songrec", pkg: "songrec", defaultX: 0, defaultY: 0 }
  ]

  // Persistent state
  property bool loaded: false
  property bool widgetsLocked: false
  property var enabledDesktop: ({
    clock: true,
    worldClock: false,
    calendar: false,
    weather: true,
    media: false,
    visualizer: false,
    resources: false,
    todo: false,
    notes: false,
    timers: false,
    userCard: false,
    customText: false,
    pinnedImage: false
  })
  property var positions: ({})
  property var settings: ({
    weatherCity: "",
    customText: "Stay sharp. Build things that matter.",
    notesText: "Quick thoughts...",
    overlayNotesText: "",
    pinnedImagePath: "",
    crosshairSize: 18,
    worldClocks: [
      { label: "UTC", offsetMinutes: 0 },
      { label: "NYC", offsetMinutes: -300 },
      { label: "TYO", offsetMinutes: 540 }
    ],
    todoItems: [
      { text: "Try dragging widgets while unlocked", done: false },
      { text: "Open Widget Studio with SUPER+SHIFT+W", done: true }
    ]
  })

  // Transient floating overlay open states
  property var openOverlays: ({
    dropShelf: false,
    overlayNotes: false,
    pomodoro: false,
    volumeMixer: false,
    screenRecorder: false,
    football: false,
    crosshair: false,
    screenFrame: false,
    equalizer: false,
    songRec: false
  })

  // External binary availability probed once at startup
  property var binaries: ({
    cava: false,
    easyeffects: false,
    "gpu-screen-recorder": false,
    songrec: false,
    wpctl: false,
    curl: false
  })

  readonly property int activeDesktopCount: {
    var count = 0
    for (var k in enabledDesktop) if (enabledDesktop[k]) count++
    return count
  }

  readonly property int activeOverlayCount: {
    var count = 0
    for (var k in openOverlays) if (openOverlays[k]) count++
    return count
  }

  readonly property int totalActiveCount: activeDesktopCount + activeOverlayCount

  function sanitizeText(value, maxLen) {
    var text = String(value || "").replace(/[\u0000-\u001F\u007F]/g, " ").trim()
    if (maxLen > 0 && text.length > maxLen)
      return text.slice(0, maxLen - 1) + "\u2026"
    return text
  }

  function isDesktopEnabled(id) {
    return !!enabledDesktop[id]
  }

  function isOverlayOpen(id) {
    return !!openOverlays[id]
  }

  function isWidgetActive(item) {
    return item.kind === "desktop" ? isDesktopEnabled(item.id) : isOverlayOpen(item.id)
  }

  function binaryAvailable(binName) {
    if (!binName) return true
    return !!binaries[binName]
  }

  function installCommandFor(pkgName) {
    if (!pkgName) return ""
    return "sudo pacman -S --needed " + pkgName
  }

  function positionFor(id) {
    if (positions && positions[id]) return positions[id]
    for (var i = 0; i < catalog.length; i++) {
      if (catalog[i].id === id) {
        return { x: catalog[i].defaultX, y: catalog[i].defaultY }
      }
    }
    return { x: 48, y: 64 }
  }

  function toggleDesktop(id) {
    var next = Object.assign({}, enabledDesktop)
    next[id] = !next[id]
    enabledDesktop = next
    scheduleSave()
    if (id === "weather" && next[id]) refreshWeather()
    if (id === "resources" && next[id]) refreshSystemStats()
  }

  function toggleOverlay(id) {
    var next = Object.assign({}, openOverlays)
    next[id] = !next[id]
    openOverlays = next
    if (id === "football" && next[id]) refreshFootball()
    if (id === "equalizer" && next[id] && binaries.easyeffects) refreshEasyEffectsPresets()
  }

  function toggleAny(item) {
    if (!item) return
    if (item.kind === "desktop") toggleDesktop(item.id)
    else toggleOverlay(item.id)
  }

  function setOverlayOpen(id, openState) {
    if (!!openOverlays[id] === !!openState) return
    var next = Object.assign({}, openOverlays)
    next[id] = !!openState
    openOverlays = next
  }

  function setPosition(id, x, y) {
    var next = Object.assign({}, positions)
    next[id] = { x: Math.round(x), y: Math.round(y) }
    positions = next
    scheduleSave()
  }

  function resetPositions() {
    positions = ({})
    scheduleSave()
  }

  function toggleLock() {
    widgetsLocked = !widgetsLocked
    scheduleSave()
  }

  function updateSetting(key, value) {
    var next = Object.assign({}, settings)
    next[key] = value
    settings = next
    scheduleSave()
    if (key === "weatherCity" && enabledDesktop.weather) refreshWeather()
  }

  function addTodo(text) {
    var clean = sanitizeText(text, 120)
    if (!clean) return
    var list = (settings.todoItems || []).slice()
    list.push({ text: clean, done: false })
    updateSetting("todoItems", list)
  }

  function toggleTodo(index) {
    var list = (settings.todoItems || []).slice()
    if (index < 0 || index >= list.length) return
    list[index] = { text: list[index].text, done: !list[index].done }
    updateSetting("todoItems", list)
  }

  function removeTodo(index) {
    var list = (settings.todoItems || []).slice()
    if (index < 0 || index >= list.length) return
    list.splice(index, 1)
    updateSetting("todoItems", list)
  }

  function copyToClipboard(text) {
    var clean = String(text || "")
    if (!clean) return
    Quickshell.execDetached(["wl-copy", "--", clean])
  }

  // ---- Persistence via FileView ----
  FileView {
    id: stateFile
    path: root.statePath
    blockLoading: false
    watchChanges: false
    printErrors: false
    onLoaded: root.applyLoadedJson(text())
    onLoadFailed: {
      root.loaded = true
      root.scheduleSave()
    }
  }

  function applyLoadedJson(raw) {
    try {
      var parsed = JSON.parse(raw)
      if (parsed && typeof parsed === "object") {
        if (typeof parsed.widgetsLocked === "boolean")
          root.widgetsLocked = parsed.widgetsLocked
        if (parsed.enabledDesktop && typeof parsed.enabledDesktop === "object")
          root.enabledDesktop = Object.assign({}, root.enabledDesktop, parsed.enabledDesktop)
        if (parsed.positions && typeof parsed.positions === "object")
          root.positions = parsed.positions
        if (parsed.settings && typeof parsed.settings === "object")
          root.settings = Object.assign({}, root.settings, parsed.settings)
      }
    } catch (e) {
      console.warn("WidgetStudio: failed to parse state JSON:", e)
    }
    root.loaded = true
    if (root.enabledDesktop.weather) refreshWeather()
    if (root.enabledDesktop.resources || root.enabledDesktop.userCard) refreshSystemStats()
  }

  Timer {
    id: saveTimer
    interval: 250
    repeat: false
    onTriggered: root.writeStateNow()
  }

  function scheduleSave() {
    if (!root.loaded) return
    saveTimer.restart()
  }

  function writeStateNow() {
    var payload = JSON.stringify({
      widgetsLocked: root.widgetsLocked,
      enabledDesktop: root.enabledDesktop,
      positions: root.positions,
      settings: root.settings
    }, null, 2)
    Quickshell.execDetached(["mkdir", "-p", root.stateDir])
    stateFile.setText(payload)
  }

  // ---- One-shot startup binary probe ----
  function refreshBinaries() {
    if (binaryProbe.running) return
    binaryProbe.running = true
  }

  Process {
    id: binaryProbe
    command: ["sh", "-c", "for b in cava easyeffects gpu-screen-recorder songrec wpctl curl; do command -v \"$b\" >/dev/null 2>&1 && echo \"$b=1\" || echo \"$b=0\"; done"]
    running: true
    stdout: StdioCollector {
      onStreamFinished: {
        var next = Object.assign({}, root.binaries)
        var lines = this.text.split("\n")
        for (var i = 0; i < lines.length; i++) {
          var parts = lines[i].trim().split("=")
          if (parts.length === 2) next[parts[0]] = (parts[1] === "1")
        }
        root.binaries = next
      }
    }
  }

  // ---- System Resources & Host Info (active only when resources/userCard enabled) ----
  property int cpuPercent: 0
  property int memPercent: 0
  property string memUsedStr: "0.0 GB"
  property string memTotalStr: "0.0 GB"
  property int diskPercent: 0
  property string uptimeStr: "--"
  property string hostnameStr: "omarchy"
  property real _prevCpuTotal: 0
  property real _prevCpuIdle: 0

  readonly property bool needsStats: !!(enabledDesktop.resources || enabledDesktop.userCard)

  onNeedsStatsChanged: if (needsStats) refreshSystemStats()

  Timer {
    id: statsTimer
    interval: 3000
    repeat: true
    running: root.needsStats
    onTriggered: root.refreshSystemStats()
  }

  function refreshSystemStats() {
    if (statsProc.running) return
    statsProc.running = true
  }

  Process {
    id: statsProc
    command: ["sh", "-c", "head -n1 /proc/stat; free -m | awk '/Mem:/ {print $2, $3}'; df -P / | awk 'NR==2 {print $5}'; uptime -p | sed 's/^up //'; cat /etc/hostname 2>/dev/null || echo omarchy"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = this.text.trim().split("\n")
        if (lines.length >= 1) {
          var cpuParts = lines[0].trim().split(/\s+/)
          if (cpuParts.length >= 5 && cpuParts[0] === "cpu") {
            var user = Number(cpuParts[1]) || 0
            var nice = Number(cpuParts[2]) || 0
            var sys = Number(cpuParts[3]) || 0
            var idle = Number(cpuParts[4]) || 0
            var iowait = Number(cpuParts[5]) || 0
            var total = user + nice + sys + idle + iowait
            if (root._prevCpuTotal > 0 && total > root._prevCpuTotal) {
              var dt = total - root._prevCpuTotal
              var di = idle - root._prevCpuIdle
              root.cpuPercent = Math.max(0, Math.min(100, Math.round(100 * (dt - di) / dt)))
            }
            root._prevCpuTotal = total
            root._prevCpuIdle = idle
          }
        }
        if (lines.length >= 2) {
          var memParts = lines[1].trim().split(/\s+/)
          var totalMb = Number(memParts[0]) || 1
          var usedMb = Number(memParts[1]) || 0
          root.memPercent = Math.round(100 * usedMb / totalMb)
          root.memUsedStr = (usedMb / 1024).toFixed(1) + " GB"
          root.memTotalStr = (totalMb / 1024).toFixed(1) + " GB"
        }
        if (lines.length >= 3) {
          root.diskPercent = parseInt(lines[2], 10) || 0
        }
        if (lines.length >= 4) {
          root.uptimeStr = root.sanitizeText(lines[3], 40)
        }
        if (lines.length >= 5) {
          root.hostnameStr = root.sanitizeText(lines[4], 32)
        }
      }
    }
  }

  // ---- Weather (wttr.in JSON, active only when weather enabled) ----
  property bool weatherLoading: false
  property string weatherCity: "--"
  property string weatherTempC: "--"
  property string weatherFeelsC: "--"
  property string weatherDesc: "Loading..."
  property string weatherHumidity: "--"
  property string weatherWind: "--"
  property string weatherUpdated: ""

  Timer {
    id: weatherTimer
    interval: 1800000
    repeat: true
    running: !!root.enabledDesktop.weather
    onTriggered: root.refreshWeather()
  }

  function refreshWeather() {
    if (!binaries.curl || weatherProc.running) return
    weatherLoading = true
    var city = sanitizeText(settings.weatherCity || "", 60).replace(/[^a-zA-Z0-9 ,._-]/g, "")
    var url = "https://wttr.in/" + encodeURIComponent(city) + "?format=j1"
    weatherProc.command = ["curl", "-fsSL", "--max-time", "8", url]
    weatherProc.running = true
  }

  Process {
    id: weatherProc
    stdout: StdioCollector {
      onStreamFinished: {
        root.weatherLoading = false
        try {
          if (this.text.length > 524288) return
          var data = JSON.parse(this.text)
          var cur = data.current_condition && data.current_condition[0]
          var area = data.nearest_area && data.nearest_area[0]
          if (cur) {
            root.weatherTempC = root.sanitizeText(cur.temp_C, 8) + "°C"
            root.weatherFeelsC = root.sanitizeText(cur.FeelsLikeC, 8) + "°C"
            root.weatherDesc = root.sanitizeText(cur.weatherDesc && cur.weatherDesc[0] ? cur.weatherDesc[0].value : "", 48)
            root.weatherHumidity = root.sanitizeText(cur.humidity, 8) + "%"
            root.weatherWind = root.sanitizeText(cur.windspeedKmph, 8) + " km/h"
          }
          if (area && area.areaName && area.areaName[0]) {
            root.weatherCity = root.sanitizeText(area.areaName[0].value, 40)
          }
          root.weatherUpdated = Qt.formatTime(new Date(), "hh:mm")
        } catch (e) {
          root.weatherDesc = "Weather unavailable"
        }
      }
    }
    onExited: function(code) {
      if (code !== 0) {
        root.weatherLoading = false
        if (root.weatherTempC === "--") root.weatherDesc = "Offline"
      }
    }
  }

  // ---- Media + Synced Lyrics (MPRIS + lrclib.net) ----
  readonly property var activePlayer: {
    var list = Mpris.players ? Mpris.players.values : []
    for (var i = 0; i < list.length; i++) {
      if (list[i] && list[i].isPlaying) return list[i]
    }
    return list.length > 0 ? list[0] : null
  }
  readonly property string mediaTitle: activePlayer ? sanitizeText(activePlayer.trackTitle || "Nothing playing", 64) : "No player active"
  readonly property string mediaArtist: activePlayer ? sanitizeText(activePlayer.trackArtist || "", 64) : ""
  readonly property string mediaArt: activePlayer && activePlayer.trackArtUrl ? String(activePlayer.trackArtUrl) : ""
  readonly property bool mediaPlaying: !!(activePlayer && activePlayer.isPlaying)
  property string currentLyricLine: ""
  property var parsedLyrics: []
  property string _lastLyricsKey: ""

  onMediaTitleChanged: checkLyricsFetch()
  onMediaArtistChanged: checkLyricsFetch()

  function checkLyricsFetch() {
    if (!enabledDesktop.media || !binaries.curl || !activePlayer || !activePlayer.trackTitle) {
      parsedLyrics = []
      currentLyricLine = ""
      return
    }
    var key = mediaArtist + "::" + mediaTitle
    if (key === _lastLyricsKey) return
    _lastLyricsKey = key
    parsedLyrics = []
    currentLyricLine = ""
    var url = "https://lrclib.net/api/get?track_name=" + encodeURIComponent(activePlayer.trackTitle)
      + "&artist_name=" + encodeURIComponent(activePlayer.trackArtist || "")
    lyricsProc.command = ["curl", "-fsSL", "--max-time", "6", url]
    lyricsProc.running = false
    lyricsProc.running = true
  }

  Process {
    id: lyricsProc
    stdout: StdioCollector {
      onStreamFinished: {
        try {
          if (this.text.length > 262144) return
          var json = JSON.parse(this.text)
          var synced = json.syncedLyrics || ""
          var out = []
          var lines = synced.split("\n")
          for (var i = 0; i < lines.length && out.length < 300; i++) {
            var m = lines[i].match(/^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/)
            if (m) {
              var sec = parseInt(m[1], 10) * 60 + parseFloat(m[2])
              var txt = root.sanitizeText(m[3], 120)
              if (txt) out.push({ t: sec, text: txt })
            }
          }
          root.parsedLyrics = out
          root.updateActiveLyric()
        } catch (e) {
          root.parsedLyrics = []
        }
      }
    }
  }

  Timer {
    id: lyricsSyncTimer
    interval: 500
    repeat: true
    running: !!(root.enabledDesktop.media && root.mediaPlaying && root.parsedLyrics.length > 0)
    onTriggered: root.updateActiveLyric()
  }

  function updateActiveLyric() {
    if (!activePlayer || parsedLyrics.length === 0) {
      currentLyricLine = ""
      return
    }
    var pos = Number(activePlayer.position || 0)
    var line = ""
    for (var i = 0; i < parsedLyrics.length; i++) {
      if (parsedLyrics[i].t <= pos + 0.2) line = parsedLyrics[i].text
      else break
    }
    currentLyricLine = line
  }

  // ---- Desktop Timers ----
  property var activeTimers: []

  Timer {
    id: desktopCountdownTick
    interval: 1000
    repeat: true
    running: root.activeTimers.length > 0
    onTriggered: {
      var list = root.activeTimers.slice()
      var changed = false
      for (var i = list.length - 1; i >= 0; i--) {
        if (list[i].running && list[i].remaining > 0) {
          list[i] = Object.assign({}, list[i], { remaining: list[i].remaining - 1 })
          changed = true
          if (list[i].remaining === 0) {
            list[i].running = false
            Quickshell.execDetached(["notify-send", "Timer finished", list[i].label])
          }
        }
      }
      if (changed) root.activeTimers = list
    }
  }

  function addTimer(seconds, label) {
    var list = activeTimers.slice()
    if (list.length >= 6) return
    list.push({
      label: sanitizeText(label || "Timer", 32),
      total: seconds,
      remaining: seconds,
      running: true
    })
    activeTimers = list
  }

  function toggleTimerRunning(idx) {
    var list = activeTimers.slice()
    if (idx < 0 || idx >= list.length) return
    list[idx] = Object.assign({}, list[idx], { running: !list[idx].running })
    activeTimers = list
  }

  function removeTimer(idx) {
    var list = activeTimers.slice()
    if (idx < 0 || idx >= list.length) return
    list.splice(idx, 1)
    activeTimers = list
  }

  // ---- Pomodoro Overlay State ----
  property string pomodoroPhase: "Focus"
  property int pomodoroSeconds: 25 * 60
  property bool pomodoroRunning: false

  Timer {
    id: pomodoroTimer
    interval: 1000
    repeat: true
    running: root.pomodoroRunning
    onTriggered: {
      if (root.pomodoroSeconds > 0) {
        root.pomodoroSeconds--
      } else {
        root.pomodoroRunning = false
        Quickshell.execDetached(["notify-send", "Pomodoro", root.pomodoroPhase + " session complete!"])
        if (root.pomodoroPhase === "Focus") setPomodoroMode("Break")
        else setPomodoroMode("Focus")
      }
    }
  }

  function setPomodoroMode(mode) {
    pomodoroRunning = false
    pomodoroPhase = mode
    pomodoroSeconds = (mode === "Focus" ? 25 : 5) * 60
  }

  function togglePomodoro() {
    pomodoroRunning = !pomodoroRunning
  }

  function resetPomodoro() {
    setPomodoroMode(pomodoroPhase)
  }

  // ---- Drop Shelf State ----
  property var shelfFiles: []

  function addShelfUrl(urlStr) {
    var clean = String(urlStr || "").replace(/^file:\/\//, "").trim()
    if (!clean) return
    clean = decodeURIComponent(clean)
    if (shelfFiles.indexOf(clean) !== -1) return
    if (shelfFiles.length >= 24) return
    shelfFiles = shelfFiles.concat([clean])
  }

  function removeShelfFile(idx) {
    var next = shelfFiles.slice()
    if (idx < 0 || idx >= next.length) return
    next.splice(idx, 1)
    shelfFiles = next
  }

  function clearShelf() {
    shelfFiles = []
  }

  // ---- Screen Recorder ----
  property bool recordingActive: false
  property string recordingStatus: "Idle"

  function toggleScreenRecording(mode) {
    var cmd = mode === "region"
      ? ["omarchy-capture-screenrecording", "region"]
      : ["omarchy-capture-screenrecording"]
    Quickshell.execDetached(cmd)
    recordingActive = !recordingActive
    recordingStatus = recordingActive ? "Recording toggled" : "Idle"
  }

  // ---- Football Tracker (ESPN Public Scoreboard JSON) ----
  property string footballLeague: "eng.1"
  property bool footballLoading: false
  property var footballMatches: []

  function setFootballLeague(code) {
    footballLeague = code
    refreshFootball()
  }

  function refreshFootball() {
    if (!binaries.curl || footballProc.running) return
    footballLoading = true
    var url = "https://site.api.espn.com/apis/site/v2/sports/soccer/" + encodeURIComponent(footballLeague) + "/scoreboard"
    footballProc.command = ["curl", "-fsSL", "--max-time", "8", url]
    footballProc.running = true
  }

  Process {
    id: footballProc
    stdout: StdioCollector {
      onStreamFinished: {
        root.footballLoading = false
        try {
          if (this.text.length > 524288) return
          var data = JSON.parse(this.text)
          var events = data.events || []
          var out = []
          for (var i = 0; i < events.length && out.length < 16; i++) {
            var ev = events[i]
            var comp = ev.competitions && ev.competitions[0]
            if (!comp || !comp.competitors || comp.competitors.length < 2) continue
            var homeTeam = comp.competitors[0]
            var awayTeam = comp.competitors[1]
            out.push({
              home: root.sanitizeText(homeTeam.team ? homeTeam.team.shortDisplayName : "Home", 24),
              away: root.sanitizeText(awayTeam.team ? awayTeam.team.shortDisplayName : "Away", 24),
              homeScore: root.sanitizeText(homeTeam.score || "0", 6),
              awayScore: root.sanitizeText(awayTeam.score || "0", 6),
              status: root.sanitizeText(ev.status && ev.status.type ? ev.status.type.shortDetail : "", 28)
            })
          }
          root.footballMatches = out
        } catch (e) {
          root.footballMatches = []
        }
      }
    }
    onExited: function(code) {
      if (code !== 0) root.footballLoading = false
    }
  }

  // ---- EasyEffects & SongRec ----
  property var eqPresets: []
  property string eqStatus: ""
  property bool songRecListening: false
  property string songRecResult: ""

  function refreshEasyEffectsPresets() {
    if (!binaries.easyeffects || eqListProc.running) return
    eqListProc.running = true
  }

  Process {
    id: eqListProc
    command: ["easyeffects", "-p"]
    stdout: StdioCollector {
      onStreamFinished: {
        var lines = this.text.split("\n")
        var out = []
        for (var i = 0; i < lines.length && out.length < 20; i++) {
          var clean = root.sanitizeText(lines[i], 48)
          if (clean && clean.indexOf("Output") === -1 && clean.indexOf("Input") === -1)
            out.push(clean)
        }
        root.eqPresets = out
      }
    }
  }

  function applyEasyEffectsPreset(name) {
    if (!binaries.easyeffects) return
    Quickshell.execDetached(["easyeffects", "-l", String(name)])
    eqStatus = "Loaded: " + sanitizeText(name, 32)
  }

  function startSongRecognition() {
    if (!binaries.songrec || songRecProc.running) return
    songRecListening = true
    songRecResult = "Listening..."
    songRecProc.running = true
  }

  Process {
    id: songRecProc
    command: ["songrec", "recognize", "-d", "default"]
    stdout: StdioCollector {
      onStreamFinished: {
        root.songRecListening = false
        var clean = root.sanitizeText(this.text, 120)
        root.songRecResult = clean || "No match found"
      }
    }
    onExited: function(code) {
      root.songRecListening = false
      if (code !== 0 && root.songRecResult === "Listening...") {
        root.songRecResult = "Could not capture audio"
      }
    }
  }

  // ---- Desktop Canvas (13 widgets across monitors) ----
  Variants {
    model: Quickshell.screens
    delegate: Component {
      DesktopCanvas {
        required property var modelData
        screen: modelData
        service: root
        strings: strings
      }
    }
  }

  // ---- Floating Overlays (10 utility panels) ----
  FloatingTools {
    service: root
    strings: strings
  }
}
