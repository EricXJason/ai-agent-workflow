(function () {
  const deck = document.getElementById('deck');
  const slides = Array.from(document.querySelectorAll('.slide'));
  const presentBtn = document.getElementById('presentBtn');
  const pdfSlidesBtn = document.getElementById('pdfSlidesBtn');
  const pptxBtn = document.getElementById('pptxBtn');
  const exportCurrentImgBtn = document.getElementById('exportCurrentImgBtn');
  const exportAllImgBtn = document.getElementById('exportAllImgBtn');
  const pdfScriptBtn = document.getElementById('pdfScriptBtn');
  const notesBtn = document.getElementById('notesBtn');
  const toolsToggleBtn = document.getElementById('toolsToggleBtn');
  const toolsPopover = document.getElementById('toolsPopover');
  const floatingControls = document.getElementById('floatingControls');
  const notesDrawer = document.getElementById('notesDrawer');
  const notesMeta = document.getElementById('notesMeta');
  const notesText = document.getElementById('notesText');
  const printPageStyle = document.getElementById('printPageStyle');
  const scriptPrintView = document.getElementById('scriptPrintView');
  const transitionTypeSelect = document.getElementById('transitionType');
  const transitionDurationSelect = document.getElementById('transitionDuration');
  const cursorToggleBtn = document.getElementById('cursorToggleBtn');

  let currentIndex = -1;
  let leaveTimer = null;
  let showCursorInFullscreen = false;

  function applyCursorSetting() {
    document.body.classList.toggle('hide-cursor', !showCursorInFullscreen);
    cursorToggleBtn.classList.toggle('is-on', showCursorInFullscreen);
    cursorToggleBtn.setAttribute('aria-checked', String(showCursorInFullscreen));
    try {
      localStorage.setItem('sbos_fs_show_cursor', showCursorInFullscreen ? '1' : '0');
    } catch (e) { /* 忽略私密瀏覽模式儲存限制 */ }
  }

  function initCursorSetting() {
    try {
      showCursorInFullscreen = localStorage.getItem('sbos_fs_show_cursor') === '1';
    } catch (e) {
      showCursorInFullscreen = false;
    }
    applyCursorSetting();
  }

  function toggleFullscreenCursor() {
    showCursorInFullscreen = !showCursorInFullscreen;
    applyCursorSetting();
  }

  /* 依每頁內容語意與結構自動匹配的預設轉場與配速 */
  const SLIDE_PRESETS = {
    'slide-1': { type: 'fade', dur: 0.65 },   // 封面：沉穩開場
    'slide-2': { type: 'wipe', dur: 0.52 },   // 系統概述：端到端橫向揭示
    'slide-3': { type: 'fade', dur: 0.42 },   // 目錄：乾淨索引
    'slide-4': { type: 'slide', dur: 0.45 },  // P01 3C：三欄推入
    'slide-5': { type: 'rise', dur: 0.48 },   // P02 動機目標：目標向上推進
    'slide-6': { type: 'wipe', dur: 0.48 },   // P03 開發技術：規格表精準掃描
    'slide-7': { type: 'zoom', dur: 0.50 },   // P04 系統模組總覽：拉出 15 模組全景
    'slide-8': { type: 'slide', dur: 0.45 },  // P05 帳號類型：角色卡片推入
    'slide-9': { type: 'wipe', dur: 0.55 },   // P06 角色協作流程：STEP 01→04 時間軸展開
    'slide-10': { type: 'zoom', dur: 0.48 },  // P07 SWOT：四象限矩陣展開
    'slide-11': { type: 'zoom', dur: 0.58 },  // P08 實際操作 Demo：焦點聚焦
    'slide-12': { type: 'rise', dur: 0.52 },  // P09 未來展望：路線圖向上延伸
    'slide-13': { type: 'fade', dur: 0.50 },  // P10 Q&A：沉穩收斂
    'slide-14': { type: 'fade', dur: 0.65 }   // 結束頁：優雅落幕
  };

  function resolveSlideTransition(slideEl) {
    const preset = SLIDE_PRESETS[slideEl?.id] || { type: 'fade', dur: 0.45 };
    const autoType = slideEl?.dataset?.tr || preset.type;
    const autoDur = slideEl?.dataset?.dur ? parseFloat(slideEl.dataset.dur) : preset.dur;
    const selectedType = transitionTypeSelect.value || 'auto';
    const selectedDur = transitionDurationSelect.value || 'auto';
    const type = selectedType === 'auto' ? autoType : selectedType;
    const dur = type === 'none' ? 0 : (selectedDur === 'auto' ? autoDur : parseFloat(selectedDur));
    return { type, dur };
  }

  function applyTransitionSettings() {
    const selectedType = transitionTypeSelect.value || 'auto';
    const selectedDur = transitionDurationSelect.value || 'auto';
    const activeSlide = slides[Math.max(0, currentIndex)];
    const { type, dur } = resolveSlideTransition(activeSlide);
    deck.dataset.transition = type;
    deck.style.setProperty('--tr-duration', `${dur}s`);
    try {
      localStorage.setItem('sbos_slide_tr_type', selectedType);
      localStorage.setItem('sbos_slide_tr_dur', selectedDur);
    } catch (e) { /* 忽略私密瀏覽模式儲存限制 */ }
  }

  function initTransitionSettings() {
    try {
      const savedType = localStorage.getItem('sbos_slide_tr_type');
      const savedDur = localStorage.getItem('sbos_slide_tr_dur');
      if (savedType && transitionTypeSelect.querySelector(`option[value="${savedType}"]`)) {
        transitionTypeSelect.value = savedType;
      }
      if (savedDur && transitionDurationSelect.querySelector(`option[value="${savedDur}"]`)) {
        transitionDurationSelect.value = savedDur;
      }
    } catch (e) { /* 忽略儲存讀取限制 */ }
    applyTransitionSettings();
  }

  function scaleDeck() {
    const scale = Math.min(window.innerWidth / 1920, window.innerHeight / 1080);
    deck.style.transform = `translate(-50%, -50%) scale(${scale})`;
  }

  function showSlide(index) {
    const clamped = Math.max(0, Math.min(slides.length - 1, index));
    const prevIndex = currentIndex;
    const isInitial = prevIndex === -1;

    if (prevIndex === clamped) return;

    if (leaveTimer) {
      clearTimeout(leaveTimer);
      leaveTimer = null;
    }

    slides.forEach((s) => s.classList.remove('is-leaving'));

    const active = slides[clamped];
    const { type, dur } = resolveSlideTransition(active);
    deck.dataset.transition = type;
    deck.style.setProperty('--tr-duration', `${dur}s`);

    if (!isInitial) {
      deck.dataset.dir = clamped > prevIndex ? 'forward' : 'backward';
      const prevSlide = slides[prevIndex];
      const durMs = Math.round(dur * 1000);
      if (durMs > 0) {
        prevSlide.classList.add('is-leaving');
        leaveTimer = setTimeout(() => {
          prevSlide.classList.remove('is-leaving');
          leaveTimer = null;
        }, durMs);
      }
    } else {
      deck.dataset.dir = 'forward';
    }

    currentIndex = clamped;
    slides.forEach((s, i) => s.classList.toggle('active', i === clamped));
    notesMeta.textContent = `第 ${clamped + 1} / ${slides.length} 頁`;
    notesText.textContent = active.dataset.notes || '';
    history.replaceState(null, '', `#slide-${clamped + 1}`);
  }

  function syncFromHash() {
    const m = location.hash.match(/^#slide-(\d+)$/);
    showSlide(m ? parseInt(m[1], 10) - 1 : 0);
  }

  async function togglePresentationMode() {
    try {
      if (!document.fullscreenElement) {
        notesDrawer.classList.remove('open');
        await document.documentElement.requestFullscreen();
      } else {
        await document.exitFullscreen();
      }
    } catch (err) {
      document.body.classList.toggle('is-presenting');
      scaleDeck();
    }
  }

  function syncFullscreenState() {
    const isFs = Boolean(document.fullscreenElement);
    document.body.classList.toggle('is-presenting', isFs);
    presentBtn.classList.toggle('active-mode', isFs);
    presentBtn.textContent = isFs ? '退出簡報 (Esc)' : '簡報模式 (F)';
    scaleDeck();
  }

  function escapeHtml(str) {
    return str.replace(/[&<>"']/g, (ch) => ({
      '&': '&amp;',
      '<': '&lt;',
      '>': '&gt;',
      '"': '&quot;',
      "'": '&#39;'
    }[ch]));
  }

  // 儲存列印前的 title，供 afterprint 恢復使用
  let _printOrigTitle = '';

  function exportSlidesPdf() {
    _printOrigTitle = document.title;
    document.title = `${getDeckBaseName()}_簡報`;
    document.body.classList.remove('print-script');
    printPageStyle.textContent = '@page { size: 1920px 1080px; margin: 0; }';
    window.print();
  }

  /* ============ 純 Vanilla JS：1920×1080 JPG 渲染與 PPTX (OOXML + ZIP) 匯出 ============ */
  const CRC_TABLE = (() => {
    const t = new Uint32Array(256);
    for (let i = 0; i < 256; i++) {
      let c = i;
      for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
      t[i] = c >>> 0;
    }
    return t;
  })();

  function crc32(bytes) {
    let c = 0xffffffff;
    for (let i = 0; i < bytes.length; i++) c = CRC_TABLE[(c ^ bytes[i]) & 0xff] ^ (c >>> 8);
    return (c ^ 0xffffffff) >>> 0;
  }

  function buildZipBlob(entries, mimeType = 'application/vnd.openxmlformats-officedocument.presentationml.presentation') {
    const enc = new TextEncoder();
    const localParts = [];
    const centralParts = [];
    let offset = 0;

    for (const entry of entries) {
      const nameBytes = enc.encode(entry.name);
      const data = entry.data instanceof Uint8Array ? entry.data : enc.encode(entry.data);
      const crc = crc32(data);
      const size = data.length;

      const lh = new Uint8Array(30 + nameBytes.length);
      const lv = new DataView(lh.buffer);
      lv.setUint32(0, 0x04034b50, true);
      lv.setUint16(4, 20, true);
      lv.setUint16(6, 0x0800, true);
      lv.setUint16(8, 0, true);
      lv.setUint32(14, crc, true);
      lv.setUint32(18, size, true);
      lv.setUint32(22, size, true);
      lv.setUint16(26, nameBytes.length, true);
      lh.set(nameBytes, 30);
      localParts.push(lh, data);

      const ch = new Uint8Array(46 + nameBytes.length);
      const cv = new DataView(ch.buffer);
      cv.setUint32(0, 0x02014b50, true);
      cv.setUint16(4, 20, true);
      cv.setUint16(6, 20, true);
      cv.setUint16(8, 0x0800, true);
      cv.setUint16(10, 0, true);
      cv.setUint32(16, crc, true);
      cv.setUint32(20, size, true);
      cv.setUint32(24, size, true);
      cv.setUint16(28, nameBytes.length, true);
      cv.setUint32(42, offset, true);
      ch.set(nameBytes, 46);
      centralParts.push(ch);

      offset += lh.length + size;
    }

    const centralSize = centralParts.reduce((s, p) => s + p.length, 0);
    const eocd = new Uint8Array(22);
    const ev = new DataView(eocd.buffer);
    ev.setUint32(0, 0x06054b50, true);
    ev.setUint16(8, entries.length, true);
    ev.setUint16(10, entries.length, true);
    ev.setUint32(12, centralSize, true);
    ev.setUint32(16, offset, true);

    return new Blob([...localParts, ...centralParts, eocd], {
      type: mimeType
    });
  }

  function escapeXml(str) {
    return String(str)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&apos;');
  }

  function buildTransitionXml(type, durSec) {
    if (type === 'none' || durSec <= 0) return '';
    const durMs = Math.round(durSec * 1000);
    const spd = durSec <= 0.45 ? 'fast' : (durSec <= 0.6 ? 'med' : 'slow');
    const map = {
      fade: '<p:fade/>',
      wipe: '<p:wipe dir="r"/>',
      slide: '<p:push dir="r"/>',
      rise: '<p:push dir="u"/>',
      zoom: '<p:zoom dir="in"/>'
    };
    return `<p:transition xmlns:p14="http://schemas.microsoft.com/office/powerpoint/2010/main" spd="${spd}" p14:dur="${durMs}">${map[type] || '<p:fade/>'}</p:transition>`;
  }

  async function renderSlideToJpgBytes(slideEl, baseCss, spriteHtml) {
    const clone = slideEl.cloneNode(true);
    clone.classList.add('active');
    clone.classList.remove('is-leaving');
    clone.setAttribute('style', 'position:relative;inset:auto;opacity:1;visibility:visible;animation:none;transition:none;display:flex;width:1920px;height:1080px;');

    const serializer = new XMLSerializer();
    const wrapper = document.createElement('div');
    wrapper.setAttribute('xmlns', 'http://www.w3.org/1999/xhtml');
    wrapper.setAttribute('style', 'width:1920px;height:1080px;overflow:hidden;background:#ffffff;');

    const styleEl = document.createElement('style');
    const embeddedFonts = (window.__PPT_FONT_CSS__ || '').replace(/font-display:\s*swap/g, 'font-display: block');
    styleEl.textContent = `${embeddedFonts}\n${baseCss}\n.slide, .slide * { animation: none !important; transition: none !important; } .slide.active * { opacity: 1; }`;
    wrapper.appendChild(styleEl);

    if (spriteHtml) {
      const spriteWrap = document.createElement('div');
      spriteWrap.innerHTML = spriteHtml;
      if (spriteWrap.firstElementChild) wrapper.appendChild(spriteWrap.firstElementChild);
    }
    wrapper.appendChild(clone);

    const xhtml = serializer.serializeToString(wrapper);
    const svgStr = `<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><foreignObject width="100%" height="100%">${xhtml}</foreignObject></svg>`;
    const dataUrl = 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svgStr);

    const img = await new Promise((resolve, reject) => {
      const i = new Image();
      i.onload = () => resolve(i);
      i.onerror = reject;
      i.src = dataUrl;
    });
    if (img.decode) {
      await img.decode().catch(() => {});
    }

    const canvas = document.createElement('canvas');
    canvas.width = 1920;
    canvas.height = 1080;
    const ctx = canvas.getContext('2d');
    ctx.fillStyle = '#ffffff';
    ctx.fillRect(0, 0, 1920, 1080);
    ctx.drawImage(img, 0, 0, 1920, 1080);

    const blob = await new Promise((resolve) => canvas.toBlob(resolve, 'image/jpeg', 0.94));
    return new Uint8Array(await blob.arrayBuffer());
  }

  function getBaseCssText() {
    let styleTags = '';
    for (const sheet of Array.from(document.styleSheets)) {
      if (sheet.ownerNode && sheet.ownerNode.id === 'printPageStyle') continue;
      try {
        styleTags += Array.from(sheet.cssRules)
          .filter((r) => r.type !== CSSRule.FONT_FACE_RULE)
          .map((r) => r.cssText)
          .join('\n') + '\n';
      } catch (secErr) {
        throw new Error('FILE_PROTOCOL_CSS_BLOCKED');
      }
    }
    return styleTags;
  }

  function getSpriteHtml() {
    const spriteEl = document.querySelector('body > svg[style*="display:none"], body > svg[style*="display: none"]');
    return spriteEl ? spriteEl.outerHTML : '';
  }

  function getDeckBaseName() {
    // 從 document.title 取「｜」或「|」前的主題名作為基底檔名，過濾非法字元
    const title = document.title || 'presentation';
    const main = title.split(/[｜|]/)[0].trim();
    return main.replace(/[\\/:*?"<>|]/g, '_') || 'presentation';
  }

  function triggerBlobDownload(blob, filename) {
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = filename;
    document.body.appendChild(a);
    a.click();
    a.remove();
    setTimeout(() => URL.revokeObjectURL(url), 3000);
  }

  function showExportError(err, fallbackMsg) {
    console.error(fallbackMsg, err);
    alert(err && err.message === 'FILE_PROTOCOL_CSS_BLOCKED'
      ? '因瀏覽器對 file:// 的跨檔安全限制，請改用本機伺服器（如 Live Server）開啟簡報後再執行圖片或 PPTX 匯出。'
      : fallbackMsg);
  }

  async function exportCurrentImage() {
    if (exportCurrentImgBtn.disabled) return;
    exportCurrentImgBtn.disabled = true;
    const origLabel = exportCurrentImgBtn.textContent;
    exportCurrentImgBtn.textContent = '匯出當頁中…';
    try {
      if (document.fonts && document.fonts.ready) await document.fonts.ready;
      const idx = Math.max(0, currentIndex);
      const jpgBytes = await renderSlideToJpgBytes(slides[idx], getBaseCssText(), getSpriteHtml());
      const blob = new Blob([jpgBytes], { type: 'image/jpeg' });
      triggerBlobDownload(blob, `${getDeckBaseName()}_P${String(idx + 1).padStart(2, '0')}.jpg`);
    } catch (err) {
      showExportError(err, '匯出當頁圖片失敗，請確認瀏覽器支援 Canvas 匯出。');
    } finally {
      exportCurrentImgBtn.disabled = false;
      exportCurrentImgBtn.textContent = origLabel;
    }
  }

  async function exportAllImages() {
    if (exportAllImgBtn.disabled) return;
    exportAllImgBtn.disabled = true;
    const origLabel = exportAllImgBtn.textContent;
    try {
      if (document.fonts && document.fonts.ready) await document.fonts.ready;
      const baseCss = getBaseCssText();
      const spriteHtml = getSpriteHtml();
      const entries = [];
      for (let i = 0; i < slides.length; i++) {
        exportAllImgBtn.textContent = `匯出中 (${i + 1}/${slides.length})…`;
        const jpgBytes = await renderSlideToJpgBytes(slides[i], baseCss, spriteHtml);
        entries.push({ name: `P${String(i + 1).padStart(2, '0')}.jpg`, data: jpgBytes });
      }
      const zipBlob = buildZipBlob(entries, 'application/zip');
      triggerBlobDownload(zipBlob, `${getDeckBaseName()}_簡報圖片.zip`);
    } catch (err) {
      showExportError(err, '匯出全部圖片失敗，請確認瀏覽器支援 Canvas 匯出。');
    } finally {
      exportAllImgBtn.disabled = false;
      exportAllImgBtn.textContent = origLabel;
    }
  }

  async function exportPptx() {
    if (pptxBtn.disabled) return;
    pptxBtn.disabled = true;
    const origLabel = pptxBtn.textContent;
    try {
      if (document.fonts && document.fonts.ready) {
        await document.fonts.ready;
      }
      const styleTags = getBaseCssText();
      const spriteHtml = getSpriteHtml();

      const cx = 12192000; // 13.3333 in (1920px 16:9)
      const cy = 6858000;  // 7.5 in    (1080px 16:9)
      const entries = [];
      const slideOverrides = [];
      const presRels = [];
      const sldIdLst = [];

      for (let i = 0; i < slides.length; i++) {
        const num = i + 1;
        pptxBtn.textContent = `匯出中 (${num}/${slides.length})…`;
        const jpgBytes = await renderSlideToJpgBytes(slides[i], styleTags, spriteHtml);
        entries.push({ name: `ppt/media/image${num}.jpg`, data: jpgBytes });

        const { type, dur } = resolveSlideTransition(slides[i]);
        const trXml = buildTransitionXml(type, dur);
        const notes = slides[i].dataset.notes || '';

        const slideXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sld xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:spTree>
<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>
<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>
<p:pic>
  <p:nvPicPr><p:cNvPr id="2" name="Slide ${num}"/><p:cNvPicPr><a:picLocks noChangeAspect="1"/></p:cNvPicPr><p:nvPr/></p:nvPicPr>
  <p:blipFill><a:blip r:embed="rId1"/><a:stretch><a:fillRect/></a:stretch></p:blipFill>
  <p:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="${cx}" cy="${cy}"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></p:spPr>
</p:pic>
  </p:spTree></p:cSld>
  <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
  ${trXml}
</p:sld>`;
        entries.push({ name: `ppt/slides/slide${num}.xml`, data: slideXml });

        const slideRelXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="../media/image${num}.jpg"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/notesSlide" Target="../notesSlides/notesSlide${num}.xml"/>
</Relationships>`;
        entries.push({ name: `ppt/slides/_rels/slide${num}.xml.rels`, data: slideRelXml });

        const notesXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:notes xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:spTree>
<p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr>
<p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr>
<p:sp>
  <p:nvSpPr><p:cNvPr id="2" name="Notes"/><p:cNvSpPr><a:spLocks noGrp="1"/></p:cNvSpPr><p:nvPr><p:ph type="body" idx="1"/></p:nvPr></p:nvSpPr>
  <p:spPr/>
  <p:txBody><a:bodyPr/><a:lstStyle/><a:p><a:r><a:rPr lang="zh-TW"/><a:t>${escapeXml(notes)}</a:t></a:r></a:p></p:txBody>
</p:sp>
  </p:spTree></p:cSld>
  <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
</p:notes>`;
        entries.push({ name: `ppt/notesSlides/notesSlide${num}.xml`, data: notesXml });

        const notesRelXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/notesMaster" Target="../notesMasters/notesMaster1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="../slides/slide${num}.xml"/>
</Relationships>`;
        entries.push({ name: `ppt/notesSlides/_rels/notesSlide${num}.xml.rels`, data: notesRelXml });

        slideOverrides.push(`<Override PartName="/ppt/slides/slide${num}.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slide+xml"/>`);
        slideOverrides.push(`<Override PartName="/ppt/notesSlides/notesSlide${num}.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.notesSlide+xml"/>`);
        presRels.push(`<Relationship Id="rId${num + 10}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slide" Target="slides/slide${num}.xml"/>`);
        sldIdLst.push(`<p:sldId id="${255 + num}" r:id="rId${num + 10}"/>`);
      }

      entries.push({
        name: '[Content_Types].xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-officedocument.presentationml.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Default Extension="jpg" ContentType="image/jpeg"/>
  <Override PartName="/ppt/presentation.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presentation.main+xml"/>
  <Override PartName="/ppt/presProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.presProps+xml"/>
  <Override PartName="/ppt/viewProps.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.viewProps+xml"/>
  <Override PartName="/ppt/theme/theme1.xml" ContentType="application/vnd.openxmlformats-officedocument.theme+xml"/>
  <Override PartName="/ppt/tableStyles.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.tableStyles+xml"/>
  <Override PartName="/ppt/slideMasters/slideMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideMaster+xml"/>
  <Override PartName="/ppt/slideLayouts/slideLayout1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.slideLayout+xml"/>
  <Override PartName="/ppt/notesMasters/notesMaster1.xml" ContentType="application/vnd.openxmlformats-officedocument.presentationml.notesMaster+xml"/>
  ${slideOverrides.join('\n  ')}
</Types>`
      });

      entries.push({
        name: '_rels/.rels',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="ppt/presentation.xml"/>
</Relationships>`
      });

      entries.push({
        name: 'ppt/presentation.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:presentation xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:sldMasterIdLst><p:sldMasterId id="2147483648" r:id="rId1"/></p:sldMasterIdLst>
  <p:notesMasterIdLst><p:notesMasterId r:id="rId6"/></p:notesMasterIdLst>
  <p:sldIdLst>${sldIdLst.join('')}</p:sldIdLst>
  <p:sldSz cx="${cx}" cy="${cy}"/>
  <p:notesSz cx="6858000" cy="9144000"/>
  <p:defaultTextStyle><a:defPPr><a:defRPr lang="en-US"/></a:defPPr></p:defaultTextStyle>
</p:presentation>`
      });

      entries.push({
        name: 'ppt/_rels/presentation.xml.rels',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="slideMasters/slideMaster1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/presProps" Target="presProps.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/viewProps" Target="viewProps.xml"/>
  <Relationship Id="rId4" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="theme/theme1.xml"/>
  <Relationship Id="rId5" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/tableStyles" Target="tableStyles.xml"/>
  <Relationship Id="rId6" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/notesMaster" Target="notesMasters/notesMaster1.xml"/>
  ${presRels.join('\n  ')}
</Relationships>`
      });

      entries.push({
        name: 'ppt/presProps.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:presentationPr xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"/>`
      });

      entries.push({
        name: 'ppt/viewProps.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:viewPr xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"/>`
      });

      entries.push({
        name: 'ppt/tableStyles.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<a:tblStyleLst xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" def="{5C22544A-7EE6-4342-B048-85BDC9FD1C3A}"/>`
      });

      entries.push({
        name: 'ppt/theme/theme1.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<a:theme xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" name="Monochrome">
  <a:themeElements>
<a:clrScheme name="Monochrome">
  <a:dk1><a:sysClr val="windowText" lastClr="000000"/></a:dk1>
  <a:lt1><a:sysClr val="window" lastClr="FFFFFF"/></a:lt1>
  <a:dk2><a:srgbClr val="09090B"/></a:dk2>
  <a:lt2><a:srgbClr val="FAFAFA"/></a:lt2>
  <a:accent1><a:srgbClr val="18181B"/></a:accent1>
  <a:accent2><a:srgbClr val="3F3F46"/></a:accent2>
  <a:accent3><a:srgbClr val="52525B"/></a:accent3>
  <a:accent4><a:srgbClr val="71717A"/></a:accent4>
  <a:accent5><a:srgbClr val="A1A1AA"/></a:accent5>
  <a:accent6><a:srgbClr val="D4D4D8"/></a:accent6>
  <a:hlink><a:srgbClr val="18181B"/></a:hlink>
  <a:folHlink><a:srgbClr val="52525B"/></a:folHlink>
</a:clrScheme>
<a:fontScheme name="Monochrome">
  <a:majorFont><a:latin typeface="Arial"/><a:ea typeface="PingFang TC"/><a:cs typeface=""/></a:majorFont>
  <a:minorFont><a:latin typeface="Arial"/><a:ea typeface="PingFang TC"/><a:cs typeface=""/></a:minorFont>
</a:fontScheme>
<a:fmtScheme name="Monochrome">
  <a:fillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:fillStyleLst>
  <a:lnStyleLst><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln><a:ln w="9525"><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:ln></a:lnStyleLst>
  <a:effectStyleLst><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle><a:effectStyle><a:effectLst/></a:effectStyle></a:effectStyleLst>
  <a:bgFillStyleLst><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill><a:solidFill><a:schemeClr val="phClr"/></a:solidFill></a:bgFillStyleLst>
</a:fmtScheme>
  </a:themeElements>
</a:theme>`
      });

      entries.push({
        name: 'ppt/slideMasters/slideMaster1.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:bg><p:bgRef idx="1001"><a:schemeClr val="bg1"/></p:bgRef></p:bg><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld>
  <p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>
  <p:sldLayoutIdLst><p:sldLayoutId id="2147483649" r:id="rId1"/></p:sldLayoutIdLst>
  <p:txStyles><p:titleStyle><a:lvl1pPr><a:defRPr sz="4400"/></a:lvl1pPr></p:titleStyle><p:bodyStyle><a:lvl1pPr><a:defRPr sz="2400"/></a:lvl1pPr></p:bodyStyle><p:otherStyle><a:defPPr><a:defRPr sz="1800"/></a:defPPr></p:otherStyle></p:txStyles>
</p:sldMaster>`
      });

      entries.push({
        name: 'ppt/slideMasters/_rels/slideMaster1.xml.rels',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideLayout" Target="../slideLayouts/slideLayout1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>
</Relationships>`
      });

      entries.push({
        name: 'ppt/slideLayouts/slideLayout1.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:sldLayout xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main" type="blank" preserve="1">
  <p:cSld name="Blank"><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld>
  <p:clrMapOvr><a:masterClrMapping/></p:clrMapOvr>
</p:sldLayout>`
      });

      entries.push({
        name: 'ppt/slideLayouts/_rels/slideLayout1.xml.rels',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/slideMaster" Target="../slideMasters/slideMaster1.xml"/>
</Relationships>`
      });

      entries.push({
        name: 'ppt/notesMasters/notesMaster1.xml',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<p:notesMaster xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main">
  <p:cSld><p:spTree><p:nvGrpSpPr><p:cNvPr id="1" name=""/><p:cNvGrpSpPr/><p:nvPr/></p:nvGrpSpPr><p:grpSpPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="0" cy="0"/><a:chOff x="0" y="0"/><a:chExt cx="0" cy="0"/></a:xfrm></p:grpSpPr></p:spTree></p:cSld>
  <p:clrMap bg1="lt1" tx1="dk1" bg2="lt2" tx2="dk2" accent1="accent1" accent2="accent2" accent3="accent3" accent4="accent4" accent5="accent5" accent6="accent6" hlink="hlink" folHlink="folHlink"/>
  <p:notesStyle><a:lvl1pPr><a:defRPr sz="1200"/></a:lvl1pPr></p:notesStyle>
</p:notesMaster>`
      });

      entries.push({
        name: 'ppt/notesMasters/_rels/notesMaster1.xml.rels',
        data: `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/theme" Target="../theme/theme1.xml"/>
</Relationships>`
      });

      const pptxBlob = buildZipBlob(entries);
      triggerBlobDownload(pptxBlob, `${getDeckBaseName()}_簡報.pptx`);
    } catch (err) {
      showExportError(err, '匯出 PPTX 時發生錯誤，請確認瀏覽器支援 Canvas 匯出。');
    } finally {
      pptxBtn.disabled = false;
      pptxBtn.textContent = origLabel;
    }
  }

  function exportScriptPdf() {
    const itemsHtml = slides.map((slide, idx) => {
      const tag = slide.querySelector('.section-tag')?.textContent?.trim() || (idx === 0 ? '封面' : idx === slides.length - 1 ? '結束頁' : `第 ${idx + 1} 頁`);
      const pageNo = slide.querySelector('.footer-page')?.textContent?.trim();
      const rawNotes = slide.dataset.notes || '';
      const match = rawNotes.match(/^【([^】]+)】\s*(.*)$/);
      const timeText = match ? match[1] : '—';
      const bodyText = match ? match[2] : rawNotes;
      const titleLabel = pageNo ? `${String(idx + 1).padStart(2, '0')}. ${tag}（${pageNo}）` : `${String(idx + 1).padStart(2, '0')}. ${tag}`;

      return `
        <article class="sp-item">
          <div class="sp-item-head">
            <div class="sp-item-title">${escapeHtml(titleLabel)}</div>
            <div class="sp-item-time">${escapeHtml(timeText)}</div>
          </div>
          <p class="sp-item-body">${escapeHtml(bodyText)}</p>
        </article>
      `;
    }).join('');

    // 各頁講稿開頭的「【N 分 M 秒】」加總成全場預估時間
    const totalSeconds = slides.reduce((sum, slide) => {
      const label = (slide.dataset.notes || '').match(/^【([^】]+)】/);
      if (!label) return sum;
      const minutes = label[1].match(/(\d+(?:\.\d+)?)\s*分/);
      const seconds = label[1].match(/(\d+(?:\.\d+)?)\s*秒/);
      return sum + (minutes ? parseFloat(minutes[1]) * 60 : 0) + (seconds ? parseFloat(seconds[1]) : 0);
    }, 0);
    const totalTimeText = `${Math.floor(totalSeconds / 60)} 分 ${Math.round(totalSeconds % 60)} 秒`;

    scriptPrintView.innerHTML = `
      <header class="sp-header">
        <div>
          <h1 class="sp-title">${escapeHtml(getDeckBaseName())}｜演講講稿</h1>
          <div class="sp-sub">共 ${slides.length} 頁</div>
        </div>
      </header>
      <div class="sp-summary">
        <strong>預估總時間：</strong>${escapeHtml(totalTimeText)}（各頁預估時間加總）。
      </div>
      ${itemsHtml}
    `;

    _printOrigTitle = document.title;
    document.title = `${getDeckBaseName()}_演講講稿`;
    document.body.classList.add('print-script');
    printPageStyle.textContent = '@page { size: A4 portrait; margin: 16mm 18mm; }';
    window.print();
  }

  window.addEventListener('afterprint', () => {
    // 恢復列印前的 title（供 PDF 檔名暫換使用）
    if (_printOrigTitle) { document.title = _printOrigTitle; _printOrigTitle = ''; }
    document.body.classList.remove('print-script');
    printPageStyle.textContent = '@page { size: 1920px 1080px; margin: 0; }';
  });
  window.addEventListener('resize', scaleDeck);
  window.addEventListener('hashchange', syncFromHash);
  document.addEventListener('fullscreenchange', syncFullscreenState);

  document.addEventListener('keydown', (e) => {
    const current = slides.findIndex((s) => s.classList.contains('active'));
    if (e.key === 'ArrowRight' || e.key === ' ' || e.key === 'PageDown') {
      e.preventDefault();
      showSlide(current + 1);
    } else if (e.key === 'ArrowLeft' || e.key === 'PageUp') {
      e.preventDefault();
      showSlide(current - 1);
    } else if (e.key === 'Home') {
      e.preventDefault();
      showSlide(0);
    } else if (e.key === 'End') {
      e.preventDefault();
      showSlide(slides.length - 1);
    } else if (e.key.toLowerCase() === 'f') {
      e.preventDefault();
      togglePresentationMode();
    } else if (e.key.toLowerCase() === 'n') {
      notesDrawer.classList.toggle('open');
    } else if (e.key.toLowerCase() === 'p') {
      e.preventDefault();
      exportSlidesPdf();
    } else if (e.key.toLowerCase() === 's') {
      e.preventDefault();
      exportScriptPdf();
    } else if (e.key.toLowerCase() === 'm') {
      e.preventDefault();
      toggleFullscreenCursor();
    }
  });

  function setToolsOpen(open) {
    toolsPopover.classList.toggle('open', open);
    toolsToggleBtn.setAttribute('aria-expanded', String(open));
    toolsToggleBtn.textContent = open ? '工具與匯出 ▴' : '工具與匯出 ▾';
  }

  presentBtn.addEventListener('click', () => {
    setToolsOpen(false);
    togglePresentationMode();
  });
  pdfSlidesBtn.addEventListener('click', exportSlidesPdf);
  pptxBtn.addEventListener('click', exportPptx);
  exportCurrentImgBtn.addEventListener('click', exportCurrentImage);
  exportAllImgBtn.addEventListener('click', exportAllImages);
  pdfScriptBtn.addEventListener('click', exportScriptPdf);
  notesBtn.addEventListener('click', () => notesDrawer.classList.toggle('open'));
  toolsToggleBtn.addEventListener('click', () => setToolsOpen(!toolsPopover.classList.contains('open')));
  document.addEventListener('click', (e) => {
    if (toolsPopover.classList.contains('open') && !floatingControls.contains(e.target)) {
      setToolsOpen(false);
    }
  });
  transitionTypeSelect.addEventListener('change', applyTransitionSettings);
  transitionDurationSelect.addEventListener('change', applyTransitionSettings);
  cursorToggleBtn.addEventListener('click', toggleFullscreenCursor);

  if (new URLSearchParams(location.search).get('export') === '1') {
    document.body.classList.add('is-presenting');
  }

  initCursorSetting();
  initTransitionSettings();
  scaleDeck();
  syncFromHash();
})();
