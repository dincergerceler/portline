/// Embedded Apple-native HTML/CSS/JS companion interface served directly to
/// Windows / Mac / Linux browsers over local Wi-Fi — featuring the real
/// Portline app icon (favicon + header), realistic Titanium iPhone Pro frame,
/// unified connection status, and live TR/EN language sync from iPhone.
String buildWebCompanionHtml({
  required String deviceName,
  required bool pinRequired,
  String languageCode = 'en',
}) {
  final safeDevice = _escapeHtml(deviceName);
  const supported = {'en', 'tr', 'de', 'es', 'fr', 'it', 'pt', 'ru', 'ar'};
  final safeLang = supported.contains(languageCode) ? languageCode : 'en';
  return '''<!DOCTYPE html>
<html lang="$safeLang">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <meta name="theme-color" content="#007AFF" />
  <meta name="apple-mobile-web-app-capable" content="yes" />
  <link rel="manifest" href="/manifest.json" />
  <link rel="icon" type="image/png" href="/favicon.png" />
  <link rel="apple-touch-icon" href="/favicon.png" />
  <title>Portline — $safeDevice</title>
  <style>
    :root {
      --bg: #F2F2F7;
      --surface: #FFFFFF;
      --surface-alt: #E5E5EA;
      --border: #E2E2E7;
      --ink: #1C1C1E;
      --ink-muted: #636366;
      --accent: #007AFF;
      --accent-soft: #E8F2FF;
      --accent-hover: #0062CC;
      --green: #34C759;
      --mono: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
      --sans: -apple-system, BlinkMacSystemFont, "Segoe UI", Inter, Helvetica, Arial, sans-serif;
    }
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: var(--sans);
      background: var(--bg);
      color: var(--ink);
      line-height: 1.45;
      -webkit-font-smoothing: antialiased;
    }
    .shell {
      max-width: 1020px;
      margin: 0 auto;
      padding: 28px 20px 64px;
    }
    header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding-bottom: 18px;
      border-bottom: 1px solid var(--border);
      margin-bottom: 28px;
      gap: 16px;
      flex-wrap: wrap;
    }
    .brand { display: flex; align-items: center; gap: 14px; }
    .brand-icon {
      width: 48px;
      height: 48px;
      border-radius: 13px;
      object-fit: cover;
      display: block;
      border: 1px solid rgba(0, 0, 0, 0.08);
      box-shadow: 0 4px 12px rgba(0, 0, 0, 0.14);
    }
    .brand-title {
      font-size: 26px;
      font-weight: 800;
      letter-spacing: -0.045em;
      line-height: 1.05;
      color: var(--ink);
    }
    .brand-title .brand-accent {
      color: var(--accent);
      font-weight: 600;
    }
    .brand-sub { font-size: 12.5px; color: var(--ink-muted); margin-top: 2px; }
    .status-pill {
      display: inline-flex; align-items: center; gap: 8px;
      background: var(--surface); border: 1px solid var(--border);
      border-radius: 999px; padding: 7px 14px; font-size: 13px; font-weight: 600;
      color: var(--ink);
    }
    .header-actions {
      display: flex;
      align-items: center;
      gap: 10px;
      flex-wrap: wrap;
    }
    .pwa-tip {
      display: none;
      margin: -14px 0 20px;
      padding: 12px 16px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      font-size: 13px;
      color: var(--ink-muted);
      line-height: 1.5;
    }
    .pwa-tip b { color: var(--ink); }
    .file-thumb-wrap {
      width: 48px;
      height: 48px;
      border-radius: 10px;
      overflow: hidden;
      flex-shrink: 0;
      position: relative;
      background: var(--surface-alt);
      border: 1px solid var(--border);
      cursor: pointer;
      display: grid;
      place-items: center;
    }
    .file-thumb {
      width: 100%;
      height: 100%;
      object-fit: cover;
      display: block;
    }
    .video-thumb-badge {
      width: 48px;
      height: 48px;
      border-radius: 10px;
      background: #1C1C1E;
      color: #FFFFFF;
      display: grid;
      place-items: center;
      flex-shrink: 0;
      cursor: pointer;
      border: 1px solid var(--border);
    }
    .file-actions {
      display: flex;
      align-items: center;
      gap: 6px;
      flex-shrink: 0;
    }
    .lightbox {
      position: fixed;
      inset: 0;
      background: rgba(12, 12, 14, 0.92);
      backdrop-filter: blur(8px);
      display: none;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      z-index: 80;
      padding: 20px;
      gap: 14px;
    }
    .lightbox.open { display: flex; }
    .lightbox-top {
      width: 100%;
      max-width: 960px;
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      color: #FFFFFF;
    }
    .lightbox-title {
      font-size: 14px;
      font-weight: 600;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .lightbox-body {
      max-width: 94vw;
      max-height: 78vh;
      display: grid;
      place-items: center;
    }
    .lightbox-body img,
    .lightbox-body video {
      max-width: 94vw;
      max-height: 78vh;
      border-radius: 12px;
      box-shadow: 0 24px 60px rgba(0, 0, 0, 0.55);
      background: #000;
    }
    .led { width: 8px; height: 8px; border-radius: 50%; background: var(--green); }
    .led.offline { background: #FF3B30; }
    .grid {
      display: grid;
      grid-template-columns: 310px 1fr;
      gap: 28px;
      align-items: start;
    }
    @media (max-width: 840px) {
      .grid { grid-template-columns: 1fr; }
    }

    /* Photorealistic Brushed Titanium iPhone Pro Hardware */
    .iphone-stage {
      display: flex;
      flex-direction: column;
      align-items: center;
      padding-top: 4px;
    }
    .iphone-hardware {
      position: relative;
      width: 282px;
      border-radius: 50px;
      padding: 4px;
      background: linear-gradient(145deg, #A39E93 0%, #59564F 22%, #8A857B 50%, #44423D 78%, #9B968B 100%);
      box-shadow:
        0 30px 60px rgba(23, 22, 20, 0.22),
        0 10px 22px rgba(23, 22, 20, 0.12),
        inset 0 1px 1px rgba(255, 255, 255, 0.5);
      transition: transform 0.18s ease, box-shadow 0.18s ease;
    }
    .iphone-hardware.dragover {
      transform: translateY(-3px) scale(1.015);
      box-shadow:
        0 34px 66px rgba(0, 122, 255, 0.24),
        0 10px 22px rgba(23, 22, 20, 0.14);
    }
    .hw-btn {
      position: absolute;
      width: 3.5px;
      background: linear-gradient(180deg, #9F9A8F, #524F49, #8C877D);
      border-radius: 2px;
      box-shadow: inset 0 0 1px rgba(255,255,255,0.4);
    }
    .btn-action { left: -3.5px; top: 96px; height: 22px; }
    .btn-vol-up { left: -3.5px; top: 136px; height: 44px; }
    .btn-vol-down { left: -3.5px; top: 192px; height: 44px; }
    .btn-power { right: -3.5px; top: 150px; height: 64px; }

    .iphone-bezel {
      background: #0A0A0B;
      border-radius: 46px;
      padding: 10px;
      box-shadow: inset 0 0 0 1px rgba(255, 255, 255, 0.08);
    }

    .iphone-screen {
      position: relative;
      background: linear-gradient(165deg, #F7F8FC 0%, #EEF1F7 55%, #E5E9F2 100%);
      border-radius: 37px;
      min-height: 516px;
      padding: 12px 16px 10px;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      cursor: pointer;
      overflow: hidden;
      transition: background 0.15s ease;
    }
    .iphone-screen::before {
      content: "";
      position: absolute;
      inset: 0;
      background: linear-gradient(125deg, rgba(255,255,255,0.42) 0%, rgba(255,255,255,0) 42%);
      pointer-events: none;
    }
    .iphone-screen.dragover {
      background: linear-gradient(165deg, #EEF6FF 0%, #DCEBFF 100%);
    }

    .ios-statusbar {
      width: 100%;
      display: grid;
      grid-template-columns: 1fr auto 1fr;
      align-items: center;
      margin-bottom: 18px;
      position: relative;
      z-index: 2;
    }
    .ios-time {
      font-size: 12px;
      font-weight: 600;
      letter-spacing: -0.02em;
      text-align: left;
      padding-left: 8px;
      color: var(--ink);
    }
    .dynamic-island {
      width: 84px;
      height: 24px;
      background: #080809;
      border-radius: 999px;
      display: flex;
      align-items: center;
      justify-content: flex-end;
      gap: 6px;
      padding: 0 7px;
      box-shadow: inset 0 0 0 0.5px rgba(255,255,255,0.1);
    }
    .camera-lens {
      width: 11px;
      height: 11px;
      border-radius: 50%;
      background: radial-gradient(circle at 35% 35%, #374B6E 0%, #161C26 55%, #07080A 100%);
      border: 1px solid #1E2128;
    }
    .island-led {
      width: 5px;
      height: 5px;
      border-radius: 50%;
      background: var(--green);
    }
    .ios-icons {
      display: flex;
      align-items: center;
      justify-content: flex-end;
      gap: 5px;
      padding-right: 6px;
      color: var(--ink);
    }

    .phone-header-chip {
      font-family: var(--mono);
      font-size: 10.5px;
      color: var(--ink-muted);
      background: rgba(255,255,255,0.72);
      border: 1px solid rgba(23,22,20,0.08);
      padding: 4px 10px;
      border-radius: 999px;
      margin-bottom: 24px;
      position: relative;
      z-index: 2;
    }
    .phone-drop-card {
      width: 100%;
      background: rgba(255, 255, 255, 0.88);
      backdrop-filter: blur(8px);
      border: 1.5px dashed #C7C2B6;
      border-radius: 22px;
      padding: 28px 16px;
      display: flex;
      flex-direction: column;
      align-items: center;
      position: relative;
      z-index: 2;
      transition: border-color 0.15s ease, background 0.15s ease;
    }
    .iphone-screen:hover .phone-drop-card,
    .iphone-screen.dragover .phone-drop-card {
      border-color: var(--accent);
      background: #FFFFFF;
    }
    .attach-circle {
      width: 60px;
      height: 60px;
      border-radius: 50%;
      background: var(--accent-soft);
      border: 1px solid rgba(0, 122, 255, 0.22);
      display: grid;
      place-items: center;
      margin-bottom: 14px;
      color: var(--accent);
    }
    .phone-drop-title {
      font-size: 15px;
      font-weight: 600;
      letter-spacing: -0.02em;
      margin-bottom: 6px;
      color: var(--ink);
    }
    .phone-drop-hint {
      font-size: 12px;
      color: var(--ink-muted);
      line-height: 1.4;
    }
    .progress-wrap {
      display: none;
      width: 100%;
      margin-top: 16px;
    }
    .progress-bar {
      height: 5px;
      background: var(--surface-alt);
      border-radius: 99px;
      overflow: hidden;
    }
    .progress-fill {
      height: 100%;
      width: 0%;
      background: var(--accent);
      transition: width 0.1s linear;
    }
    .progress-text {
      font-family: var(--mono);
      font-size: 11px;
      color: var(--ink-muted);
      margin-top: 6px;
      word-break: break-all;
    }
    .home-indicator {
      width: 98px;
      height: 4px;
      background: rgba(23, 22, 20, 0.28);
      border-radius: 999px;
      margin-top: auto;
      position: relative;
      z-index: 2;
    }

    .right-col {
      display: flex;
      flex-direction: column;
      gap: 20px;
    }
    .card {
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 14px;
      padding: 20px;
    }
    .section-label {
      font-size: 11px;
      font-weight: 600;
      letter-spacing: 0.08em;
      text-transform: uppercase;
      color: var(--ink-muted);
      margin-bottom: 14px;
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .list { display: flex; flex-direction: column; gap: 8px; }
    .empty {
      padding: 26px 12px;
      text-align: center;
      color: var(--ink-muted);
      font-size: 13px;
      border: 1px solid var(--border);
      border-radius: 10px;
      background: var(--bg);
    }
    .file-row {
      display: flex;
      align-items: center;
      justify-content: space-between;
      gap: 12px;
      padding: 12px 14px;
      border: 1px solid var(--border);
      border-radius: 10px;
      background: var(--surface);
    }
    .file-left { display: flex; align-items: center; gap: 12px; min-width: 0; }
    .ext-badge {
      font-family: var(--mono);
      font-size: 10px;
      font-weight: 700;
      padding: 5px 7px;
      border-radius: 6px;
      background: var(--surface-alt);
      color: var(--ink);
      min-width: 44px;
      text-align: center;
      flex-shrink: 0;
    }
    .file-meta { min-width: 0; }
    .file-name {
      font-size: 14px;
      font-weight: 500;
      white-space: nowrap;
      overflow: hidden;
      text-overflow: ellipsis;
    }
    .file-sub {
      font-family: var(--mono);
      font-size: 11px;
      color: var(--ink-muted);
      margin-top: 2px;
    }
    .btn {
      appearance: none;
      border: 1px solid var(--border);
      background: var(--surface);
      color: var(--ink);
      font-family: var(--sans);
      font-size: 13px;
      font-weight: 500;
      padding: 7px 13px;
      border-radius: 8px;
      cursor: pointer;
      text-decoration: none;
      display: inline-flex;
      align-items: center;
      gap: 6px;
      flex-shrink: 0;
    }
    .btn:hover { background: var(--surface-alt); }
    .btn-primary {
      background: var(--accent);
      border-color: var(--accent);
      color: #FFFFFF;
    }
    .btn-primary:hover {
      background: var(--accent-hover);
      border-color: var(--accent-hover);
    }
    textarea {
      width: 100%;
      min-height: 78px;
      border: 1px solid var(--border);
      border-radius: 10px;
      padding: 12px;
      font-family: var(--sans);
      font-size: 14px;
      background: var(--bg);
      color: var(--ink);
      resize: vertical;
      outline: none;
    }
    textarea:focus { border-color: var(--accent); background: var(--surface); }
    .clip-actions { display: flex; justify-content: flex-end; margin: 10px 0 14px; }
    .clip-item {
      border: 1px solid var(--border);
      border-radius: 10px;
      padding: 12px;
      background: var(--bg);
    }
    .clip-text { font-size: 13px; white-space: pre-wrap; word-break: break-word; margin-bottom: 8px; }
    .clip-footer {
      display: flex; justify-content: space-between; align-items: center;
      font-size: 11px; color: var(--ink-muted); font-family: var(--mono);
    }
    .pin-overlay {
      position: fixed; inset: 0; background: rgba(242, 242, 247, 0.96);
      display: ${pinRequired ? 'grid' : 'none'};
      place-items: center; z-index: 50; padding: 20px;
    }
    .pin-box {
      width: 100%; max-width: 360px; background: var(--surface);
      border: 1px solid var(--border); border-radius: 16px;
      padding: 28px; text-align: center;
    }
    .pin-input {
      width: 100%; font-family: var(--mono); font-size: 24px;
      letter-spacing: 0.35em; text-align: center; padding: 12px;
      border: 1px solid var(--border); border-radius: 10px;
      background: var(--bg); margin: 16px 0 12px; outline: none;
    }
    .pin-input:focus { border-color: var(--accent); background: #fff; }
    .pin-error { color: #FF3B30; font-size: 12px; min-height: 18px; margin-bottom: 8px; }

    /* Live HD Camera Player — full portrait & landscape support with zero cropping */
    .cam-card { display: block; }
    .cam-viewport {
      position: relative;
      width: 100%;
      min-height: 260px;
      max-height: 540px;
      background: #0B0B0D;
      border-radius: 12px;
      overflow: hidden;
      border: 1px solid var(--border);
      display: none;
      place-items: center;
      margin-bottom: 12px;
    }
    .cam-viewport.active { display: grid; }
    .cam-viewport img, .cam-viewport video {
      max-width: 100%;
      max-height: 540px;
      width: auto;
      height: auto;
      object-fit: contain;
      display: block;
      transition: transform 0.18s ease;
    }
    .cam-viewport:fullscreen {
      max-height: none;
      width: 100vw;
      height: 100vh;
      border-radius: 0;
      border: none;
      margin: 0;
    }
    .cam-viewport:fullscreen img,
    .cam-viewport:fullscreen video {
      max-width: 100vw;
      max-height: 100vh;
      width: 100%;
      height: 100%;
      object-fit: contain;
    }
    .btn-danger {
      background: #FF3B30;
      border-color: #FF3B30;
      color: #FFFFFF;
    }
    .btn-danger:hover {
      background: #D92D24;
      border-color: #D92D24;
    }
    .btn-ghost-danger {
      color: #FF3B30;
      border-color: rgba(255, 59, 48, 0.3);
    }
    .btn-ghost-danger:hover {
      background: rgba(255, 59, 48, 0.1);
    }
    .btn-icon-del {
      padding: 6px 9px;
      font-size: 13px;
      line-height: 1;
      color: var(--ink-muted);
    }
    .btn-icon-del:hover {
      color: #FF3B30;
      border-color: rgba(255, 59, 48, 0.35);
      background: rgba(255, 59, 48, 0.08);
    }
    .cancel-upload-btn {
      margin-top: 10px;
      padding: 5px 12px;
      font-size: 11.5px;
    }
    .pc-cam-help {
      display: none;
      margin-top: 10px;
      padding: 12px;
      border-radius: 10px;
      background: var(--bg);
      border: 1px solid var(--border);
      font-size: 12px;
      color: var(--ink-muted);
      line-height: 1.5;
    }
    .pc-cam-help code {
      font-family: var(--mono);
      background: var(--surface);
      padding: 2px 5px;
      border-radius: 4px;
      color: var(--ink);
    }
    .cam-live-badge {
      position: absolute;
      top: 10px;
      left: 10px;
      background: rgba(0,0,0,0.72);
      color: #fff;
      font-family: var(--mono);
      font-size: 11px;
      font-weight: 700;
      padding: 4px 10px;
      border-radius: 999px;
      display: inline-flex;
      align-items: center;
      gap: 6px;
    }
    .cam-live-dot {
      width: 7px; height: 7px; border-radius: 50%; background: #FF3B30;
    }
    .cam-controls {
      display: flex;
      flex-wrap: wrap;
      gap: 8px;
      margin-top: 12px;
    }
    .btn-active {
      background: var(--accent-soft);
      border-color: var(--accent);
      color: var(--accent);
    }
  </style>
</head>
<body>
  <div id="pinOverlay" class="pin-overlay">
    <div class="pin-box">
      <div id="pinTitle" class="brand-title" style="margin-bottom:6px;">Oturum PIN Kodu</div>
      <div id="pinSub" class="brand-sub">Devam etmek için iPhone ekranındaki 6 haneli kodu girin.</div>
      <input id="pinInput" class="pin-input" maxlength="6" inputmode="numeric" placeholder="000000" />
      <div id="pinError" class="pin-error"></div>
      <button id="pinSubmit" class="btn btn-primary" style="width:100%;justify-content:center;padding:10px;">Bağlan</button>
    </div>
  </div>

  <div class="shell">
    <header>
      <div class="brand">
        <img src="/favicon.png" class="brand-icon" alt="Portline" />
        <div>
          <div class="brand-title">Port<span class="brand-accent">line</span></div>
          <div id="brandSub" class="brand-sub">$safeDevice • Yerel Wi-Fi Köprüsü</div>
        </div>
      </div>
      <div class="header-actions">
        <button id="pwaInstallBtn" class="btn" type="button">Masaüstüne Ekle</button>
        <div class="status-pill">
          <span id="statusLed" class="led"></span>
          <span id="statusText">Bağlantı Aktif</span>
        </div>
      </div>
    </header>
    <div id="pwaTip" class="pwa-tip"></div>

    <div class="grid">
      <div class="iphone-stage">
        <div id="iphoneFrame" class="iphone-hardware">
          <div class="hw-btn btn-action"></div>
          <div class="hw-btn btn-vol-up"></div>
          <div class="hw-btn btn-vol-down"></div>
          <div class="hw-btn btn-power"></div>

          <div class="iphone-bezel">
            <div id="dropzone" class="iphone-screen">
              <input id="fileInput" type="file" multiple hidden />

              <div class="ios-statusbar">
                <div id="iosClock" class="ios-time">09:41</div>
                <div class="dynamic-island">
                  <span class="island-led"></span>
                  <span class="camera-lens"></span>
                </div>
                <div class="ios-icons">
                  <svg width="13" height="10" viewBox="0 0 16 12" fill="currentColor">
                    <rect x="0" y="8" width="3" height="4" rx="1"/>
                    <rect x="4.3" y="5.5" width="3" height="6.5" rx="1"/>
                    <rect x="8.6" y="3" width="3" height="9" rx="1"/>
                    <rect x="13" y="0" width="3" height="12" rx="1"/>
                  </svg>
                  <svg width="13" height="10" viewBox="0 0 16 12" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round">
                    <path d="M1.5 4C5.2 0.8 10.8 0.8 14.5 4"/>
                    <path d="M4 6.8C6.3 4.8 9.7 4.8 12 6.8"/>
                    <circle cx="8" cy="10" r="1.2" fill="currentColor" stroke="none"/>
                  </svg>
                  <svg width="20" height="10" viewBox="0 0 24 12" fill="none">
                    <rect x="1" y="1.5" width="19" height="9" rx="2.5" stroke="currentColor" stroke-width="1.3"/>
                    <rect x="3" y="3.5" width="14" height="5" rx="1" fill="currentColor"/>
                    <path d="M21.5 4.2V7.8" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
                  </svg>
                </div>
              </div>

              <div id="phoneDeviceTag" class="phone-header-chip">$safeDevice</div>

              <div class="phone-drop-card">
                <div class="attach-circle">
                  <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/>
                  </svg>
                </div>
                <div id="dropTitle" class="phone-drop-title">iPhone'a Gönder</div>
                <div id="dropHint" class="phone-drop-hint">Fotoğraf veya belgeyi ekrana sürükleyip bırakın ya da dokunun</div>

                <div id="progressWrap" class="progress-wrap">
                  <div class="progress-bar"><div id="progressFill" class="progress-fill"></div></div>
                  <div id="progressText" class="progress-text">Gönderiliyor...</div>
                  <button id="cancelUploadBtn" class="btn btn-ghost-danger cancel-upload-btn" type="button">İptal Et</button>
                </div>
              </div>

              <div style="flex:1; min-height:24px;"></div>
              <div class="home-indicator"></div>
            </div>
          </div>
        </div>
      </div>

      <div class="right-col">
        <section id="liveTransferCard" class="card" style="display:none;border-color:var(--accent);">
          <div class="section-label" style="margin-bottom:8px;">
            <span id="liveTransferDir" style="color:var(--accent);">Aktarım Sürüyor</span>
            <span id="liveTransferMetric" style="font-family:var(--mono);color:var(--accent);text-transform:none;letter-spacing:0;">0%</span>
          </div>
          <div id="liveTransferName" class="file-name" style="margin-bottom:10px;"></div>
          <div class="progress-bar"><div id="liveTransferFill" class="progress-fill"></div></div>
        </section>

        <section id="camCard" class="card cam-card">
          <div class="section-label">
            <span id="camLabel">Canlı HD Kamera</span>
            <span style="font-family:var(--mono);">iPhone ↔ PC</span>
          </div>
          <div id="camViewport" class="cam-viewport">
            <img id="camImg" alt="Live Camera" />
            <div class="cam-live-badge"><span class="cam-live-dot"></span>iPHONE • HD</div>
          </div>
          <div id="pcCamViewport" class="cam-viewport">
            <video id="pcCamVideo" autoplay playsinline muted></video>
            <div class="cam-live-badge"><span class="cam-live-dot"></span>PC → iPHONE</div>
          </div>
          <div class="cam-controls">
            <button id="pcShareCamBtn" class="btn btn-primary">PC Kamerasını iPhone'a Paylaş</button>
            <button id="camFlipBtn" class="btn" style="display:none;">Çevir</button>
            <button id="camRotateBtn" class="btn" style="display:none;">Döndür</button>
            <button id="camFlashBtn" class="btn" style="display:none;">Flaş</button>
            <button id="camSnapBtn" class="btn" style="display:none;">HD Fotoğraf Çek</button>
            <button id="camStopPhoneBtn" class="btn btn-danger" style="display:none;">Durdur</button>
            <button id="camFsBtn" class="btn" style="display:none;margin-left:auto;">Tam Ekran</button>
          </div>
          <div id="pcCamHelp" class="pc-cam-help"></div>
        </section>

        <section class="card">
          <div class="section-label">
            <span id="filesLabel">Paylaşılan Dosyalar</span>
            <div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;">
              <a id="zipAllBtn" class="btn" style="display:none;padding:4px 10px;font-size:11.5px;text-transform:none;letter-spacing:0;" href="/api/files/zip" download="Portline_Files.zip">Download All (ZIP)</a>
              <button id="clearFilesBtn" class="btn btn-ghost-danger" type="button" style="display:none;padding:4px 10px;font-size:11.5px;text-transform:none;letter-spacing:0;">Temizle</button>
              <span id="fileCount" style="font-family:var(--mono);">0</span>
            </div>
          </div>
          <div id="fileList" class="list">
            <div class="empty">Henüz paylaşılan dosya yok.</div>
          </div>
        </section>

        <section class="card">
          <div class="section-label">
            <span id="clipLabel">Canlı Pano</span>
            <span style="font-family:var(--mono);">PC ↔ iPhone</span>
          </div>
          <textarea id="clipInput" placeholder="Link, not veya metin yapıştırın..."></textarea>
          <div class="clip-actions">
            <button id="clipSendBtn" class="btn btn-primary">iPhone'a Gönder</button>
          </div>
          <div id="clipList" class="list">
            <div class="empty">Pano henüz boş.</div>
          </div>
        </section>
      </div>
    </div>
  </div>

  <div id="lightbox" class="lightbox" role="dialog" aria-modal="true">
    <div class="lightbox-top">
      <div id="lightboxTitle" class="lightbox-title"></div>
      <div style="display:flex;gap:8px;">
        <a id="lightboxDownload" class="btn btn-primary" download>Download</a>
        <button id="lightboxClose" class="btn" type="button">✕</button>
      </div>
    </div>
    <div id="lightboxBody" class="lightbox-body"></div>
  </div>

  <script>
    const I18N = {
      en: {
        sub: 'Local Wi-Fi Bridge', connected: 'Connected', reconnecting: 'Reconnecting...',
        dropTitle: 'Send to iPhone', dropHint: 'Drag and drop photos or documents onto the screen, or click',
        filesLabel: 'Shared Files', items: 'items', filesEmpty: 'No shared files yet.', download: 'Download', downloadZip: 'Download All (ZIP)',
        clipLabel: 'Live Clipboard', clipPlaceholder: 'Paste a link, note, or text...', clipSend: 'Send to iPhone',
        clipEmpty: 'Clipboard is empty.', copy: 'Copy', copied: 'Copied',
        pinTitle: 'Session PIN', pinSub: 'Enter the 6-digit code shown on your iPhone to continue.', pinBtn: 'Connect', pinErr: 'Incorrect PIN.'
      },
      tr: {
        sub: 'Yerel Wi-Fi Köprüsü', connected: 'Bağlantı Aktif', reconnecting: 'Yeniden Bağlanıyor...',
        dropTitle: "iPhone'a Gönder", dropHint: 'Fotoğraf veya belgeyi ekrana sürükleyip bırakın ya da dokunun',
        filesLabel: 'Paylaşılan Dosyalar', items: 'öğe', filesEmpty: 'Henüz paylaşılan dosya yok.', download: 'İndir', downloadZip: 'Tümünü İndir (ZIP)',
        clipLabel: 'Canlı Pano', clipPlaceholder: 'Link, not veya metin yapıştırın...', clipSend: "iPhone'a Gönder",
        clipEmpty: 'Pano henüz boş.', copy: 'Kopyala', copied: 'Kopyalandı',
        pinTitle: 'Oturum PIN Kodu', pinSub: 'Devam etmek için iPhone ekranındaki 6 haneli kodu girin.', pinBtn: 'Bağlan', pinErr: 'PIN kodu hatalı.'
      },
      de: {
        sub: 'Lokale WLAN-Brücke', connected: 'Verbunden', reconnecting: 'Verbinde erneut...',
        dropTitle: 'An iPhone senden', dropHint: 'Fotos oder Dokumente hier ablegen oder klicken',
        filesLabel: 'Geteilte Dateien', items: 'Objekte', filesEmpty: 'Noch keine Dateien.', download: 'Laden', downloadZip: 'Alle laden (ZIP)',
        clipLabel: 'Live-Zwischenablage', clipPlaceholder: 'Link oder Text einfügen...', clipSend: 'An iPhone senden',
        clipEmpty: 'Zwischenablage ist leer.', copy: 'Kopieren', copied: 'Kopiert',
        pinTitle: 'Sitzungs-PIN', pinSub: '6-stelligen Code vom iPhone eingeben.', pinBtn: 'Verbinden', pinErr: 'Falsche PIN.'
      },
      es: {
        sub: 'Puente Wi-Fi local', connected: 'Conectado', reconnecting: 'Reconectando...',
        dropTitle: 'Enviar a iPhone', dropHint: 'Arrastra fotos o documentos a la pantalla o haz clic',
        filesLabel: 'Archivos compartidos', items: 'elementos', filesEmpty: 'Sin archivos aún.', download: 'Descargar', downloadZip: 'Descargar todo (ZIP)',
        clipLabel: 'Portapapeles en vivo', clipPlaceholder: 'Pega un enlace o texto...', clipSend: 'Enviar a iPhone',
        clipEmpty: 'Portapapeles vacío.', copy: 'Copiar', copied: 'Copiado',
        pinTitle: 'PIN de sesión', pinSub: 'Introduce el código de 6 dígitos de tu iPhone.', pinBtn: 'Conectar', pinErr: 'PIN incorrecto.'
      },
      fr: {
        sub: 'Pont Wi-Fi local', connected: 'Connecté', reconnecting: 'Reconnexion...',
        dropTitle: 'Envoyer vers l’iPhone', dropHint: 'Glissez des photos ou documents sur l’écran ou cliquez',
        filesLabel: 'Fichiers partagés', items: 'éléments', filesEmpty: 'Aucun fichier partagé.', download: 'Télécharger', downloadZip: 'Tout télécharger (ZIP)',
        clipLabel: 'Presse-papiers', clipPlaceholder: 'Collez un lien ou du texte...', clipSend: 'Envoyer vers l’iPhone',
        clipEmpty: 'Presse-papiers vide.', copy: 'Copier', copied: 'Copié',
        pinTitle: 'Code PIN', pinSub: 'Saisissez le code à 6 chiffres affiché sur l’iPhone.', pinBtn: 'Connecter', pinErr: 'PIN incorrect.'
      },
      it: {
        sub: 'Ponte Wi-Fi locale', connected: 'Connesso', reconnecting: 'Riconnessione...',
        dropTitle: 'Invia a iPhone', dropHint: 'Trascina foto o documenti sullo schermo o clicca',
        filesLabel: 'File condivisi', items: 'elementi', filesEmpty: 'Nessun file condiviso.', download: 'Scarica', downloadZip: 'Scarica tutto (ZIP)',
        clipLabel: 'Appunti in diretta', clipPlaceholder: 'Incolla un link o testo...', clipSend: 'Invia a iPhone',
        clipEmpty: 'Appunti vuoti.', copy: 'Copia', copied: 'Copiato',
        pinTitle: 'PIN di sessione', pinSub: 'Inserisci il codice a 6 cifre mostrato su iPhone.', pinBtn: 'Connetti', pinErr: 'PIN errato.'
      },
      pt: {
        sub: 'Ponte Wi-Fi local', connected: 'Conectado', reconnecting: 'Reconectando...',
        dropTitle: 'Enviar para iPhone', dropHint: 'Arraste fotos ou documentos para a tela ou clique',
        filesLabel: 'Arquivos compartilhados', items: 'itens', filesEmpty: 'Nenhum arquivo ainda.', download: 'Baixar', downloadZip: 'Baixar tudo (ZIP)',
        clipLabel: 'Área de transferência', clipPlaceholder: 'Cole um link ou texto...', clipSend: 'Enviar para iPhone',
        clipEmpty: 'Área de transferência vazia.', copy: 'Copiar', copied: 'Copiado',
        pinTitle: 'PIN da sessão', pinSub: 'Digite o código de 6 dígitos do seu iPhone.', pinBtn: 'Conectar', pinErr: 'PIN incorreto.'
      },
      ru: {
        sub: 'Локальный Wi-Fi мост', connected: 'Подключено', reconnecting: 'Переподключение...',
        dropTitle: 'Отправить на iPhone', dropHint: 'Перетащите фото или документы на экран или нажмите',
        filesLabel: 'Общие файлы', items: 'шт.', filesEmpty: 'Пока нет файлов.', download: 'Скачать', downloadZip: 'Скачать всё (ZIP)',
        clipLabel: 'Живой буфер', clipPlaceholder: 'Вставьте ссылку или текст...', clipSend: 'Отправить на iPhone',
        clipEmpty: 'Буфер пуст.', copy: 'Копировать', copied: 'Скопировано',
        pinTitle: 'PIN-код сессии', pinSub: 'Введите 6-значный код с экрана iPhone.', pinBtn: 'Подключить', pinErr: 'Неверный PIN.'
      },
      ar: {
        sub: 'جسر Wi-Fi محلي', connected: 'متصل', reconnecting: 'جارٍ إعادة الاتصال...',
        dropTitle: 'إرسال إلى iPhone', dropHint: 'اسحب الصور أو المستندات إلى الشاشة أو انقر',
        filesLabel: 'الملفات المشتركة', items: 'ملف', filesEmpty: 'لا توجد ملفات بعد.', download: 'تنزيل', downloadZip: 'تنزيل الكل (ZIP)',
        clipLabel: 'الحافظة المباشرة', clipPlaceholder: 'الصق رابطاً أو نصاً...', clipSend: 'إرسال إلى iPhone',
        clipEmpty: 'الحافظة فارغة.', copy: 'نسخ', copied: 'تم النسخ',
        pinTitle: 'رمز PIN للجلسة', pinSub: 'أدخل الرمز المكون من 6 أرقام على شاشة iPhone.', pinBtn: 'اتصال', pinErr: 'رمز PIN غير صحيح.'
      }
    };

    let currentLang = '$safeLang';
    let currentDevice = '$safeDevice';
    let lastFiles = [];
    let lastClipboard = [];
    let wsOpen = false;
    let pollTimer = null;
    let camLive = false;
    let videoWs = null;
    let lastBlobUrl = null;
    let deferredPwaPrompt = null;

    window.addEventListener('beforeinstallprompt', (e) => {
      e.preventDefault();
      deferredPwaPrompt = e;
    });

    document.getElementById('pwaInstallBtn').addEventListener('click', async () => {
      const tip = document.getElementById('pwaTip');
      if (deferredPwaPrompt) {
        deferredPwaPrompt.prompt();
        await deferredPwaPrompt.userChoice;
        deferredPwaPrompt = null;
        tip.style.display = 'none';
        return;
      }
      const isTr = currentLang === 'tr';
      tip.innerHTML = isTr
        ? '<b>Windows Masaüstüne Uygulama Olarak Ekle:</b> Tarayıcının sağ üstündeki <b>⋮</b> menüsüne tıklayın → <b>Yayınla, kaydet ve paylaş</b> → <b>Sayfayı uygulama olarak yükle</b> (veya <b>Kısayol oluştur</b>) seçeneğine tıklayın. Artık Portline masaüstünüzden tek tıkla uygulama gibi açılır.'
        : '<b>Install Portline as a Desktop App:</b> Open the browser menu (<b>⋮</b>) → <b>Cast, save, and share</b> → <b>Install page as app</b> (or <b>Create shortcut</b>). Portline will open directly from your Windows desktop like a native app.';
      tip.style.display = tip.style.display === 'block' ? 'none' : 'block';
    });

    function startPcVideo() {
      stopPcVideo();
      const proto = location.protocol === 'https:' ? 'wss' : 'ws';
      const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
      const img = document.getElementById('camImg');
      videoWs = new WebSocket(proto + '://' + location.host + '/ws/video' + q);
      videoWs.binaryType = 'arraybuffer';
      videoWs.onmessage = (ev) => {
        const blob = new Blob([ev.data], { type: 'image/jpeg' });
        const url = URL.createObjectURL(blob);
        const prev = lastBlobUrl;
        lastBlobUrl = url;
        img.onload = () => {
          if (prev) URL.revokeObjectURL(prev);
        };
        img.src = url;
      };
      videoWs.onclose = () => {
        if (camLive) {
          setTimeout(() => { if (camLive) startPcVideo(); }, 1500);
        }
      };
    }

    function stopPcVideo() {
      if (videoWs) { try { videoWs.close(); } catch (_) {} videoWs = null; }
      if (lastBlobUrl) { URL.revokeObjectURL(lastBlobUrl); lastBlobUrl = null; }
      const img = document.getElementById('camImg');
      if (img) img.removeAttribute('src');
    }

    function updateCameraUi(isLive) {
      const vp = document.getElementById('camViewport');
      const flipBtn = document.getElementById('camFlipBtn');
      const rotBtn = document.getElementById('camRotateBtn');
      const flashBtn = document.getElementById('camFlashBtn');
      const snapBtn = document.getElementById('camSnapBtn');
      const stopPhoneBtn = document.getElementById('camStopPhoneBtn');
      const fsBtn = document.getElementById('camFsBtn');
      const wasLive = camLive;
      camLive = !!isLive;

      const showStyle = camLive ? 'inline-flex' : 'none';
      [flipBtn, rotBtn, flashBtn, snapBtn, stopPhoneBtn, fsBtn].forEach((b) => {
        if (b) b.style.display = showStyle;
      });

      if (camLive) {
        vp.classList.add('active');
        if (!wasLive || !videoWs) {
          startPcVideo();
        }
      } else {
        vp.classList.remove('active');
        if (wasLive) {
          stopPcVideo();
        }
      }

      const isTr = currentLang === 'tr';
      document.getElementById('camLabel').textContent = isTr ? 'Canlı HD Kamera' : 'Live HD Camera';
      flipBtn.textContent = isTr ? 'Çevir' : 'Flip';
      if (rotBtn) rotBtn.textContent = isTr ? 'Döndür' : 'Rotate';
      flashBtn.textContent = isTr ? 'Flaş' : 'Flash';
      snapBtn.textContent = isTr ? 'HD Fotoğraf Çek' : 'Capture HD Photo';
      if (stopPhoneBtn) stopPhoneBtn.textContent = isTr ? 'iPhone Kamerasını Durdur' : 'Stop iPhone Camera';
      fsBtn.textContent = isTr ? 'Tam Ekran' : 'Fullscreen';
      const pcBtn = document.getElementById('pcShareCamBtn');
      if (pcBtn) {
        pcBtn.textContent = pcCamSharing
          ? (isTr ? 'PC Kamerasını Durdur' : 'Stop PC Camera')
          : (isTr ? "PC Kamerasını iPhone'a Paylaş" : 'Share PC Camera to iPhone');
      }
      const pwaBtn = document.getElementById('pwaInstallBtn');
      if (pwaBtn) {
        pwaBtn.textContent = isTr ? 'Masaüstüne Ekle' : 'Install App';
      }
    }

    let pcCamSharing = false;
    let pcCamStream = null;
    let pcCamWs = null;
    let pcCamTimer = null;

    async function startSharePcCamera() {
      const help = document.getElementById('pcCamHelp');
      help.style.display = 'none';
      if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
        const isTr = currentLang === 'tr';
        const origin = location.origin;
        help.innerHTML = isTr
          ? 'Chrome/Edge güvenlik gereği <code>http://</code> adresinde PC kamerasını engeller. 1 kez açmak için yeni sekmede <code>chrome://flags/#unsafely-treat-insecure-origin-as-secure</code> açın, kutuya <code>' + origin + '</code> yazıp <b>Enabled → Relaunch</b> yapın.'
          : 'Chrome/Edge blocks PC webcam on <code>http://</code>. To allow once: open <code>chrome://flags/#unsafely-treat-insecure-origin-as-secure</code>, add <code>' + origin + '</code>, set <b>Enabled → Relaunch</b>.';
        help.style.display = 'block';
        return;
      }
      try {
        try {
          pcCamStream = await navigator.mediaDevices.getUserMedia({
            video: { width: { ideal: 1280 }, height: { ideal: 720 } },
            audio: false
          });
        } catch (_) {
          // Fallback to default webcam constraints if 720p is rejected
          pcCamStream = await navigator.mediaDevices.getUserMedia({
            video: true,
            audio: false
          });
        }
        const video = document.getElementById('pcCamVideo');
        video.srcObject = pcCamStream;
        document.getElementById('pcCamViewport').classList.add('active');

        const proto = location.protocol === 'https:' ? 'wss' : 'ws';
        const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
        pcCamWs = new WebSocket(proto + '://' + location.host + '/ws/pc-video' + q);

        const canvas = document.createElement('canvas');
        const ctx = canvas.getContext('2d');
        pcCamSharing = true;
        updateCameraUi(camLive);

        pcCamTimer = setInterval(() => {
          if (!pcCamSharing || !pcCamWs || pcCamWs.readyState !== 1) return;
          if (!video.videoWidth || !video.videoHeight) return;
          canvas.width = Math.min(video.videoWidth, 960);
          canvas.height = Math.round((canvas.width / video.videoWidth) * video.videoHeight);
          ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
          canvas.toBlob((blob) => {
            if (blob && pcCamWs && pcCamWs.readyState === 1) {
              pcCamWs.send(blob);
            }
          }, 'image/jpeg', 0.78);
        }, 80);
      } catch (err) {
        const isTr = currentLang === 'tr';
        const raw = (err && err.message) ? err.message : 'Camera access denied';
        help.textContent = raw + (isTr
          ? ' — Windows’ta başka bir uygulama web kameranızı kullanıyor olabilir veya PC kameranız kapalı/bağlı değil.'
          : ' — Another app may be using your webcam or no webcam is connected.');
        help.style.display = 'block';
        stopSharePcCamera();
      }
    }

    function stopSharePcCamera() {
      pcCamSharing = false;
      if (pcCamTimer) { clearInterval(pcCamTimer); pcCamTimer = null; }
      if (pcCamWs) { try { pcCamWs.close(); } catch (_) {} pcCamWs = null; }
      if (pcCamStream) {
        pcCamStream.getTracks().forEach((tr) => tr.stop());
        pcCamStream = null;
      }
      const video = document.getElementById('pcCamVideo');
      if (video) video.srcObject = null;
      document.getElementById('pcCamViewport').classList.remove('active');
      updateCameraUi(camLive);
    }

    document.getElementById('pcShareCamBtn').addEventListener('click', () => {
      if (pcCamSharing) stopSharePcCamera();
      else startSharePcCamera();
    });

    async function sendCamControl(action) {
      await fetch('/api/camera/control', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ...headers() },
        body: JSON.stringify({ action })
      });
    }

    let camRotateAngle = 0;
    document.getElementById('camRotateBtn').addEventListener('click', () => {
      camRotateAngle = (camRotateAngle + 90) % 360;
      const img = document.getElementById('camImg');
      if (img) img.style.transform = 'rotate(' + camRotateAngle + 'deg)';
    });
    document.getElementById('camFlipBtn').addEventListener('click', () => sendCamControl('flip'));
    document.getElementById('camFlashBtn').addEventListener('click', () => sendCamControl('flash'));
    document.getElementById('camSnapBtn').addEventListener('click', () => sendCamControl('snap'));
    document.getElementById('camStopPhoneBtn').addEventListener('click', () => sendCamControl('stop'));
    document.getElementById('camFsBtn').addEventListener('click', () => {
      const vp = document.getElementById('camViewport');
      if (vp && vp.requestFullscreen) vp.requestFullscreen();
    });

    function t(key) {
      return (I18N[currentLang] || I18N.en)[key];
    }

    function applyLanguage(lang, devName) {
      if (lang && I18N[lang]) currentLang = lang;
      if (devName) currentDevice = devName;
      document.documentElement.lang = currentLang;
      document.documentElement.dir = currentLang === 'ar' ? 'rtl' : 'ltr';
      document.title = 'Portline — ' + currentDevice;
      document.getElementById('brandSub').textContent = currentDevice + ' • ' + t('sub');
      document.getElementById('phoneDeviceTag').textContent = currentDevice;
      document.getElementById('statusText').textContent = wsOpen ? t('connected') : t('reconnecting');
      document.getElementById('dropTitle').textContent = t('dropTitle');
      document.getElementById('dropHint').textContent = t('dropHint');
      document.getElementById('filesLabel').textContent = t('filesLabel');
      document.getElementById('clipLabel').textContent = t('clipLabel');
      document.getElementById('clipInput').placeholder = t('clipPlaceholder');
      document.getElementById('clipSendBtn').textContent = t('clipSend');
      document.getElementById('pinTitle').textContent = t('pinTitle');
      document.getElementById('pinSub').textContent = t('pinSub');
      document.getElementById('pinSubmit').textContent = t('pinBtn');
      renderFiles(lastFiles);
      renderClipboard(lastClipboard);
    }

    function updateClock() {
      const d = new Date();
      const hh = String(d.getHours()).padStart(2, '0');
      const mm = String(d.getMinutes()).padStart(2, '0');
      const el = document.getElementById('iosClock');
      if (el) el.textContent = hh + ':' + mm;
    }
    updateClock();
    setInterval(updateClock, 15000);

    let sessionPin = '';
    const pinRequired = ${pinRequired ? 'true' : 'false'};

    function headers() {
      return sessionPin ? { 'X-Portline-Pin': sessionPin } : {};
    }

    async function unlock() {
      const val = document.getElementById('pinInput').value.trim();
      const err = document.getElementById('pinError');
      err.textContent = '';
      const res = await fetch('/api/auth', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pin: val })
      });
      if (res.ok) {
        sessionPin = val;
        document.getElementById('pinOverlay').style.display = 'none';
        initLive();
      } else {
        err.textContent = t('pinErr');
      }
    }

    document.getElementById('pinSubmit').addEventListener('click', unlock);
    document.getElementById('pinInput').addEventListener('keydown', (e) => {
      if (e.key === 'Enter') unlock();
    });

    function escapeHtml(str) {
      return str.replace(/[&<>"']/g, (m) => ({
        '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
      }[m]));
    }

    function openLightbox(file) {
      const lb = document.getElementById('lightbox');
      const title = document.getElementById('lightboxTitle');
      const body = document.getElementById('lightboxBody');
      const dl = document.getElementById('lightboxDownload');
      const qPin = sessionPin ? '&pin=' + encodeURIComponent(sessionPin) : '';
      const qDl = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
      const inlineUrl = '/api/files/' + encodeURIComponent(file.id) + '?inline=1' + qPin;
      const dlUrl = '/api/files/' + encodeURIComponent(file.id) + qDl;
      title.textContent = file.name + ' (' + file.formattedSize + ')';
      dl.href = dlUrl;
      dl.textContent = t('download');
      if ((file.mimeType || '').startsWith('video/')) {
        body.innerHTML = '<video src="' + inlineUrl + '" controls autoplay playsinline></video>';
      } else {
        body.innerHTML = '<img src="' + inlineUrl + '" alt="' + escapeHtml(file.name) + '" />';
      }
      lb.classList.add('open');
    }

    function closeLightbox() {
      const lb = document.getElementById('lightbox');
      const body = document.getElementById('lightboxBody');
      lb.classList.remove('open');
      body.innerHTML = '';
    }

    document.getElementById('lightboxClose').addEventListener('click', closeLightbox);
    document.getElementById('lightbox').addEventListener('click', (e) => {
      if (e.target.id === 'lightbox') closeLightbox();
    });
    document.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') closeLightbox();
    });

    function renderFiles(files) {
      lastFiles = files || [];
      const list = document.getElementById('fileList');
      const zipBtn = document.getElementById('zipAllBtn');
      const clearBtn = document.getElementById('clearFilesBtn');
      const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
      const qInline = sessionPin ? '?inline=1&pin=' + encodeURIComponent(sessionPin) : '?inline=1';
      const isTr = currentLang === 'tr';
      document.getElementById('fileCount').textContent = lastFiles.length + ' ' + t('items');
      if (zipBtn) {
        zipBtn.textContent = t('downloadZip');
        zipBtn.href = '/api/files/zip' + q;
        zipBtn.style.display = lastFiles.length >= 2 ? 'inline-flex' : 'none';
      }
      if (clearBtn) {
        clearBtn.textContent = isTr ? 'Tümünü Temizle' : 'Clear All';
        clearBtn.style.display = lastFiles.length >= 1 ? 'inline-flex' : 'none';
      }
      if (!lastFiles.length) {
        list.innerHTML = '<div class="empty">' + escapeHtml(t('filesEmpty')) + '</div>';
        return;
      }
      list.innerHTML = lastFiles.map((f, idx) => {
        const dir = f.direction === 'incoming' ? 'PC → iPhone' : 'iPhone → PC';
        const mime = f.mimeType || '';
        const isImg = mime.startsWith('image/');
        const isVid = mime.startsWith('video/');
        let leading;
        if (isImg) {
          leading = '<div class="file-thumb-wrap" data-preview="' + idx + '">'
            + '<img class="file-thumb" loading="lazy" src="/api/files/' + encodeURIComponent(f.id) + qInline + '" alt="" />'
            + '</div>';
        } else if (isVid) {
          leading = '<div class="video-thumb-badge" data-preview="' + idx + '" title="Play">'
            + '<svg width="18" height="18" viewBox="0 0 24 24" fill="currentColor"><polygon points="6,4 20,12 6,20"/></svg>'
            + '</div>';
        } else {
          leading = '<div class="ext-badge">' + escapeHtml(f.extension) + '</div>';
        }
        const previewBtn = (isImg || isVid)
          ? '<button class="btn" type="button" data-preview="' + idx + '">' + (isTr ? 'Önizle' : 'Preview') + '</button>'
          : '';
        return '<div class="file-row">'
          + '<div class="file-left">'
          + leading
          + '<div class="file-meta">'
          + '<div class="file-name" title="' + escapeHtml(f.name) + '">' + escapeHtml(f.name) + '</div>'
          + '<div class="file-sub">' + escapeHtml(f.formattedSize) + ' • ' + dir + '</div>'
          + '</div></div>'
          + '<div class="file-actions">'
          + previewBtn
          + '<a class="btn" href="/api/files/' + encodeURIComponent(f.id) + q + '" download>' + escapeHtml(t('download')) + '</a>'
          + '<button class="btn btn-icon-del" type="button" data-del="' + encodeURIComponent(f.id) + '" title="' + (isTr ? 'Sil' : 'Remove') + '">✕</button>'
          + '</div></div>';
      }).join('');
      list.querySelectorAll('[data-preview]').forEach((el) => {
        el.addEventListener('click', () => {
          const item = lastFiles[Number(el.dataset.preview)];
          if (item) openLightbox(item);
        });
      });
      list.querySelectorAll('[data-del]').forEach((btn) => {
        btn.addEventListener('click', async () => {
          const id = decodeURIComponent(btn.dataset.del);
          await fetch('/api/files/' + encodeURIComponent(id), {
            method: 'DELETE',
            headers: headers()
          });
          await refreshAll();
        });
      });
    }

    document.getElementById('clearFilesBtn').addEventListener('click', async () => {
      await fetch('/api/files', { method: 'DELETE', headers: headers() });
      await refreshAll();
    });

    function renderClipboard(items) {
      lastClipboard = items || [];
      const list = document.getElementById('clipList');
      if (!lastClipboard.length) {
        list.innerHTML = '<div class="empty">' + escapeHtml(t('clipEmpty')) + '</div>';
        return;
      }
      list.innerHTML = lastClipboard.map((c) => {
        const src = c.source === 'browser' ? 'PC' : 'iPhone';
        return '<div class="clip-item">'
          + '<div class="clip-text">' + escapeHtml(c.text) + '</div>'
          + '<div class="clip-footer">'
          + '<span>' + src + '</span>'
          + '<button class="btn" style="padding:4px 10px;font-size:12px;" data-copy="' + encodeURIComponent(c.text) + '">' + escapeHtml(t('copy')) + '</button>'
          + '</div></div>';
      }).join('');
      list.querySelectorAll('[data-copy]').forEach((btn) => {
        btn.addEventListener('click', async () => {
          await navigator.clipboard.writeText(decodeURIComponent(btn.dataset.copy));
          btn.textContent = t('copied');
          setTimeout(() => btn.textContent = t('copy'), 1400);
        });
      });
    }

    async function refreshAll() {
      const [infoRes, fRes, cRes] = await Promise.all([
        fetch('/api/info'),
        fetch('/api/files', { headers: headers() }),
        fetch('/api/clipboard', { headers: headers() })
      ]);
      if (infoRes.ok) {
        const info = await infoRes.json();
        if (info.lang !== currentLang || info.deviceName !== currentDevice) {
          applyLanguage(info.lang, info.deviceName);
        }
        updateCameraUi(info.cameraLive);
      }
      if (fRes.ok) renderFiles(await fRes.json());
      if (cRes.ok) renderClipboard(await cRes.json());
    }

    function formatSpeed(bps) {
      if (bps >= 1024 * 1024) return (bps / (1024 * 1024)).toFixed(1) + ' MB/s';
      if (bps >= 1024) return Math.round(bps / 1024) + ' KB/s';
      return Math.round(bps) + ' B/s';
    }

    function formatEta(totalSec) {
      const s = Math.max(0, Math.ceil(totalSec));
      const h = Math.floor(s / 3600);
      const m = Math.floor((s % 3600) / 60);
      const sec = s % 60;
      const isTr = currentLang === 'tr';
      if (h > 0) {
        return isTr
          ? (h + ' sa ' + m + ' dk ' + sec + ' sn')
          : (h + 'h ' + m + 'm ' + sec + 's');
      }
      if (m > 0) {
        return isTr
          ? (m + ' dk ' + sec + ' sn')
          : (m + 'm ' + sec + 's');
      }
      return isTr ? (sec + ' sn') : (sec + 's');
    }

    let currentUploadXhr = null;
    let uploadCancelled = false;

    document.getElementById('cancelUploadBtn').addEventListener('click', (e) => {
      e.stopPropagation();
      uploadCancelled = true;
      if (currentUploadXhr) {
        try { currentUploadXhr.abort(); } catch (_) {}
      }
    });

    function uploadFile(file) {
      return new Promise((resolve, reject) => {
        const xhr = new XMLHttpRequest();
        currentUploadXhr = xhr;
        const wrap = document.getElementById('progressWrap');
        const fill = document.getElementById('progressFill');
        const text = document.getElementById('progressText');
        const cancelBtn = document.getElementById('cancelUploadBtn');
        const startedAt = performance.now();
        wrap.style.display = 'block';
        cancelBtn.style.display = 'inline-flex';
        cancelBtn.textContent = currentLang === 'tr' ? 'İptal Et' : 'Cancel';
        text.style.color = '';
        xhr.open('POST', '/api/upload');
        xhr.setRequestHeader('Content-Type', 'application/octet-stream');
        xhr.setRequestHeader('X-File-Name', encodeURIComponent(file.name));
        if (sessionPin) xhr.setRequestHeader('X-Portline-Pin', sessionPin);
        xhr.upload.onprogress = (e) => {
          // Server-authoritative WebSocket metrics keep the top card, phone screen,
          // and iPhone frame 100% identical; only show initial 0% before first server tick.
          if (e.lengthComputable && !serverProgressSynced) {
            const pct = Math.round((e.loaded / e.total) * 100);
            fill.style.width = pct + '%';
            text.textContent = pct + '%';
          }
        };
        xhr.onload = () => {
          currentUploadXhr = null;
          if (xhr.status >= 200 && xhr.status < 300) {
            resolve();
          } else {
            let msg = 'HTTP ' + xhr.status;
            try {
              const j = JSON.parse(xhr.responseText);
              if (j && j.error) msg = j.error;
            } catch (_) {}
            reject(new Error(msg));
          }
        };
        xhr.onabort = () => {
          currentUploadXhr = null;
          reject(new Error('ABORTED'));
        };
        xhr.onerror = () => {
          currentUploadXhr = null;
          reject(new Error('Network error'));
        };
        xhr.send(file);
      });
    }

    async function handleFiles(fileList) {
      if (!fileList || !fileList.length) return;
      const wrap = document.getElementById('progressWrap');
      const fill = document.getElementById('progressFill');
      const text = document.getElementById('progressText');
      const cancelBtn = document.getElementById('cancelUploadBtn');
      uploadCancelled = false;
      try {
        for (const file of fileList) {
          if (uploadCancelled) break;
          await uploadFile(file);
        }
        await refreshAll();
        cancelBtn.style.display = 'none';
        setTimeout(() => {
          wrap.style.display = 'none';
          fill.style.width = '0%';
        }, 600);
      } catch (err) {
        cancelBtn.style.display = 'none';
        if (err && err.message === 'ABORTED') {
          text.style.color = '#636366';
          text.textContent = currentLang === 'tr' ? 'Aktarım iptal edildi' : 'Upload cancelled';
          setTimeout(() => {
            wrap.style.display = 'none';
            fill.style.width = '0%';
          }, 1200);
        } else {
          text.style.color = '#FF3B30';
          text.textContent = 'Error: ' + (err && err.message ? err.message : 'Upload failed');
        }
      } finally {
        currentUploadXhr = null;
        const input = document.getElementById('fileInput');
        if (input) input.value = '';
      }
    }

    const dropzone = document.getElementById('dropzone');
    const frame = document.getElementById('iphoneFrame');
    const fileInput = document.getElementById('fileInput');
    dropzone.addEventListener('click', () => fileInput.click());
    fileInput.addEventListener('change', (e) => handleFiles(e.target.files));
    dropzone.addEventListener('dragover', (e) => {
      e.preventDefault();
      dropzone.classList.add('dragover');
      frame.classList.add('dragover');
    });
    dropzone.addEventListener('dragleave', () => {
      dropzone.classList.remove('dragover');
      frame.classList.remove('dragover');
    });
    dropzone.addEventListener('drop', (e) => {
      e.preventDefault();
      dropzone.classList.remove('dragover');
      frame.classList.remove('dragover');
      handleFiles(e.dataTransfer.files);
    });

    document.getElementById('clipSendBtn').addEventListener('click', async () => {
      const input = document.getElementById('clipInput');
      const text = input.value.trim();
      if (!text) return;
      const res = await fetch('/api/clipboard', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', ...headers() },
        body: JSON.stringify({ text })
      });
      if (res.ok) {
        input.value = '';
        await refreshAll();
      }
    });

    let serverProgressSynced = false;

    function updateLiveTransferCard(tr) {
      const card = document.getElementById('liveTransferCard');
      if (!card) return;
      if (!tr) {
        serverProgressSynced = false;
        card.style.display = 'none';
        return;
      }
      const isTr = currentLang === 'tr';
      const dir = tr.direction === 'incoming' ? 'PC → iPhone' : 'iPhone → PC';
      document.getElementById('liveTransferDir').textContent =
        dir + ' • ' + (tr.isPreparing
          ? (isTr ? 'Hazırlanıyor' : 'Preparing')
          : (isTr ? 'Canlı Aktarım' : 'Live Transfer'));
      document.getElementById('liveTransferName').textContent = tr.fileName || '';
      const pct = tr.percent || 0;
      document.getElementById('liveTransferFill').style.width = pct + '%';
      let metricText = '';
      if (tr.isPreparing) {
        metricText = (tr.bytesTransferred || 0) + ' / ' + (tr.totalBytes || 0);
      } else {
        const eta = (tr.etaSeconds && tr.etaSeconds > 0)
          ? ' • ' + formatEta(tr.etaSeconds)
          : '';
        metricText = pct + '% • ' + formatSpeed(tr.bytesPerSecond || 0) + eta;
      }
      document.getElementById('liveTransferMetric').textContent = metricText;
      card.style.display = 'block';

      // Mirror the exact same server-authoritative metrics inside the iPhone frame
      if (tr.direction === 'incoming' && currentUploadXhr) {
        serverProgressSynced = true;
        const fill = document.getElementById('progressFill');
        const text = document.getElementById('progressText');
        if (fill) fill.style.width = pct + '%';
        if (text) text.textContent = metricText;
      }
    }

    function connectWs() {
      const proto = location.protocol === 'https:' ? 'wss' : 'ws';
      const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
      const led = document.getElementById('statusLed');
      const st = document.getElementById('statusText');
      let ws;
      try {
        ws = new WebSocket(proto + '://' + location.host + '/ws' + q);
      } catch (_) {
        setTimeout(connectWs, 2000);
        return;
      }
      ws.onopen = () => {
        wsOpen = true;
        led.classList.remove('offline');
        st.textContent = t('connected');
        try {
          const savedPcName = localStorage.getItem('portlinePcName');
          let detected = 'Windows PC';
          const ua = navigator.userAgent || '';
          if (/Macintosh|Mac OS/i.test(ua)) detected = 'Mac';
          else if (/Linux/i.test(ua)) detected = 'Linux PC';
          else if (/Windows NT 10/i.test(ua)) detected = 'Windows PC';
          ws.send(JSON.stringify({
            action: 'clientHello',
            name: savedPcName || detected,
            custom: !!savedPcName
          }));
        } catch (_) {}
        refreshAll();
      };
      ws.onclose = () => {
        wsOpen = false;
        led.classList.add('offline');
        st.textContent = t('reconnecting');
        setTimeout(connectWs, 2000);
      };
      ws.onerror = () => {
        try { ws.close(); } catch (_) {}
      };
      ws.onmessage = (ev) => {
        try {
          const msg = JSON.parse(ev.data);
          if (msg.action === 'stopPcCamera') {
            stopSharePcCamera();
            return;
          }
          if ('activeTransfer' in msg) {
            updateLiveTransferCard(msg.activeTransfer);
          }
          if (msg.lang || msg.deviceName) applyLanguage(msg.lang, msg.deviceName);
          if (typeof msg.cameraLive === 'boolean') {
            updateCameraUi(msg.cameraLive);
          }
          if (msg.files) renderFiles(msg.files);
          if (msg.clipboard) renderClipboard(msg.clipboard);
        } catch (_) {}
      };
    }

    function initLive() {
      applyLanguage(currentLang, currentDevice);
      refreshAll();
      connectWs();
      if (!pollTimer) {
        pollTimer = setInterval(() => {
          refreshAll().catch(() => {});
        }, 2500);
      }
      document.addEventListener('visibilitychange', () => {
        if (!document.hidden) refreshAll().catch(() => {});
      });
    }

    applyLanguage(currentLang, currentDevice);
    if (!pinRequired) {
      initLive();
    }
  </script>
</body>
</html>''';
}

String _escapeHtml(String value) {
  return value
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;')
      .replaceAll("'", '&#39;');
}
