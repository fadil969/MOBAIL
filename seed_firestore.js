// seed_firestore.js
// Jalankan dengan: node seed_firestore.js
// Pastikan sudah install: npm install firebase-admin

const admin = require('firebase-admin');
const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();

// Helper: acak urutan array (Fisher-Yates)
function shuffle(arr) {
  const a = [...arr];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

// ══════════════════════════════════════════════════════════════════════════════
//  DATA MATERI  (7 bahasa sesuai halaman materi)
// ══════════════════════════════════════════════════════════════════════════════
const materiData = [
  {
    bahasa: 'jawa', name: 'Bahasa Jawa',
    description: 'Bahasa daerah dari Pulau Jawa', image: 'gambar/Jawa.jpeg', pulau: 'Jawa',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Jawa?', teks: 'Bahasa Jawa adalah bahasa daerah yang digunakan oleh masyarakat Jawa dan merupakan bahasa daerah dengan jumlah penutur terbesar di Indonesia, sekitar 75–82 juta orang. Bahasa ini berasal dari perkembangan Bahasa Jawa Kuno dan Jawa Tengahan serta termasuk dalam rumpun bahasa Austronesia. Digunakan secara luas di Jawa Tengah, Jawa Timur, dan Daerah Istimewa Yogyakarta.' },
      { tipe: 'teks', judul: 'Tingkatan Bahasa Jawa', teks: 'Bahasa Jawa memiliki sistem tingkatan tutur yang disebut Unggah-Ungguh Basa:\n\n• Ngoko — digunakan antara teman sebaya atau orang yang sudah akrab. Contoh: "Kowe arep menyang ngendi?"\n\n• Madya — tingkatan menengah, lebih sopan dari ngoko.\n\n• Krama — digunakan untuk menghormati orang yang lebih tua. Contoh: "Panjenengan badhe tindak pundi?"' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Jawa', items: [{ indonesia: 'Makan', bahasa: 'Dhahar / Mangan' }, { indonesia: 'Minum', bahasa: 'Ngunjuk / Ngombe' }, { indonesia: 'Tidur', bahasa: 'Sare / Turu' }, { indonesia: 'Pergi', bahasa: 'Tindak / Lunga' }, { indonesia: 'Selamat Pagi', bahasa: 'Sugeng Enjing' }, { indonesia: 'Selamat Malam', bahasa: 'Sugeng Dalu' }, { indonesia: 'Terima Kasih', bahasa: 'Matur Nuwun' }, { indonesia: 'Mohon Maaf', bahasa: 'Pangapunten' }] },
    ],
  },
  {
    bahasa: 'bali', name: 'Bahasa Bali',
    description: 'Bahasa daerah dari Pulau Bali', image: 'gambar/Bali.jpg', pulau: 'Jawa',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Bali?', teks: 'Bahasa Bali adalah bahasa daerah yang dituturkan oleh masyarakat Bali dan sebagian wilayah Lombok Barat. Termasuk rumpun Austronesia, berkerabat dekat dengan Bahasa Jawa Kuno, dan memiliki aksara sendiri yang disebut Aksara Bali (Hanacaraka). Jumlah penuturnya diperkirakan sekitar 3,9 juta orang.' },
      { tipe: 'teks', judul: 'Tingkatan Bahasa Bali', teks: 'Bahasa Bali memiliki sistem tingkatan tutur yang disebut Sor-Singgih Basa:\n\n• Bali Alus — digunakan kepada orang yang dihormati atau dalam upacara keagamaan.\n\n• Bali Madya — tingkatan menengah untuk percakapan formal.\n\n• Bali Kasar — digunakan antara teman sebaya yang sudah akrab. Contoh: "Kija cai?"' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Bali', items: [{ indonesia: 'Makan', bahasa: 'Naar / Ngajeng' }, { indonesia: 'Air', bahasa: 'Yeh / Toya' }, { indonesia: 'Selamat Pagi', bahasa: 'Rahajeng Semeng' }, { indonesia: 'Terima Kasih', bahasa: 'Suksma' }, { indonesia: 'Permisi', bahasa: 'Nunas Ica' }, { indonesia: 'Tidak', bahasa: 'Tusing / Nenten' }, { indonesia: 'Iya', bahasa: 'Inggih' }, { indonesia: 'Rumah', bahasa: 'Umah / Griya' }] },
    ],
  },
  {
    bahasa: 'banjar', name: 'Bahasa Banjar',
    description: 'Bahasa daerah dari Kalimantan Selatan', image: 'gambar/Banjar.jpeg', pulau: 'Kalimantan',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Banjar?', teks: 'Bahasa Banjar adalah bahasa daerah masyarakat Banjar yang mendiami Kalimantan Selatan, sebagian Kalimantan Tengah, dan Kalimantan Timur. Merupakan lingua franca di seluruh wilayah Kalimantan dengan penutur sekitar 3,5–4 juta orang.' },
      { tipe: 'teks', judul: 'Keunikan Bahasa Banjar', teks: '• Dua dialek utama: Banjar Hulu dan Banjar Kuala.\n\n• Lingua franca Kalimantan — digunakan sebagai bahasa penghubung antar suku.\n\n• Pengaruh multi-etnis dari Bahasa Jawa, Arab, dan Melayu Tua.\n\n• Tidak mengenal tingkatan tutur — komunikasi cenderung egaliter.' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Banjar', items: [{ indonesia: 'Apa kabar?', bahasa: 'Apa banar?' }, { indonesia: 'Tidak', bahasa: 'Kada' }, { indonesia: 'Iya', bahasa: 'Iih' }, { indonesia: 'Pergi', bahasa: 'Tulak' }, { indonesia: 'Air', bahasa: 'Banyu' }, { indonesia: 'Rumah', bahasa: 'Banua' }, { indonesia: 'Terima Kasih', bahasa: 'Hatur Suksma' }, { indonesia: 'Tidur', bahasa: 'Guring' }] },
    ],
  },
  {
    bahasa: 'minangkabau', name: 'Bahasa Minangkabau',
    description: 'Bahasa daerah dari Sumatera Barat', image: 'gambar/Minangkabau.jpeg', pulau: 'Sumatera',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Minangkabau?', teks: 'Bahasa Minangkabau adalah bahasa daerah masyarakat Minangkabau di Sumatera Barat, Riau, Jambi, dan komunitas perantau. Penuturnya mencapai 6–7 juta orang. Sangat berkerabat dengan Bahasa Melayu dan menjadi salah satu sumber kosakata Bahasa Indonesia modern.' },
      { tipe: 'teks', judul: 'Keunikan & Penggunaan dalam Adat Minangkabau', teks: '• Pasambahan — bahasa resmi adat dalam upacara pernikahan dan pengangkatan penghulu.\n\n• Petatah-Petitih — peribahasa khas. Contoh: "Alam takambang jadi guru".\n\n• Pantun dan Gurindam — bentuk sastra lisan yang kaya.\n\n• Sistem matrilineal — garis keturunan mengikuti ibu.' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Minangkabau', items: [{ indonesia: 'Apa kabar?', bahasa: 'Baa kaba?' }, { indonesia: 'Saya', bahasa: 'Ambo / Denai' }, { indonesia: 'Pergi', bahasa: 'Pai' }, { indonesia: 'Ibu', bahasa: 'Amak / Mandeh' }, { indonesia: 'Terima Kasih', bahasa: 'Tarimo kasih' }, { indonesia: 'Tidak', bahasa: 'Indak / Ndak' }, { indonesia: 'Enak', bahasa: 'Lamak' }, { indonesia: 'Besok', bahasa: 'Bisuak' }] },
    ],
  },
  {
    bahasa: 'gorontalo', name: 'Bahasa Gorontalo',
    description: 'Bahasa daerah dari Sulawesi Utara', image: 'gambar/Gorontalo.jpeg', pulau: 'Sulawesi',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Gorontalo?', teks: 'Bahasa Gorontalo adalah bahasa daerah masyarakat Gorontalo di Provinsi Gorontalo, Sulawesi Utara. Penuturnya sekitar 900 ribu–1 juta orang. Termasuk rumpun Gorontalo-Mongondow dalam keluarga Austronesia.' },
      { tipe: 'teks', judul: 'Ciri Khas Bahasa Gorontalo', teks: '• Bunyi konsonan glotal (hamzah) yang sering muncul di akhir kata.\n\n• Dua ragam bahasa: sehari-hari dan Bahasa Upacara untuk adat.\n\n• Sistem sapaan kekerabatan yang sangat rinci.\n\n• Pengaruh Islam sangat kuat — banyak serapan dari Bahasa Arab.' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Gorontalo', items: [{ indonesia: 'Saya', bahasa: "Wa'u" }, { indonesia: 'Pulang', bahasa: 'Mohuliyo' }, { indonesia: 'Jagung', bahasa: 'Binthe' }, { indonesia: 'Air', bahasa: 'Taluhu' }, { indonesia: 'Emas', bahasa: 'Hulawa' }, { indonesia: 'Putih', bahasa: "Moputi'o" }, { indonesia: 'Besar', bahasa: 'Hiyambango' }, { indonesia: 'Tidak', bahasa: 'Tiyo' }] },
    ],
  },
  {
    bahasa: 'bugis', name: 'Bahasa Bugis',
    description: 'Bahasa daerah dari Sulawesi Selatan', image: 'gambar/Bugis.jpg', pulau: 'Sulawesi',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Bugis?', teks: 'Bahasa Bugis adalah bahasa daerah suku Bugis yang merupakan suku terbesar di Sulawesi Selatan. Penuturnya diperkirakan mencapai 4–5 juta orang dan tersebar luas karena tradisi merantau (mappasoro) suku Bugis.' },
      { tipe: 'teks', judul: 'Keunikan Bahasa Bugis', teks: '• Aksara Lontara — aksara tradisional silabis untuk menuliskan naskah kuno seperti I La Galigo.\n\n• Kosakata gender ke-lima (bissu) yang langka di dunia.\n\n• Kaya kosakata kelautan dan perdagangan antarpulau.\n\n• Ungkapan ada tongeng — "perkataan yang benar/jujur".' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Bugis', items: [{ indonesia: 'Iya', bahasa: 'Iyya' }, { indonesia: 'Permisi', bahasa: 'Tabe' }, { indonesia: 'Makan', bahasa: 'Manre' }, { indonesia: 'Perahu', bahasa: 'Lopi' }, { indonesia: 'Anak', bahasa: "Ana'" }, { indonesia: 'Datang', bahasa: 'Pole' }, { indonesia: 'Mandi', bahasa: 'Cemme' }, { indonesia: 'Besi', bahasa: 'Bosi' }] },
    ],
  },
  {
    bahasa: 'dani', name: 'Bahasa Dani',
    description: 'Bahasa daerah dari Pegunungan Papua', image: 'gambar/Dani.jpeg', pulau: 'Papua',
    konten: [
      { tipe: 'teks', judul: 'Apa itu Bahasa Dani?', teks: 'Bahasa Dani adalah bahasa yang dituturkan oleh suku Dani di Lembah Baliem, Pegunungan Tengah Papua. Penuturnya sekitar 180.000–200.000 orang. Termasuk keluarga bahasa Trans-Nugini (Papua), bukan Austronesia, sehingga strukturnya sangat berbeda dari bahasa Nusantara lainnya.' },
      { tipe: 'teks', judul: 'Ciri Khas Bahasa Dani', teks: '• Tata bahasa aglutinatif — menggabungkan banyak morfem dalam satu kata.\n\n• Urutan kata Objek–Verba — berbeda dengan Bahasa Indonesia.\n\n• Kaya istilah pertanian ubi jalar (hipere), peternakan babi, dan upacara suku.\n\n• Tidak memiliki tradisi tulis — baru ditulis menggunakan alfabet Latin oleh misionaris sejak abad ke-20.' },
      { tipe: 'kosakata', judul: 'Contoh Kata dalam Bahasa Dani', items: [{ indonesia: 'Saya', bahasa: 'Nggama' }, { indonesia: 'Babi', bahasa: 'Wam' }, { indonesia: 'Rumah', bahasa: 'Hepuru' }, { indonesia: 'Air', bahasa: 'Nogo' }, { indonesia: 'Matahari', bahasa: 'Eke' }, { indonesia: 'Jalan', bahasa: 'Wene' }, { indonesia: 'Gunung', bahasa: 'Muli' }, { indonesia: 'Sungai', bahasa: 'Owa' }] },
    ],
  },
];

// ══════════════════════════════════════════════════════════════════════════════
//  DATA SOAL
//  Field tambahan: isTimerMode (bool) — soal ber-timer 30 detik
//  Jawaban di-shuffle saat seeding
// ══════════════════════════════════════════════════════════════════════════════
function soal(bahasa, phrase, correct, wrong1, wrong2, wrong3, isTimerMode = false) {
  return {
    bahasa,
    phrase,
    options: shuffle([correct, wrong1, wrong2, wrong3]),
    correctAnswer: correct,
    isTimerMode,
  };
}

const soalData = [

  // ── PULAU JAWA ─────────────────────────────────────────────────────────────

  // Bahasa Jawa
  soal('Bahasa Jawa', 'Mangan',        'Makan',        'Tidur',        'Minum',        'Duduk'),
  soal('Bahasa Jawa', 'Sugeng enjing', 'Selamat pagi', 'Selamat malam','Selamat tidur','Sampai jumpa'),
  soal('Bahasa Jawa', 'Lungguh',       'Duduk',        'Berdiri',      'Berlari',      'Tidur',        true),
  soal('Bahasa Jawa', 'Turu',          'Tidur',        'Duduk',        'Jalan',        'Makan'),
  soal('Bahasa Jawa', 'Mlaku',         'Jalan',        'Berlari',      'Tidur',        'Duduk'),
  soal('Bahasa Jawa', 'Sugeng dalu',   'Selamat malam','Selamat sore', 'Selamat pagi', 'Selamat datang', true),
  soal('Bahasa Jawa', 'Ngombe',        'Minum',        'Bermain',      'Makan',        'Belajar'),
  soal('Bahasa Jawa', 'Kanca',         'Teman',        'Guru',         'Saudara',      'Murid'),
  soal('Bahasa Jawa', 'Ndosor',        'Jatuh',        'Bangun',       'Duduk',        'Lompat',       true),
  soal('Bahasa Jawa', 'Pinter',        'Pintar',       'Malas',        'Cepat',        'Lapar'),

  // Bahasa Sunda
  soal('Bahasa Sunda', 'Wilujeng enjing', 'Selamat pagi',  'Selamat malam', 'Sampai jumpa',  'Terima kasih'),
  soal('Bahasa Sunda', 'Tuang',           'Makan',         'Minum',         'Tidur',          'Bermain'),
  soal('Bahasa Sunda', 'Babaturan',       'Teman',         'Sekolah',       'Rumah',          'Buku',         true),
  soal('Bahasa Sunda', 'Bobo',            'Tidur',         'Duduk',         'Lari',           'Belajar'),
  soal('Bahasa Sunda', 'Nginum',          'Minum',         'Makan',         'Jalan',          'Menulis'),
  soal('Bahasa Sunda', 'Wilujeng wengi',  'Selamat malam', 'Selamat pagi',  'Selamat datang', 'Sampai jumpa', true),
  soal('Bahasa Sunda', 'Sakola',          'Sekolah',       'Rumah',         'Buku',           'Pasar'),
  soal('Bahasa Sunda', 'Hatur nuhun',     'Terima kasih',  'Maaf',          'Tolong',         'Selamat datang'),
  soal('Bahasa Sunda', 'Lumpat',          'Lompat',        'Duduk',         'Menulis',        'Tidur',        true),
  soal('Bahasa Sunda', 'Cai',             'Air',           'Nasi',          'Buku',           'Rumah'),

  // Bahasa Madura
  soal('Bahasa Madura', 'Bhunten',   'Maaf',   'Tolong',    'Cepat',  'Pulang'),
  soal('Bahasa Madura', 'Engghi',    'Iya',    'Tidak',     'Duduk',  'Tidur'),
  soal('Bahasa Madura', 'Abhantal',  'Bantal', 'Kursi',     'Lemari', 'Piring',  true),
  soal('Bahasa Madura', 'Ngakan',    'Makan',  'Tidur',     'Duduk',  'Minum'),
  soal('Bahasa Madura', "Bede'",     'Ada',    'Tidak ada', 'Tidur',  'Jalan'),
  soal('Bahasa Madura', "Ta'",       'Tidak',  'Ya',        'Cepat',  'Diam',    true),
  soal('Bahasa Madura', 'Ajem',      'Dingin', 'Panas',     'Cepat',  'Besar'),
  soal('Bahasa Madura', "Rampa'",    'Ramai',  'Rumah',     'Jalan',  'Sekolah'),
  soal('Bahasa Madura', 'Sossa',     'Susu',   'Air',       'Api',    'Batu',    true),
  soal('Bahasa Madura', "Engko'",    'Saya',   'Kamu',      'Dia',    'Mereka'),

  // Bahasa Betawi
  soal('Bahasa Betawi', 'Kagak',     'Tidak',     'Cepat',      'Iya',     'Lapar'),
  soal('Bahasa Betawi', 'Ane',       'Saya',      'Kamu',       'Dia',     'Mereka'),
  soal('Bahasa Betawi', 'Ente',      'Kamu',      'Saya',       'Dia',     'Mereka',  true),
  soal('Bahasa Betawi', 'Babeh',     'Ayah',      'Ibu',        'Kakak',   'Adik'),
  soal('Bahasa Betawi', 'Nyok',      'Ayo',       'Diam',       'Duduk',   'Tidur'),
  soal('Bahasa Betawi', 'Ngacir',    'Lari',      'Tidur',      'Belajar', 'Duduk',   true),
  soal('Bahasa Betawi', 'Bocah',     'Anak',      'Guru',       'Polisi',  'Pedagang'),
  soal('Bahasa Betawi', 'Duit',      'Uang',      'Buku',       'Rumah',   'Sekolah'),
  soal('Bahasa Betawi', 'Begimane', 'Bagaimana', 'Kapan',      'Siapa',   'Di mana', true),
  soal('Bahasa Betawi', 'Kite',      'Saya/Kita', 'Mereka',     'Kamu',    'Dia'),

  // ── PULAU KALIMANTAN ───────────────────────────────────────────────────────

  // Bahasa Melayu
  soal('Bahasa Melayu', 'Awak',   'Kamu',   'Saya',    'Dia',     'Mereka'),
  soal('Bahasa Melayu', 'Makan',  'Makan',  'Tidur',   'Duduk',   'Minum'),
  soal('Bahasa Melayu', 'Cakap',  'Bicara', 'Diam',    'Tidur',   'Duduk',   true),
  soal('Bahasa Melayu', 'Bubur',  'Bubur',  'Sup',     'Nasi',    'Roti'),
  soal('Bahasa Melayu', 'Laju',   'Cepat',  'Lambat',  'Diam',    'Duduk'),
  soal('Bahasa Melayu', 'Budak',  'Anak',   'Guru',    'Polisi',  'Orang tua', true),
  soal('Bahasa Melayu', 'Kawan',  'Teman',  'Musuh',   'Tetangga','Saudara'),
  soal('Bahasa Melayu', 'Lapar',  'Lapar',  'Haus',    'Kenyang', 'Sedih'),
  soal('Bahasa Melayu', 'Cantik', 'Cantik', 'Jelek',   'Tinggi',  'Pendek',  true),
  soal('Bahasa Melayu', 'Rumah',  'Rumah',  'Sekolah', 'Jalan',   'Pasar'),

  // Bahasa Banjar
  soal('Bahasa Banjar', 'Ulun',       'Saya',        'Kamu',       'Dia',       'Mereka'),
  soal('Bahasa Banjar', 'Pian',       'Kamu',        'Saya',       'Dia',       'Mereka'),
  soal('Bahasa Banjar', 'Handak',     'Mau',         'Pergi',      'Duduk',     'Tidur',   true),
  soal('Bahasa Banjar', 'Bulik',      'Pulang',      'Datang',     'Berlari',   'Belajar'),
  soal('Bahasa Banjar', 'Wadah',      'Tempat',      'Rumah',      'Sekolah',   'Buku'),
  soal('Bahasa Banjar', 'Kada',       'Tidak',       'Ya',         'Cepat',     'Diam',    true),
  soal('Bahasa Banjar', 'Uma',        'Rumah',       'Sekolah',    'Jalan',     'Pasar'),
  soal('Bahasa Banjar', 'Banyu',      'Air',         'Api',        'Tanah',     'Angin'),
  soal('Bahasa Banjar', 'Kakanakan',  'Anak-anak',   'Orang tua', 'Guru',      'Tetangga', true),
  soal('Bahasa Banjar', 'Guring',     'Tidur',       'Duduk',      'Belajar',   'Berjalan'),

  // Bahasa Lundayeh
  soal('Bahasa Lundayeh', 'Aken',  'Saya',   'Kamu',    'Dia',    'Mereka'),
  soal('Bahasa Lundayeh', 'Ngaan', 'Makan',  'Tidur',   'Duduk',  'Minum'),
  soal('Bahasa Lundayeh', 'Telu',  'Tiga',   'Dua',     'Empat',  'Lima',   true),
  soal('Bahasa Lundayeh', 'Luba',  'Besar',  'Rumah',   'Kecil',  'Cepat'),
  soal('Bahasa Lundayeh', 'Yaken', 'Kamu',   'Saya',    'Dia',    'Mereka'),
  soal('Bahasa Lundayeh', 'Matai', 'Mata',   'Hidung',  'Telinga','Mulut',  true),
  soal('Bahasa Lundayeh', 'Utan',  'Hutan',  'Sungai',  'Gunung', 'Laut'),
  soal('Bahasa Lundayeh', 'Ngiu',  'Minum',  'Makan',   'Duduk',  'Tidur'),
  soal('Bahasa Lundayeh', 'Lun',   'Orang',  'Rumah',   'Jalan',  'Guru',  true),
  soal('Bahasa Lundayeh', 'Tepu',  'Api',    'Air',     'Batu',   'Angin'),

  // Bahasa Ot Danum
  soal('Bahasa Ot Danum', 'Akuh',   'Saya',        'Kamu',    'Dia',    'Mereka'),
  soal('Bahasa Ot Danum', 'Danum',  'Air',         'Api',     'Batu',   'Angin'),
  soal('Bahasa Ot Danum', 'Tatah',  'Jalan',       'Tidur',   'Makan',  'Duduk',  true),
  soal('Bahasa Ot Danum', 'Huma',   'Rumah',       'Sekolah', 'Sungai', 'Kebun'),
  soal('Bahasa Ot Danum', 'Uwei',   'Rotan',       'Kayu',    'Batu',   'Air'),
  soal('Bahasa Ot Danum', 'Nyamai', 'Enak',        'Pahit',   'Asam',   'Pedas',  true),
  soal('Bahasa Ot Danum', 'Tewu',   'Tebu',        'Jagung',  'Padi',   'Kelapa'),
  soal('Bahasa Ot Danum', 'Sungei', 'Sungai',      'Gunung',  'Laut',   'Sawah'),
  soal('Bahasa Ot Danum', 'Bawi',   'Perempuan',   'Laki-laki','Anak',  'Guru',   true),
  soal('Bahasa Ot Danum', 'Awu',    'Api',         'Air',     'Batu',   'Kayu'),

  // ── PULAU SUMATERA ─────────────────────────────────────────────────────────

  // Bahasa Minangkabau
  soal('Bahasa Minangkabau', 'Ambo',       'Saya',         'Kamu',         'Dia',          'Mereka'),
  soal('Bahasa Minangkabau', 'Pai',        'Pergi',        'Tidur',        'Duduk',        'Minum'),
  soal('Bahasa Minangkabau', 'Lamak',      'Enak',         'Asam',         'Pedas',        'Pahit',        true),
  soal('Bahasa Minangkabau', 'Uni',        'Kakak perempuan','Adik laki-laki','Ayah',       'Teman'),
  soal('Bahasa Minangkabau', 'Apo kaba?',  'Apa kabar?',   'Mau ke mana?', 'Selamat malam','Terima kasih'),
  soal('Bahasa Minangkabau', 'Denai',      'Saya',         'Kamu',         'Rumah',        'Jalan',        true),
  soal('Bahasa Minangkabau', 'Bisuak',     'Besok',        'Kemarin',      'Hari ini',     'Sekarang'),
  soal('Bahasa Minangkabau', 'Lah lamo',   'Sudah lama',   'Baru datang',  'Sangat cepat', 'Sangat dingin'),
  soal('Bahasa Minangkabau', 'Urang',      'Orang',        'Rumah',        'Jalan',        'Sekolah',      true),
  soal('Bahasa Minangkabau', 'Mato',       'Mata',         'Telinga',      'Hidung',       'Mulut'),

  // Bahasa Rejang
  soal('Bahasa Rejang', 'Keme',   'Kamu',       'Saya',       'Dia',        'Mereka'),
  soal('Bahasa Rejang', 'Mangan', 'Makan',      'Tidur',      'Duduk',      'Minum'),
  soal('Bahasa Rejang', 'Tuwei',  'Tua',        'Muda',       'Cepat',      'Besar',  true),
  soal('Bahasa Rejang', 'Bebai',  'Perempuan',  'Rumah',      'Sungai',     'Sekolah'),
  soal('Bahasa Rejang', 'Anok',   'Anak',       'Ayah',       'Guru',       'Teman'),
  soal('Bahasa Rejang', 'Mulea',  'Pulang',     'Tidur',      'Belajar',    'Berjalan', true),
  soal('Bahasa Rejang', 'Ine',    'Ibu',        'Ayah',       'Kakak',      'Guru'),
  soal('Bahasa Rejang', 'Ulak',   'Sungai',     'Gunung',     'Laut',       'Sawah'),
  soal('Bahasa Rejang', 'Matai',  'Mata',       'Telinga',    'Hidung',     'Mulut',  true),
  soal('Bahasa Rejang', 'Beneu',  'Benar',      'Salah',      'Cepat',      'Lambat'),

  // Bahasa Lampung
  soal('Bahasa Lampung', 'Api kabar?', 'Apa kabar?',     'Mau makan?',  'Selamat pagi', 'Siapa kamu?'),
  soal('Bahasa Lampung', 'Nyak',       'Saya',           'Kamu',        'Dia',          'Mereka'),
  soal('Bahasa Lampung', 'Mengan',     'Makan',          'Minum',       'Tidur',        'Duduk',   true),
  soal('Bahasa Lampung', 'Wawai',      'Anak perempuan', 'Anak laki-laki','Guru',       'Ibu'),
  soal('Bahasa Lampung', 'Lunik',      'Kecil',          'Besar',       'Cepat',        'Lambat'),
  soal('Bahasa Lampung', 'Bingi',      'Malam',          'Pagi',        'Siang',        'Sore',    true),
  soal('Bahasa Lampung', 'Ghadu',      'Hari esok',      'Besar',       'Panas',        'Cepat'),
  soal('Bahasa Lampung', 'Numpang',    'Menumpang',      'Duduk',       'Bermain',      'Menulis'),
  soal('Bahasa Lampung', 'Tiyuh',      'Desa',           'Kota',        'Pasar',        'Jalan',   true),
  soal('Bahasa Lampung', 'Cawa',       'Bicara',         'Berlari',     'Memasak',      'Tidur'),

  // Bahasa Aceh
  soal('Bahasa Aceh', 'Lon',       'Saya',     'Kamu',       'Dia',    'Mereka'),
  soal('Bahasa Aceh', 'Peu haba?', 'Apa kabar?','Mau makan?','Selamat malam','Siapa kamu?'),
  soal('Bahasa Aceh', 'Makmue',    'Kaya',     'Miskin',     'Cepat',  'Panas',   true),
  soal('Bahasa Aceh', 'Kupi',      'Kopi',     'Teh',        'Susu',   'Air'),
  soal('Bahasa Aceh', 'Jak',       'Pergi',    'Duduk',      'Tidur',  'Belajar'),
  soal('Bahasa Aceh', 'Aneuk',     'Anak',     'Ayah',       'Guru',   'Teman',   true),
  soal('Bahasa Aceh', 'Gopnyan',   'Dia',      'Saya',       'Kamu',   'Mereka'),
  soal('Bahasa Aceh', 'Rumoh',     'Rumah',    'Sekolah',    'Jalan',  'Pasar'),
  soal('Bahasa Aceh', 'Beudoh',    'Bangun',   'Tidur',      'Duduk',  'Makan',   true),
  soal('Bahasa Aceh', 'Pajan',     'Kapan',    'Di mana',    'Siapa',  'Mengapa'),

  // ── PULAU PAPUA ────────────────────────────────────────────────────────────

  // Bahasa Asmat
  soal('Bahasa Asmat', 'Emen',     'Saya',       'Kamu',   'Dia',    'Mereka'),
  soal('Bahasa Asmat', 'Apo',      'Air',        'Api',    'Batu',   'Angin'),
  soal('Bahasa Asmat', 'Wowipits', 'Matahari',   'Rumah',  'Sungai', 'Gunung',  true),
  soal('Bahasa Asmat', 'Fum',      'Api',        'Air',    'Batu',   'Angin'),
  soal('Bahasa Asmat', 'Ci',       'Kayu',       'Batu',   'Air',    'Tanah'),
  soal('Bahasa Asmat', 'Man',      'Makan',      'Tidur',  'Duduk',  'Berjalan', true),
  soal('Bahasa Asmat', 'Atsj',     'Pohon',      'Laut',   'Burung', 'Jalan'),
  soal('Bahasa Asmat', 'Oc',       'Air',        'Api',    'Tanah',  'Angin'),
  soal('Bahasa Asmat', 'Jipae',    'Perahu',     'Rumah',  'Jalan',  'Pohon',   true),
  soal('Bahasa Asmat', 'Tewer',    'Batu',       'Pasir',  'Lumpur', 'Kayu'),

  // Bahasa Mee
  soal('Bahasa Mee', 'Anii',  'Saya',    'Kamu',   'Dia',    'Mereka'),
  soal('Bahasa Mee', 'Uwo',   'Air',     'Api',    'Batu',   'Angin'),
  soal('Bahasa Mee', 'Ena',   'Makan',   'Tidur',  'Duduk',  'Berjalan', true),
  soal('Bahasa Mee', 'Baa',   'Babi',    'Rumah',  'Sungai', 'Gunung'),
  soal('Bahasa Mee', 'Mote',  'Burung',  'Ikan',   'Ayam',   'Kucing'),
  soal('Bahasa Mee', 'Dimi',  'Api',     'Air',    'Batu',   'Angin',   true),
  soal('Bahasa Mee', 'Mogo',  'Gunung',  'Laut',   'Sawah',  'Jalan'),
  soal('Bahasa Mee', 'Kidi',  'Mata',    'Telinga','Hidung', 'Mulut'),
  soal('Bahasa Mee', 'Uti',   'Jalan',   'Tidur',  'Duduk',  'Minum',   true),
  soal('Bahasa Mee', 'Ekina', 'Ikan',    'Burung', 'Ayam',   'Kucing'),

  // Bahasa Dani
  soal('Bahasa Dani', 'Nggama', 'Saya',    'Kamu',   'Dia',    'Mereka'),
  soal('Bahasa Dani', 'Wam',    'Babi',    'Ayam',   'Burung', 'Ikan'),
  soal('Bahasa Dani', 'Hepuru', 'Rumah',   'Sekolah','Sungai', 'Pasar',  true),
  soal('Bahasa Dani', 'Nogo',   'Air',     'Api',    'Batu',   'Angin'),
  soal('Bahasa Dani', 'Eke',    'Matahari','Bulan',  'Bintang','Awan'),
  soal('Bahasa Dani', 'Wene',   'Jalan',   'Duduk',  'Tidur',  'Makan',  true),
  soal('Bahasa Dani', 'Muli',   'Gunung',  'Laut',   'Sawah',  'Hutan'),
  soal('Bahasa Dani', 'Kwe',    'Api',     'Air',    'Batu',   'Kayu'),
  soal('Bahasa Dani', 'Ndin',   'Burung',  'Ikan',   'Ayam',   'Kucing', true),
  soal('Bahasa Dani', 'Owa',    'Sungai',  'Jalan',  'Rumah',  'Danau'),

  // Bahasa Kamoro
  soal('Bahasa Kamoro', 'Nau',  'Saya',    'Kamu',   'Dia',    'Mereka'),
  soal('Bahasa Kamoro', 'Yamo', 'Rumah',   'Sekolah','Sungai', 'Pasar'),
  soal('Bahasa Kamoro', 'Kamo', 'Air',     'Api',    'Batu',   'Angin',  true),
  soal('Bahasa Kamoro', 'Mii',  'Makan',   'Tidur',  'Duduk',  'Minum'),
  soal('Bahasa Kamoro', 'Turi', 'Pohon',   'Batu',   'Air',    'Gunung'),
  soal('Bahasa Kamoro', 'Paka', 'Jalan',   'Duduk',  'Tidur',  'Bermain', true),
  soal('Bahasa Kamoro', 'Waki', 'Ikan',    'Burung', 'Ayam',   'Kucing'),
  soal('Bahasa Kamoro', 'Uta',  'Api',     'Air',    'Batu',   'Kayu'),
  soal('Bahasa Kamoro', 'Maro', 'Sungai',  'Gunung', 'Laut',   'Sawah',  true),
  soal('Bahasa Kamoro', 'Kii',  'Mata',    'Telinga','Hidung', 'Mulut'),

  // ── PULAU SULAWESI ─────────────────────────────────────────────────────────

  // Bahasa Bugis
  soal('Bahasa Bugis', 'Iyya',    'Iya',     'Tidak',   'Cepat',   'Pergi'),
  soal('Bahasa Bugis', 'Tabe',    'Permisi', 'Duduk',   'Tidur',   'Belajar'),
  soal('Bahasa Bugis', 'Manre',   'Makan',   'Tidur',   'Minum',   'Duduk',   true),
  soal('Bahasa Bugis', 'Lopi',    'Perahu',  'Mobil',   'Rumah',   'Buku'),
  soal('Bahasa Bugis', 'Melo',    'Mau',     'Pergi',   'Duduk',   'Tidur'),
  soal('Bahasa Bugis', "Ana'",    'Anak',    'Ayah',    'Kakak',   'Guru',    true),
  soal('Bahasa Bugis', 'Pole',    'Pulang',  'Datang',  'Tidur',   'Jalan'),
  soal('Bahasa Bugis', 'Sedding', 'Sedih',   'Senang',  'Marah',   'Takut'),
  soal('Bahasa Bugis', 'Cemme',   'Mandi',   'Tidur',   'Duduk',   'Belajar', true),
  soal('Bahasa Bugis', 'Bosi',    'Besi',    'Air',     'Batu',    'Api'),

  // Bahasa Makassar
  soal('Bahasa Makassar', 'Apa kareba?', 'Apa kabar?',  'Mau makan?', 'Selamat pagi', 'Siapa kamu?'),
  soal('Bahasa Makassar', 'Iye',         'Iya',         'Tidak',      'Cepat',        'Pergi'),
  soal('Bahasa Makassar', 'Jappa',       'Jalan',       'Duduk',      'Tidur',        'Makan',   true),
  soal('Bahasa Makassar', 'Balla',       'Rumah',       'Sekolah',    'Jalan',        'Pasar'),
  soal('Bahasa Makassar', "Bura'ne",     'Laki-laki',   'Perempuan',  'Anak',         'Guru'),
  soal('Bahasa Makassar', 'Amma',        'Ibu',         'Ayah',       'Kakak',        'Teman',   true),
  soal('Bahasa Makassar', 'Tedong',      'Kerbau',      'Kuda',       'Ayam',         'Ikan'),
  soal('Bahasa Makassar', 'Nginung',     'Minum',       'Makan',      'Tidur',        'Bermain'),
  soal('Bahasa Makassar', 'Battu',       'Batu',        'Kayu',       'Air',          'Api',     true),
  soal('Bahasa Makassar', 'Lino',        'Dunia',       'Laut',       'Gunung',       'Sungai'),

  // Bahasa Gorontalo
  soal('Bahasa Gorontalo', "Wa'u",      'Saya',   'Kamu',   'Dia',    'Mereka'),
  soal('Bahasa Gorontalo', 'Mohuliyo',  'Pulang', 'Tidur',  'Duduk',  'Belajar'),
  soal('Bahasa Gorontalo', 'Binthe',    'Jagung', 'Padi',   'Pisang', 'Kelapa',  true),
  soal('Bahasa Gorontalo', 'Delo',      'Air',    'Api',    'Batu',   'Angin'),
  soal('Bahasa Gorontalo', 'Hulawa',    'Emas',   'Perak',  'Besi',   'Batu'),
  soal('Bahasa Gorontalo', 'Taluhu',    'Air',    'Laut',   'Sawah',  'Gunung',  true),
  soal('Bahasa Gorontalo', "Moputi'o",  'Putih',  'Hitam',  'Merah',  'Hijau'),
  soal('Bahasa Gorontalo', 'Mongodi',   'Tidur',  'Makan',  'Jalan',  'Belajar'),
  soal('Bahasa Gorontalo', 'Tiyo',      'Tidak',  'Iya',    'Cepat',  'Lambat',  true),
  soal('Bahasa Gorontalo', 'Hiyambango','Besar',  'Kecil',  'Cepat',  'Lambat'),

  // Bahasa Minahasa
  soal('Bahasa Minahasa', 'Kita',     'Saya',         'Kamu',    'Dia',     'Mereka'),
  soal('Bahasa Minahasa', 'Mange',    'Pergi',        'Duduk',   'Tidur',   'Belajar'),
  soal('Bahasa Minahasa', 'Oci',      'Kucing',       'Burung',  'Ikan',    'Ayam',          true),
  soal('Bahasa Minahasa', 'Kawok',    'Tikus hutan',  'Kelinci', 'Kucing',  'Anjing'),
  soal('Bahasa Minahasa', 'Teles',    'Licin',        'Kasar',   'Cepat',   'Lambat'),
  soal('Bahasa Minahasa', 'Wale',     'Rumah',        'Sekolah', 'Jalan',   'Kebun',         true),
  soal('Bahasa Minahasa', 'Si Opo',   'Siapa',        'Kapan',   'Di mana', 'Mengapa'),
  soal('Bahasa Minahasa', 'Minu',     'Minum',        'Makan',   'Tidur',   'Duduk'),
  soal('Bahasa Minahasa', 'Rano',     'Danau',        'Sungai',  'Laut',    'Gunung',        true),
  soal('Bahasa Minahasa', 'Mapalus',  'Gotong royong','Bermain', 'Belajar', 'Tidur'),
];

const borderData = [
  {
    id: 'top1_leaderboard',
    name: 'Top 1 Leaderboard',
    assetPath: 'gambar/Border/border_top1leaderboard/screen.png',
    price: 0,
    isLimited: true,
    source: 'leaderboard_reward',
  },
];

// ══════════════════════════════════════════════════════════════════════════════
//  SEED FUNCTIONS
// ══════════════════════════════════════════════════════════════════════════════

async function seedMateri() {
  console.log('\n🌱 Seeding materi...');

  // Hapus semua dokumen materi lama yang tidak ada di daftar bahasa baru
  const validIds = materiData.map(m => m.bahasa);
  const existing = await db.collection('materi').get();
  const toDelete = existing.docs.filter(d => !validIds.includes(d.id));
  if (toDelete.length > 0) {
    const delBatch = db.batch();
    toDelete.forEach(d => delBatch.delete(d.ref));
    await delBatch.commit();
    console.log(`🗑  ${toDelete.length} materi lama dihapus: ${toDelete.map(d => d.id).join(', ')}`);
  } else {
    console.log('✔  Tidak ada materi lama yang perlu dihapus');
  }

  // Insert/update materi baru
  const batch = db.batch();
  for (const m of materiData) {
    const ref = db.collection('materi').doc(m.bahasa);
    batch.set(ref, m);
  }
  await batch.commit();
  console.log(`✅ ${materiData.length} materi berhasil disimpan`);
}

async function seedSoal() {
  console.log('\n🌱 Seeding soal...');

  // Hapus soal lama
  const existing = await db.collection('soal').get();
  if (!existing.empty) {
    const chunkDel = 400;
    for (let i = 0; i < existing.docs.length; i += chunkDel) {
      const delBatch = db.batch();
      existing.docs.slice(i, i + chunkDel).forEach(d => delBatch.delete(d.ref));
      await delBatch.commit();
    }
    console.log(`🗑  ${existing.size} soal lama dihapus`);
  }

  // Insert baru dalam batch per 400
  const chunkSize = 400;
  for (let i = 0; i < soalData.length; i += chunkSize) {
    const batch = db.batch();
    soalData.slice(i, i + chunkSize).forEach(s => {
      batch.set(db.collection('soal').doc(), s);
    });
    await batch.commit();
  }
  console.log(`✅ ${soalData.length} soal berhasil disimpan`);
}

async function seedBorders() {
  console.log('\nSeeding border reward...');

  const batch = db.batch();
  for (const border of borderData) {
    batch.set(db.collection('borders').doc(border.id), border, { merge: true });
  }
  await batch.commit();
  console.log(`${borderData.length} border reward berhasil disimpan`);
}

async function main() {
  try {
    await seedMateri();
    await seedSoal();
    await seedBorders();
    console.log(`\n🎉 Seeding selesai! ${materiData.length} materi, ${soalData.length} soal`);
    process.exit(0);
  } catch (error) {
    console.error('\n❌ Error:', error);
    process.exit(1);
  }
}

main();
