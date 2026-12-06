// Tanggal hari ini (WIB) format YYYY-MM-DD
const hariIni = () =>
  new Date().toLocaleDateString('sv-SE', { timeZone: 'Asia/Jakarta' });

const mundurSehari = (s) =>
  new Date(new Date(s + 'T00:00:00Z').getTime() - 86400000).toISOString().slice(0, 10);

// tanggalDesc: array 'YYYY-MM-DD' unik, urut terbaru -> terlama
// Hari beruntun = berapa hari berturut-turut sampai hari ini (atau kemarin jika hari ini belum belajar)
function hitungStreak(tanggalDesc, today = hariIni()) {
  const set = new Set(tanggalDesc);
  let cur = set.has(today) ? today : mundurSehari(today);
  let n = 0;
  while (set.has(cur)) {
    n++;
    cur = mundurSehari(cur);
  }
  return n;
}

module.exports = { hariIni, hitungStreak };
