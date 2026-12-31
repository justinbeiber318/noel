// Chỉ còn tiếng điện tử (chuông máy, tin đến, rung, hết pin), lục lạc và tiếng "suỵt". Mọi tiếng khác cắt từ bản thu thật: cat_am_thanh.py. Chạy: node cong_cu/tao_am_thanh.mjs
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
// Máy ảnh báo hết pin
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
// Phòng trọ: chuông điện thoại
{
  const x = tao(2.4), not = (f, luc, k = 1) => cong(x, nhan(tao(0.5).map((_, i) => Math.sin(TAU * f * i / SR) + 0.35 * Math.sin(TAU * 4 * f * i / SR) * Math.exp(-i / SR * 30)), (t) => Math.min(1, t * 400) * Math.exp(-t * 9)), luc, k);
  [659, 784, 988, 784, 659, 988, 1175].forEach((f, i) => not(f, i * 0.16, i % 2 ? 0.7 : 1));
  for (const luc of [0, 0.62]) cong(x, nhan(tao(0.42).map((_, i) => Math.sin(TAU * 158 * i / SR)), (t) => Math.min(1, t * 60) * Math.min(1, (0.42 - t) * 30)), luc, 0.5);
  ghi('chuong_dt', x, 0.5);
}
// Tiếng "suỵt" sát tai, tạm tới khi thu giọng trẻ con
{
  const x = nhan(loc(trang(0.95), 'dai', (t) => 5200 - 900 * t, 1.1), (t) => Math.min(1, t * 14) * Math.exp(-Math.max(0, t - 0.45) * 9));
  cong(x, nhan(loc(trang(0.95), 'dai', 2600, 2.4), (t) => Math.min(1, t * 9) * Math.exp(-Math.max(0, t - 0.4) * 10)), 0, 0.45);
  ghi('suyt', x, 0.42);
}
