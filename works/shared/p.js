/* 岗位作品库 · 产品演示通用脚本 */
(function () {
  'use strict';
  const P = {};
  P.fmt = (n, d = 0) => (n == null || isNaN(n)) ? '—' : Number(n).toLocaleString('en-US', { minimumFractionDigits: d, maximumFractionDigits: d });
  P.pct = (x, d = 1) => (x == null || isNaN(x)) ? '—' : (x * 100).toFixed(d) + '%';
  P.clamp = (v, a, b) => Math.max(a, Math.min(b, v));
  P.esc = s => String(s == null ? '' : s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  P.$ = (s, r) => (r || document).querySelector(s);
  P.$$ = (s, r) => Array.from((r || document).querySelectorAll(s));
  P.mix = (a, b, t) => { // hex color mix
    const pa = a.replace('#', ''), pb = b.replace('#', ''); const x = i => parseInt(pa.substr(i, 2), 16), y = i => parseInt(pb.substr(i, 2), 16);
    const c = i => Math.round(x(i) + (y(i) - x(i)) * t).toString(16).padStart(2, '0'); return '#' + c(0) + c(2) + c(4);
  };
  P.toast = function (msg) {
    let el = document.getElementById('p-toast');
    if (!el) { el = document.createElement('div'); el.id = 'p-toast'; el.className = 'toast'; document.body.appendChild(el); }
    el.textContent = msg; el.classList.add('show'); clearTimeout(P._tt); P._tt = setTimeout(() => el.classList.remove('show'), 2000);
  };
  P.download = function (name, text, mime) {
    const blob = new Blob([text], { type: (mime || 'text/markdown') + ';charset=utf-8' });
    const a = document.createElement('a'); a.href = URL.createObjectURL(blob); a.download = name; document.body.appendChild(a); a.click(); setTimeout(() => { URL.revokeObjectURL(a.href); a.remove(); }, 300);
    P.toast('已导出 ' + name);
  };
  P.copy = async function (text) {
    try { await navigator.clipboard.writeText(text); P.toast('已复制到剪贴板'); }
    catch (e) { const ta = document.createElement('textarea'); ta.value = text; document.body.appendChild(ta); ta.select(); document.execCommand('copy'); ta.remove(); P.toast('已复制到剪贴板'); }
  };
  P.tabs = function (onChange) {
    const btns = P.$$('.tabs button[data-view]');
    const show = name => {
      btns.forEach(b => b.classList.toggle('on', b.dataset.view === name));
      P.$$('.view').forEach(v => v.classList.toggle('on', v.id === 'v-' + name));
      if (onChange) onChange(name);
      window.scrollTo({ top: 0, behavior: 'smooth' });
    };
    btns.forEach(b => b.onclick = () => show(b.dataset.view));
    const first = btns.find(b => b.classList.contains('on')) || btns[0];
    if (first) { P.$$('.view').forEach(v => v.classList.toggle('on', v.id === 'v-' + first.dataset.view)); }
    return show;
  };
  P.chart = function (id) {
    const el = typeof id === 'string' ? document.getElementById(id) : id;
    if (!el) return null;
    if (!window.echarts) { el.innerHTML = '<div class="empty">图表库未加载</div>'; return null; }
    const c = echarts.init(el);
    window.addEventListener('resize', () => c.resize());
    return c;
  };
  P.baseOpt = function () {
    return { color: ['#1F3D33', '#AD8E5C', '#2F4A6B', '#A8402F', '#6B7F52', '#8A6D3B', '#4F6D7A', '#7A5C4A', '#3D7A6B', '#9C8A6B'], textStyle: { fontFamily: '"Times New Roman", "MiSans", "Noto Sans SC", serif', color: '#3B3832', fontSize: 12 }, tooltip: { confine: true, textStyle: { fontFamily: '"Times New Roman", "MiSans", sans-serif', fontSize: 12.5 } } };
  };
  window.P = P;
})();
