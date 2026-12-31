// Tổng hợp âm thanh. Bản thu duy nhất là lục lạc CC0 ở cong_cu/nguon (xem bảng nguồn trong 05_TAO_3D.md). Chạy: node cong_cu/tao_am_thanh.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const RA = path.join(path.dirname(fileURLToPath(import.meta.url)), '../game/am_thanh');
const SR = 44100, TAU = Math.PI * 2;
let hat = 1224;
const rnd = () => ((hat = (hat * 1664525 + 1013904223) >>> 0) / 4294967296);
const nhieu = () => rnd() * 2 - 1;
const tao = (giay) => new Float32Array(Math.round(giay * SR));

/** Lọc hai cực: 'thap', 'cao', 'dai'. tan có thể là hàm theo thời gian. */
function loc(x, kieu, tan, q = 0.7) {
  const y = new Float32Array(x.length);
  let lo = 0, ba = 0;
  for (let i = 0; i < x.length; i++) {
    const f = 2 * Math.sin(Math.PI * Math.min(0.24, (typeof tan === 'function' ? tan(i / SR) : tan) / SR));
    lo += f * ba;
    const hi = x[i] - lo - ba / q;
    ba += f * hi;
    y[i] = kieu === 'thap' ? lo : kieu === 'cao' ? hi : ba;
  }
  return y;
}
const trang = (g) => tao(g).map(nhieu);
const nhan = (x, ham) => x.map((v, i) => v * ham(i / SR));
function cong(dich, x, luc = 0, k = 1) {
  const o = Math.round(luc * SR);
  for (let i = 0; i < x.length && i + o < dich.length; i++) dich[i + o] += x[i] * k;
  return dich;
}
/** Trộn đuôi vào đầu để lặp không nghe tiếng vấp. */
function lap(x, giao = 1) {
  const n = Math.round(giao * SR), l = x.length - n, y = x.slice(0, l);
  for (let i = 0; i < n; i++) { const t = i / n; y[i] = x[i] * Math.sqrt(t) + x[l + i] * Math.sqrt(1 - t); }
  return y;
}
function vang(x, dai = 1.2, k = 0.25) {
  const y = tao(x.length / SR + dai);
  cong(y, x);
  for (let i = 0; i < 26; i++) { const t = 0.013 + rnd() * dai * 0.8; cong(y, x, t, k * Math.exp(-3.2 * t / dai) * (rnd() < 0.5 ? -1 : 1)); }
  return y;
}
function ghi(ten, x, dinh = 0.8) {
  let m = 0;
  for (const v of x) { if (!Number.isFinite(v)) throw new Error(ten + ' hỏng'); m = Math.max(m, Math.abs(v)); }
  const b = Buffer.alloc(44 + x.length * 2);
  b.write('RIFF', 0); b.writeUInt32LE(36 + x.length * 2, 4); b.write('WAVEfmt ', 8); b.writeUInt32LE(16, 16);
  b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 2, 28);
  b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(x.length * 2, 40);
  x.forEach((v, i) => b.writeInt16LE(Math.round(v / m * dinh * 32767), 44 + i * 2));
  fs.writeFileSync(path.join(RA, ten + '.wav'), b);
  console.log(ten, (x.length / SR).toFixed(2) + 's');
}
fs.mkdirSync(RA, { recursive: true });

// Gió: nhiễu lọc dải, cường độ và cao độ trôi chậm
{
  const g = 17, a = trang(g), b = trang(g);
  const song = (t, p) => 0.5 + 0.5 * Math.sin(TAU * t / 8 + p) * Math.sin(TAU * t / 16 + p * 2);
  const x = nhan(loc(a, 'dai', (t) => 260 + 220 * song(t, 0.4), 1.6), (t) => 0.35 + 0.65 * song(t, 1.1));
  cong(x, nhan(loc(b, 'dai', (t) => 700 + 500 * song(t, 2.2), 5), (t) => 0.22 * song(t, 2.6) ** 2));
  cong(x, loc(trang(g), 'thap', 90), 0, 0.8);
  ghi('gio', lap(x, 1), 0.6);
}
// Lửa bếp: nền trầm và tiếng nổ lách tách
{
  const x = loc(trang(9), 'thap', 240).map((v) => v * 0.5);
  for (let i = 0; i < 70; i++) { const d = 0.004 + rnd() * 0.02; cong(x, nhan(loc(trang(0.06), 'dai', 1500 + rnd() * 3500, 2), (t) => Math.exp(-t / d)), rnd() * 8.8, 0.3 + rnd() ** 3 * 1.6); }
  ghi('lua', lap(x, 1), 0.6);
}
// Chuông trâu: hoạ âm không đều, hơi rè
[[410, 1], [545, 2], [352, 3]].forEach(([f, so]) => {
  const x = tao(2.6);
  for (const [r, k, d] of [[1, 1, 1.0], [1.007, 0.6, 0.9], [2.02, 0.55, 0.55], [2.74, 0.5, 0.4], [3.76, 0.35, 0.28], [5.1, 0.25, 0.16], [6.8, 0.18, 0.09]])
    for (let i = 0; i < x.length; i++) { const t = i / SR; x[i] += k * Math.sin(TAU * f * r * t + so) * Math.exp(-t / (d * 0.8)); }
  cong(x, nhan(loc(trang(0.03), 'dai', 3200, 1.5), (t) => Math.exp(-t / 0.004)), 0, 1.6);
  cong(x, x.slice(), 0.17 + so * 0.02, 0.35); // quả lắc chạm lần hai
  ghi('chuong_' + so, x, 0.75);
});
// Bước chân
for (let so = 1; so <= 4; so++) {
  const x = tao(0.42);
  for (let i = 0; i < 46; i++) { const t = 0.02 + 0.24 * rnd() ** 1.3; cong(x, nhan(loc(trang(0.03), 'dai', 900 + rnd() * 2600, 1.2), (s) => Math.exp(-s / 0.006)), t, (0.3 + rnd()) * Math.exp(-t * 5)); }
  cong(x, nhan(loc(trang(0.2), 'thap', 160), (t) => Math.exp(-t / 0.04)), 0, 1.6);
  ghi('buoc_tuyet_' + so, x, 0.6);
}
for (let so = 1; so <= 3; so++) {
  const x = tao(0.3);
  cong(x, nhan(loc(trang(0.2), 'thap', 300 + so * 40), (t) => Math.exp(-t / 0.03)), 0, 2);
  cong(x, nhan(loc(trang(0.1), 'dai', 1700 + so * 300, 2), (t) => Math.exp(-t / 0.012)), 0.004, 0.5);
  cong(x, nhan(loc(trang(0.2), 'cao', 3500), (t) => Math.exp(-t / 0.05)), 0.03, 0.08);
  ghi('buoc_da_' + so, x, 0.6);
}
// Bước nặng của lão
{
  const x = tao(0.7);
  for (let i = 0; i < x.length; i++) { const t = i / SR; x[i] = Math.sin(TAU * (62 * t - 30 * t * t)) * Math.exp(-t / 0.09); }
  for (let i = 0; i < 60; i++) cong(x, nhan(loc(trang(0.03), 'dai', 500 + rnd() * 1500, 1.2), (s) => Math.exp(-s / 0.008)), 0.3 * rnd() ** 1.5, 0.25);
  ghi('buoc_lao', x, 0.85);
}
// Kéo bao tải: vải thô rê trên tuyết
{
  const x = nhan(loc(trang(6), 'dai', (t) => 420 + 160 * Math.sin(TAU * t / 1.25), 0.9), (t) => 0.35 + 0.65 * Math.max(0, Math.sin(TAU * t / 1.25)) ** 1.5);
  ghi('keo_bao', lap(x, 1), 0.55);
}
// Gỗ kẽo kẹt: ma sát dính trượt qua cộng hưởng gỗ
function ket(giay, f0, f1) {
  const xung = tao(giay);
  let t = 0;
  while (t < giay - 0.02) { const p = t / giay; xung[Math.round(t * SR)] = 0.6 + 0.4 * rnd(); t += (1 / (f0 + (f1 - f0) * Math.sin(Math.PI * p))) * (0.88 + 0.24 * rnd()); }
  const x = tao(giay);
  for (const [f, q, k] of [[340, 9, 1], [810, 12, 0.7], [1370, 14, 0.4], [2300, 10, 0.2]]) cong(x, loc(xung, 'dai', f, q), 0, k);
  return nhan(x, (s) => Math.sin(Math.PI * Math.min(1, s / giay)) ** 0.6);
}
ghi('go_ket', vang(ket(1.1, 26, 58), 0.6), 0.6);
{
  const x = tao(2.4);
  cong(x, ket(1.7, 22, 85));
  cong(x, nhan(loc(trang(0.4), 'thap', 220), (t) => Math.exp(-t / 0.07)), 1.72, 1.5);
  ghi('cua', vang(x, 0.8), 0.75);
}
{
  const x = tao(0.5);
  cong(x, nhan(loc(trang(0.4), 'thap', 260), (t) => Math.exp(-t / 0.06)), 0, 2.2);
  cong(x, ket(0.3, 40, 90), 0.05, 0.5);
  ghi('tu', x, 0.7);
}
// Nhịp tim
{
  const x = tao(0.95);
  const dap = (k) => tao(0.25).map((_, i) => k * Math.sin(TAU * 48 * i / SR) * Math.exp(-i / SR / 0.05));
  cong(x, dap(1)); cong(x, dap(0.7), 0.27);
  ghi('tim', x, 0.9);
}
// Kim loại: chìa, xích
{
  const x = tao(0.8);
  for (let i = 0; i < 9; i++) { const f = 2400 + rnd() * 3800, d = 0.03 + rnd() * 0.07; cong(x, tao(0.3).map((_, j) => Math.sin(TAU * f * j / SR) * Math.exp(-j / SR / d)), rnd() * 0.42, 0.3 + 0.7 * rnd()); }
  ghi('kim_loai', x, 0.5);
}
{
  const x = tao(1.6);
  for (let i = 0; i < 34; i++) { const f = 900 + rnd() * 2600, d = 0.015 + rnd() * 0.03; cong(x, tao(0.15).map((_, j) => Math.sin(TAU * f * j / SR) * Math.exp(-j / SR / d)), 1.1 * rnd() ** 1.4, 0.3 + 0.7 * rnd()); }
  cong(x, nhan(loc(trang(0.3), 'thap', 500), (t) => Math.exp(-t / 0.04)), 1.05, 1.5);
  ghi('xich', x, 0.65);
}
// Giấy, quẹt diêm
{
  const x = tao(0.5);
  for (let i = 0; i < 40; i++) cong(x, nhan(loc(trang(0.02), 'cao', 2500), (t) => Math.exp(-t / 0.004)), 0.4 * rnd(), rnd() ** 2);
  ghi('giay', x, 0.35);
}
{
  const x = nhan(loc(trang(1.1), 'dai', (t) => 5200 - 3600 * Math.min(1, t), 0.9), (t) => (t < 0.18 ? 0.35 + 0.3 * rnd() : Math.exp(-(t - 0.18) / 0.22)));
  ghi('quet_diem', x, 0.5);
}
// Bồ hóng rơi trong ống khói
{
  const x = tao(1.8);
  for (let i = 0; i < 120; i++) { const t = 1.3 * rnd() ** 1.6; cong(x, nhan(loc(trang(0.05), 'dai', 300 + rnd() * 1400, 1), (s) => Math.exp(-s / 0.012)), t, rnd() * Math.exp(-t)); }
  cong(x, nhan(loc(trang(0.4), 'thap', 180), (t) => Math.exp(-t / 0.09)), 0.1, 2);
  ghi('bo_hong', vang(x, 0.8), 0.7);
}
// Tiếng hù: cụm dây rít trượt lên, trống trầm, chuông vỡ
{
  const x = tao(2.6);
  for (let k = 0; k < 9; k++) {
    const f = 330 * 2 ** ((k * 1.13) / 12 + (k % 3)), r = 5 + rnd() * 3;
    let p = rnd() * TAU;
    for (let i = 0; i < x.length; i++) {
      const t = i / SR;
      p += TAU * f * (1 + 0.06 * Math.min(1, t * 2.5) + 0.012 * Math.sin(TAU * r * t)) / SR;
      x[i] += (((p / Math.PI) % 2) - 1) * 0.16 * Math.min(1, t / 0.012) * Math.exp(-t / 0.75);
    }
  }
  const y = loc(x, 'thap', 4200);
  cong(y, tao(0.9).map((_, i) => { const t = i / SR; return Math.sin(TAU * (70 * t - 22 * t * t)) * Math.exp(-t / 0.22); }), 0, 1.6);
  cong(y, nhan(loc(trang(0.5), 'dai', 1800, 0.8), (t) => Math.exp(-t / 0.05)), 0, 1.4);
  ghi('hu', vang(y, 1.2, 0.2), 0.92);
}
// Bị bắt: vải trùm kín đầu
{
  const x = nhan(loc(trang(1.6), 'thap', (t) => 1600 - 1300 * Math.min(1, t)), (t) => Math.min(1, t / 0.05) * Math.exp(-t / 0.5));
  cong(x, tao(0.6).map((_, i) => Math.sin(TAU * 50 * i / SR) * Math.exp(-i / SR / 0.15)), 0.08, 1.2);
  ghi('bi_bat', x, 0.9);
}
// Tiếng trầm căng dần
{
  const g = 13, x = tao(g);
  for (const [f, k] of [[41, 1], [43.3, 0.8], [61.7, 0.4], [82.9, 0.25]]) for (let i = 0; i < x.length; i++) x[i] += k * Math.sin(TAU * f * i / SR) * (0.7 + 0.3 * Math.sin(TAU * i / SR / 6 + f));
  cong(x, loc(trang(g), 'dai', 130, 3), 0, 0.5);
  ghi('nen_cang', lap(x, 1), 0.6);
}
// Lão vồ sát mặt: tiếng gầm méo, gỗ nứt, chuông rung loạn rồi tiếng ướt
{
  const g = 1.9, x = tao(g);
  let p = 0, q = 0;
  for (let i = 0; i < x.length; i++) {
    const t = i / SR, f = 92 + 60 * Math.exp(-t * 5) - 22 * t + 9 * Math.sin(TAU * 27 * t);
    p += f / SR; q += (f * 1.503) / SR;
    x[i] = (((p % 1) * 2 - 1) + 0.7 * ((q % 1) * 2 - 1) + 0.9 * nhieu() * (0.4 + 0.6 * Math.abs(Math.sin(TAU * 31 * t)))) * Math.min(1, t / 0.006) * Math.exp(-t / 0.62);
  }
  const co = tao(g);
  for (const [f, qq, k] of [[430, 3, 1], [1050, 4, 0.9], [2500, 4, 0.55], [150, 1.2, 1]]) cong(co, loc(x, 'dai', f, qq), 0, k);
  const y = co.map((v) => Math.tanh(v * 3.2));
  cong(y, tao(0.7).map((_, i) => { const t = i / SR; return Math.sin(TAU * (78 * t - 34 * t * t)) * Math.exp(-t / 0.18); }), 0, 1.5);
  for (let i = 0; i < 16; i++) { const f = 500 + rnd() * 2400; cong(y, tao(0.5).map((_, j) => Math.sin(TAU * f * j / SR) * Math.exp(-j / SR / 0.09)), rnd() * 0.9, 0.16); }
  for (const l of [0.42, 0.8]) { // hai cú giật
    cong(y, nhan(loc(trang(0.35), 'thap', (t) => 1500 - 3000 * t), (t) => Math.exp(-t / 0.06)), l, 2.4);
    for (let i = 0; i < 26; i++) cong(y, nhan(loc(trang(0.05), 'dai', 500 + rnd() * 1300, 3), (t) => Math.exp(-t / 0.012)), l + rnd() * 0.22, 0.7 * rnd());
  }
  ghi('vo_mat', vang(y, 0.7, 0.15), 0.95);
}
// Lục lạc đeo hông lão: cắt từ bản thu thật, hạ giọng cho nặng và cũ
function doc_thu(ten) {
  const b = fs.readFileSync(path.join(path.dirname(fileURLToPath(import.meta.url)), 'nguon', ten));
  let o = 12, day = 0, dai = 0, byte = 3, hz = SR;
  while (o < b.length - 8) {
    const id = b.toString('latin1', o, o + 4), n = b.readUInt32LE(o + 4);
    if (id === 'fmt ') { if (b.readUInt16LE(o + 10) !== 1) throw new Error('cần bản thu một kênh'); hz = b.readUInt32LE(o + 12); byte = b.readUInt16LE(o + 22) / 8; }
    if (id === 'data') { day = o + 8; dai = Math.min(n, b.length - day); }
    o += 8 + n + (n & 1);
  }
  if (hz !== SR || byte !== 3) throw new Error('bản thu phải 44100 Hz, 24 bit');
  const x = new Float32Array(Math.floor(dai / 3));
  for (let i = 0; i < x.length; i++) x[i] = b.readIntLE(day + i * 3, 3) / 8388608;
  return x;
}
function doi_giong(x, k) { // k < 1: trầm và dài hơn
  const y = new Float32Array(Math.floor((x.length - 2) / k));
  for (let i = 0; i < y.length; i++) { const p = i * k, j = Math.floor(p); y[i] = x[j] + (x[j + 1] - x[j]) * (p - j); }
  return y;
}
{
  const thu = doc_thu('sleigh_bells.wav');
  const em = (x, vao, ra) => x.map((v, i) => v * Math.min(1, i / SR / vao, (x.length - i) / SR / ra));
  [2.27, 2.88, 5.95, 6.42].forEach((tu, k) => {
    const x = em(doi_giong(thu.slice(Math.round(tu * SR), Math.round((tu + 0.42) * SR)), 0.74), 0.004, 0.2);
    ghi('luc_lac_' + (k + 1), vang(x, 0.4, 0.12), 0.7);
  });
  const x = em(doi_giong(thu.slice(Math.round(4.3 * SR), Math.round(6.85 * SR)), 0.8), 0.01, 0.9);
  ghi('luc_lac_dai', vang(x, 1.0, 0.2), 0.8);
}
// Hơi thở nặng sau mặt nạ gỗ: hít rít, thở ra trầm, hốc gỗ cộng hưởng
{
  const g = 9, chu = 3, x = tao(g);
  const hit = loc(trang(g), 'dai', 1150, 2.2), tho = loc(trang(g), 'dai', 420, 1.8), kh = loc(trang(g), 'dai', 210, 5);
  for (let i = 0; i < x.length; i++) {
    const t = (i / SR) % chu;
    const a = t < 1.05 ? Math.sin(Math.PI * t / 1.05) ** 1.4 : 0;
    const b = t > 1.25 && t < 2.85 ? Math.sin(Math.PI * ((t - 1.25) / 1.6) ** 0.7) ** 1.2 : 0;
    x[i] = hit[i] * a * 0.55 + (tho[i] + kh[i] * (0.7 + 0.5 * Math.sin(TAU * 23 * t))) * b;
  }
  ghi('tho_lao', x, 0.6);
}

// Máy ảnh: màn trập (gương lật, màn chạy, gương hạ), nấc vặn nét, báo hết pin
{
  const x = tao(0.42);
  const cach = (luc, tan, k, tat) => cong(x, nhan(loc(trang(0.09), 'dai', tan, 2), (t) => Math.exp(-t * tat)), luc, k);
  cach(0, 2100, 1, 90); cach(0.006, 700, 0.9, 70); cach(0.052, 3600, 0.6, 120); cach(0.118, 1700, 0.9, 80); cach(0.124, 520, 0.7, 60);
  cong(x, nhan(tao(0.3).map((_, i) => Math.sin(TAU * (5200 + 1800 * i / SR) * i / SR)), (t) => 0.035 * Math.min(1, t * 20) * Math.exp(-t * 7)), 0.12);
  ghi('man_trap', x, 0.7);
}
ghi('nac_net', nhan(loc(trang(0.05), 'dai', 3000, 3), (t) => Math.exp(-t * 160)), 0.5);
{
  const x = tao(0.34);
  for (const luc of [0, 0.17]) cong(x, nhan(tao(0.09).map((_, i) => Math.sin(TAU * 1900 * i / SR)), (t) => Math.min(1, t * 300) * Math.min(1, (0.09 - t) * 300)), luc);
  ghi('het_pin', x, 0.35);
}
// Điện thoại: rung trên mặt bàn, tiếng tin đến
{
  const x = tao(1.5);
  for (const luc of [0, 0.62]) cong(x, nhan(tao(0.42).map((_, i) => Math.sin(TAU * 158 * i / SR) + 0.5 * Math.sin(TAU * 316 * i / SR) + 0.35 * Math.sign(Math.sin(TAU * 158 * i / SR)) * nhieu()), (t) => Math.min(1, t * 60) * Math.min(1, (0.42 - t) * 30)), luc);
  ghi('rung_may', loc(x, 'thap', 1900), 0.55);
}
ghi('tin_den', nhan(tao(0.22).map((_, i) => Math.sin(TAU * (i / SR < 0.07 ? 740 : 990) * i / SR)), (t) => Math.min(1, t * 200) * Math.exp(-t * 18)), 0.35);
// Phòng trọ: chuông điện thoại, gõ phím, tiếng hẻm ban ngày
{
  const x = tao(2.4), not = (f, luc, k = 1) => cong(x, nhan(tao(0.5).map((_, i) => Math.sin(TAU * f * i / SR) + 0.35 * Math.sin(TAU * 4 * f * i / SR) * Math.exp(-i / SR * 30)), (t) => Math.min(1, t * 400) * Math.exp(-t * 9)), luc, k);
  [659, 784, 988, 784, 659, 988, 1175].forEach((f, i) => not(f, i * 0.16, i % 2 ? 0.7 : 1));
  for (const luc of [0, 0.62]) cong(x, nhan(tao(0.42).map((_, i) => Math.sin(TAU * 158 * i / SR)), (t) => Math.min(1, t * 60) * Math.min(1, (0.42 - t) * 30)), luc, 0.5);
  ghi('chuong_dt', x, 0.5);
}
ghi('go_phim', nhan(loc(trang(0.05), 'dai', 1700, 1.5), (t) => Math.exp(-t * 130)), 0.4);
{
  const g = 21, x = loc(trang(g), 'thap', 260).map((v) => v * 0.5);
  cong(x, loc(trang(g), 'dai', 900, 0.8), 0, 0.03);
  for (const [luc, f, k] of [[2, 62, 0.35], [8.5, 78, 0.22], [14.5, 55, 0.4]]) {  // xe máy chạy ngang đầu hẻm
    let pha = 0;
    const xe = tao(4.5).map((_, i) => { const t = i / SR; pha += (f * (1.12 - 0.05 * t)) / SR; return Math.pow(Math.abs(Math.sin(Math.PI * pha)), 6) - 0.3 + 0.2 * nhieu(); });
    cong(x, nhan(loc(xe, 'thap', 700), (t) => Math.exp(-((t - 2.2) ** 2) / 1.1)), luc, k);
  }
  for (const luc of [5.2, 5.5, 5.95, 12.1, 12.35, 18.0]) cong(x, nhan(tao(0.12).map((_, i) => Math.sin(TAU * (3600 + 900 * Math.sin(i / SR * 60)) * i / SR)), (t) => Math.sin(Math.PI * t / 0.12) * 0.018), luc);
  ghi('hem_ngay', lap(x, 1), 0.45);
}
// Bản demo: tiếng "suỵt" sát tai, sáp màu cọ lên tường, đèn pin chập chờn, cửa sập
{
  const x = nhan(loc(trang(0.95), 'dai', (t) => 5200 - 900 * t, 1.1), (t) => Math.min(1, t * 14) * Math.exp(-Math.max(0, t - 0.45) * 9));
  cong(x, nhan(loc(trang(0.95), 'dai', 2600, 2.4), (t) => Math.min(1, t * 9) * Math.exp(-Math.max(0, t - 0.4) * 10)), 0, 0.45);
  ghi('suyt', x, 0.42);
}
{
  const x = tao(2.2);
  for (let t = 0.03; t < 2.0;) {
    const d = 0.07 + rnd() * 0.13, f = 1500 + rnd() * 1300;
    cong(x, nhan(loc(trang(d), 'dai', (s) => f * (1 + 0.35 * s / d), 1.3), (s) => Math.sin(Math.PI * Math.min(1, s / d)) ** 0.7 * (0.75 + 0.25 * Math.sin(TAU * 140 * s))), t, 0.5 + rnd() * 0.7);
    t += d * (0.75 + rnd() * 0.5);
  }
  ghi('sap_mau', x, 0.45);
}
{
  const x = tao(0.7);
  for (const luc of [0, 0.09, 0.27, 0.33, 0.52]) cong(x, nhan(loc(trang(0.05), 'dai', 4200, 2), (t) => Math.exp(-t * 260)), luc, 0.5 + rnd());
  cong(x, nhan(tao(0.6).map((_, i) => Math.sin(TAU * 100 * i / SR) + 0.4 * Math.sin(TAU * 300 * i / SR)), (t) => 0.12 * Math.exp(-t * 6)));
  ghi('den_chap', x, 0.4);
}
{
  const x = tao(0.9);
  cong(x, nhan(loc(trang(0.6), 'thap', 190), (t) => Math.exp(-t * 13)), 0, 3);
  cong(x, nhan(loc(trang(0.3), 'dai', 850, 1.2), (t) => Math.exp(-t * 32)), 0.004, 1.2);
  cong(x, nhan(loc(trang(0.2), 'dai', 2400, 2), (t) => Math.exp(-t * 60)), 0.07, 0.5);
  ghi('cua_sap', vang(x, 0.9, 0.22), 0.85);
}
