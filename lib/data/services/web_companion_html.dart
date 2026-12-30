/// Embedded Swiss-utility HTML/CSS/JS companion interface served directly to
/// Windows / Mac / Linux browsers over local Wi-Fi — featuring a tactile iPhone
/// hardware dropzone so PC users drop files straight onto the iPhone screen.
String buildWebCompanionHtml({
  required String deviceName,
  required bool pinRequired,
}) {
  final safeDevice = _escapeHtml(deviceName);
  return '''<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Portline — $safeDevice</title>
  <style>
    :root {
      --bg: #F5F4F0;
      --surface: #FFFFFF;
      --surface-alt: #ECEAE3;
      --border: #E2DFD7;
      --ink: #171614;
      --ink-muted: #6B6963;
      --accent: #D94E28;
      --accent-soft: #FBECE7;
      --accent-hover: #BF4220;
      --green: #1F7A4D;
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
      max-width: 1000px;
      margin: 0 auto;
      padding: 28px 20px 64px;
    }
    header {
      display: flex;
      justify-content: space-between;
      align-items: center;
      padding-bottom: 18px;
      border-bottom: 1px solid var(--border);
      margin-bottom: 26px;
      gap: 16px;
      flex-wrap: wrap;
    }
    .brand { display: flex; align-items: center; gap: 12px; }
    .brand-mark {
      width: 34px; height: 34px; border-radius: 8px;
      background: var(--ink); color: #FFFFFF;
      display: grid; place-items: center;
      font-weight: 700; font-size: 16px;
    }
    .brand-title { font-size: 18px; font-weight: 600; letter-spacing: -0.02em; }
    .brand-sub { font-size: 12px; color: var(--ink-muted); }
    .status-pill {
      display: inline-flex; align-items: center; gap: 8px;
      background: var(--surface); border: 1px solid var(--border);
      border-radius: 999px; padding: 6px 14px; font-size: 13px; font-weight: 500;
    }
    .led { width: 8px; height: 8px; border-radius: 50%; background: var(--green); }
    .led.offline { background: #B84A39; }
    .grid {
      display: grid;
      grid-template-columns: 300px 1fr;
      gap: 22px;
      align-items: start;
    }
    @media (max-width: 820px) {
      .grid { grid-template-columns: 1fr; }
    }
    /* Tactile iPhone Hardware Frame */
    .iphone-stage {
      display: flex;
      flex-direction: column;
      align-items: center;
    }
    .iphone-frame {
      width: 268px;
      background: #1B1A18;
      border-radius: 42px;
      padding: 12px;
      border: 2px solid #35332E;
      position: relative;
      transition: transform 0.16s ease, border-color 0.16s ease;
    }
    .iphone-frame.dragover {
      transform: scale(1.02);
      border-color: var(--accent);
    }
    .iphone-screen {
      background: var(--surface);
      border-radius: 32px;
      min-height: 410px;
      padding: 14px 18px 20px;
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      cursor: pointer;
      position: relative;
      overflow: hidden;
      border: 1px solid var(--border);
    }
    .iphone-screen.dragover {
      background: #FBF6F4;
      border-color: var(--accent);
    }
    .dynamic-island {
      width: 82px;
      height: 22px;
      background: #141413;
      border-radius: 999px;
      margin-bottom: 24px;
      display: flex;
      align-items: center;
      justify-content: flex-end;
      padding-right: 8px;
    }
    .island-led {
      width: 6px;
      height: 6px;
      border-radius: 50%;
      background: var(--green);
    }
    .phone-device-tag {
      font-family: var(--mono);
      font-size: 11px;
      color: var(--ink-muted);
      margin-bottom: 26px;
    }
    .attach-circle {
      width: 64px;
      height: 64px;
      border-radius: 50%;
      background: var(--accent-soft);
      border: 1px solid rgba(217, 78, 40, 0.25);
      display: grid;
      place-items: center;
      margin-bottom: 16px;
      color: var(--accent);
    }
    .phone-drop-title {
      font-size: 15px;
      font-weight: 600;
      letter-spacing: -0.01em;
      margin-bottom: 6px;
    }
    .phone-drop-hint {
      font-size: 12.5px;
      color: var(--ink-muted);
      max-width: 190px;
    }
    .home-indicator {
      width: 96px;
      height: 4px;
      background: #D5D2C9;
      border-radius: 999px;
      margin-top: auto;
      padding-top: 0;
    }
    .progress-wrap {
      display: none;
      width: 100%;
      margin-top: 18px;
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
      position: fixed; inset: 0; background: rgba(245, 244, 240, 0.96);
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
    .pin-error { color: var(--accent); font-size: 12px; min-height: 18px; margin-bottom: 8px; }
  </style>
</head>
<body>
  <div id="pinOverlay" class="pin-overlay">
    <div class="pin-box">
      <div class="brand-title" style="margin-bottom:6px;">Oturum PIN Kodu</div>
      <div class="brand-sub">Devam etmek için iPhone ekranındaki 6 haneli kodu girin.</div>
      <input id="pinInput" class="pin-input" maxlength="6" inputmode="numeric" placeholder="000000" />
      <div id="pinError" class="pin-error"></div>
      <button id="pinSubmit" class="btn btn-primary" style="width:100%;justify-content:center;padding:10px;">Bağlan</button>
    </div>
  </div>

  <div class="shell">
    <header>
      <div class="brand">
        <div class="brand-mark">P</div>
        <div>
          <div class="brand-title">Portline</div>
          <div class="brand-sub">$safeDevice • Yerel Wi-Fi Köprüsü</div>
        </div>
      </div>
      <div class="status-pill">
        <span id="statusLed" class="led"></span>
        <span id="statusText">Yerel ağa bağlı</span>
      </div>
    </header>

    <div class="grid">
      <!-- Left: Tactile iPhone Screen Dropzone -->
      <div class="iphone-stage">
        <div id="iphoneFrame" class="iphone-frame">
          <div id="dropzone" class="iphone-screen">
            <input id="fileInput" type="file" multiple hidden />
            <div class="dynamic-island"><span class="island-led"></span></div>
            <div class="phone-device-tag">$safeDevice</div>

            <div class="attach-circle">
              <svg width="26" height="26" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                <path d="M21.44 11.05l-9.19 9.19a6 6 0 0 1-8.49-8.49l9.19-9.19a4 4 0 0 1 5.66 5.66l-9.2 9.19a2 2 0 0 1-2.83-2.83l8.49-8.48"/>
              </svg>
            </div>
            <div class="phone-drop-title">iPhone'a Gönder</div>
            <div class="phone-drop-hint">Fotoğraf veya belgeyi bu iPhone ekranına sürükle bırak ya da tıkla</div>

            <div id="progressWrap" class="progress-wrap">
              <div class="progress-bar"><div id="progressFill" class="progress-fill"></div></div>
              <div id="progressText" class="progress-text">Gönderiliyor...</div>
            </div>

            <div style="flex:1;"></div>
            <div class="home-indicator"></div>
          </div>
        </div>
      </div>

      <!-- Right: Files & Live Clipboard -->
      <div class="right-col">
        <section class="card">
          <div class="section-label">
            <span>Paylaşılan Dosyalar</span>
            <span id="fileCount" style="font-family:var(--mono);">0 öğe</span>
          </div>
          <div id="fileList" class="list">
            <div class="empty">Henüz paylaşılan dosya yok.</div>
          </div>
        </section>

        <section class="card">
          <div class="section-label">
            <span>Anlık Pano</span>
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

  <script>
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
        err.textContent = 'PIN kodu hatalı. Cihaz ekranını kontrol edin.';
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

    function renderFiles(files) {
      const list = document.getElementById('fileList');
      document.getElementById('fileCount').textContent = files.length + ' öğe';
      if (!files.length) {
        list.innerHTML = '<div class="empty">Henüz paylaşılan dosya yok.</div>';
        return;
      }
      list.innerHTML = files.map((f) => {
        const dir = f.direction === 'incoming' ? 'PC → iPhone' : 'iPhone → PC';
        const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
        return '<div class="file-row">'
          + '<div class="file-left">'
          + '<div class="ext-badge">' + escapeHtml(f.extension) + '</div>'
          + '<div class="file-meta">'
          + '<div class="file-name" title="' + escapeHtml(f.name) + '">' + escapeHtml(f.name) + '</div>'
          + '<div class="file-sub">' + escapeHtml(f.formattedSize) + ' • ' + dir + '</div>'
          + '</div></div>'
          + '<a class="btn" href="/api/files/' + encodeURIComponent(f.id) + q + '" download>İndir</a>'
          + '</div>';
      }).join('');
    }

    function renderClipboard(items) {
      const list = document.getElementById('clipList');
      if (!items.length) {
        list.innerHTML = '<div class="empty">Pano henüz boş.</div>';
        return;
      }
      list.innerHTML = items.map((c) => {
        const src = c.source === 'browser' ? 'PC' : 'iPhone';
        return '<div class="clip-item">'
          + '<div class="clip-text">' + escapeHtml(c.text) + '</div>'
          + '<div class="clip-footer">'
          + '<span>' + src + '</span>'
          + '<button class="btn" style="padding:4px 10px;font-size:12px;" data-copy="' + encodeURIComponent(c.text) + '">Kopyala</button>'
          + '</div></div>';
      }).join('');
      list.querySelectorAll('[data-copy]').forEach((btn) => {
        btn.addEventListener('click', async () => {
          await navigator.clipboard.writeText(decodeURIComponent(btn.dataset.copy));
          const old = btn.textContent;
          btn.textContent = 'Kopyalandı';
          setTimeout(() => btn.textContent = old, 1400);
        });
      });
    }

    async function refreshAll() {
      const [fRes, cRes] = await Promise.all([
        fetch('/api/files', { headers: headers() }),
        fetch('/api/clipboard', { headers: headers() })
      ]);
      if (fRes.ok) renderFiles(await fRes.json());
      if (cRes.ok) renderClipboard(await cRes.json());
    }

    function uploadFile(file) {
      return new Promise((resolve, reject) => {
        const xhr = new XMLHttpRequest();
        const wrap = document.getElementById('progressWrap');
        const fill = document.getElementById('progressFill');
        const text = document.getElementById('progressText');
        wrap.style.display = 'block';
        xhr.open('POST', '/api/upload');
        xhr.setRequestHeader('X-File-Name', encodeURIComponent(file.name));
        if (sessionPin) xhr.setRequestHeader('X-Portline-Pin', sessionPin);
        xhr.upload.onprogress = (e) => {
          if (e.lengthComputable) {
            const pct = Math.round((e.loaded / e.total) * 100);
            fill.style.width = pct + '%';
            text.textContent = file.name + ' — %' + pct;
          }
        };
        xhr.onload = () => {
          if (xhr.status >= 200 && xhr.status < 300) resolve();
          else reject(new Error('Upload failed'));
        };
        xhr.onerror = reject;
        xhr.send(file);
      });
    }

    async function handleFiles(fileList) {
      if (!fileList || !fileList.length) return;
      for (const file of fileList) {
        await uploadFile(file);
      }
      setTimeout(() => {
        document.getElementById('progressWrap').style.display = 'none';
        document.getElementById('progressFill').style.width = '0%';
      }, 600);
      await refreshAll();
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

    function initLive() {
      refreshAll();
      const proto = location.protocol === 'https:' ? 'wss' : 'ws';
      const q = sessionPin ? '?pin=' + encodeURIComponent(sessionPin) : '';
      const ws = new WebSocket(proto + '://' + location.host + '/ws' + q);
      const led = document.getElementById('statusLed');
      const st = document.getElementById('statusText');
      ws.onopen = () => { led.classList.remove('offline'); st.textContent = 'Yerel ağa bağlı'; };
      ws.onclose = () => { led.classList.add('offline'); st.textContent = 'Bağlantı kesildi'; };
      ws.onmessage = (ev) => {
        try {
          const msg = JSON.parse(ev.data);
          if (msg.files) renderFiles(msg.files);
          if (msg.clipboard) renderClipboard(msg.clipboard);
        } catch (_) {}
      };
    }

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
