(function () {
  'use strict';

  document.documentElement.classList.add('has-js');

  const PLAY_STORE_URL =
    'https://play.google.com/store/apps/details?id=com.cellanomadigital.smart_tes_iq';
  const STORAGE_LANG_KEY = 'smarttesiq_web_lang';

  const reducedMotionQuery = window.matchMedia('(prefers-reduced-motion: reduce)');
  let currentLang = localStorage.getItem(STORAGE_LANG_KEY) === 'en' ? 'en' : 'id';
  let currentFilter = 'all';
  let motionPaused = false;

  const I18N = {
    id: {
      'nav.overview': 'Ringkasan',
      'nav.flagship': 'Unggulan',
      'nav.instruments': 'Instrumen',
      'nav.architecture': 'Arsitektur',
      'nav.verify': 'Verifikasi',
      'nav.support': 'Dukungan',
      'nav.cta': 'Google Play',
      'hero.status': 'TERSEDIA DI GOOGLE PLAY · ANDROID & CLOUD SYNC',
      'hero.spec': 'SMART TES IQ · v2.3.8 · GEMINI AI',
      'hero.eyebrow': 'CELLANOMA DIGITAL · SMART TES IQ & ASAH OTAK AI',
      'hero.title1': 'UKUR POTENSI',
      'hero.title2': 'MELAMPAUI ANGKA',
      'hero.lead':
        'Platform asesmen kognitif dan latihan otak terstruktur dengan <strong>analisa AI Gemini</strong>, <strong>Tantangan IQ Harian</strong>, <strong>5 mini-game asah otak</strong>, dan <strong>sertifikat IQ PRO ber-QR verifikasi online</strong>.',
      'hero.ctaPrimary': 'Unduh di Play Store',
      'hero.ctaSecondary': 'Verifikasi Sertifikat',
      'hero.scrollCue': 'Gulir untuk menjelajah',
      'ledger.instruments': 'Modul Tes & Asah Otak',
      'ledger.proModules': 'Sub-Tes IQ PRO Komprehensif',
      'ledger.dailyQuestions': 'Soal Tantangan IQ Harian',
      'ledger.sync': 'Cloud Sync & Verifikasi QR',
      'flagship.eyebrow': '01 · RILIS UNGGULAN',
      'flagship.titleStart': 'ARSITEKTUR ASESMEN',
      'flagship.titleAccent': 'PRESISI & TERVERIFIKASI',
      'flagship.subcopy':
        'Dua fitur inti terbaru menyatukan evaluasi psikometri 5 modul dengan kredensial digital anti-pemalsuan serta arena latihan harian kompetitif.',
      'flagship.one.badge': 'PRO 01 · QR VERIFIED',
      'flagship.one.kickerType': 'SERTIFIKAT IQ PRO',
      'flagship.one.kickerVer': '5 MODUL · PDF & PNG',
      'flagship.one.title': 'Tes IQ Komprehensif PRO & Portal Verifikasi QR',
      'flagship.one.desc':
        'Menguji 5 dimensi kognitif (Analogi Verbal, Deret Angka, Penalaran Logis, Spasial Gambar, dan Klasifikasi Gambar) secara berurutan, lalu menerbitkan sertifikat PDF/PNG dengan QR Code yang terhubung langsung ke basis data server.',
      'flagship.one.k1': 'Instrumen',
      'flagship.one.v1': '5 Modul Kognitif PRO',
      'flagship.one.k2': 'Analisa AI',
      'flagship.one.v2': 'Gemini AI Mendalam',
      'flagship.one.k3': 'Format Output',
      'flagship.one.v3': 'Sertifikat PDF & PNG',
      'flagship.one.k4': 'Validasi',
      'flagship.one.v4': 'Portal /verify/{kode}',
      'flagship.one.btnPrimary': 'Cek Portal Verifikasi',
      'flagship.one.btnSecondary': 'Inspeksi Spesifikasi',
      'flagship.two.badge': 'LIVE 02 · ARENA HARIAN',
      'flagship.two.kickerType': 'TANTANGAN HARIAN & ASAH OTAK',
      'flagship.two.kickerVer': '30 SOAL · TOP 50 LEADERBOARD',
      'flagship.two.title': 'Tantangan IQ Harian & 5 Gim Latihan Kognitif',
      'flagship.two.desc':
        'Satu set 30 soal campuran baru setiap hari dengan peringkat kecepatan dan ketepatan global, dilengkapi 5 gim latihan otak (Sudoku 9x9, Math Rush, Stroop, Anagram, Memory Match) yang mencatat rekor tertinggi.',
      'flagship.two.k1': 'Tantangan',
      'flagship.two.v1': '30 Soal Campuran / Hari',
      'flagship.two.k2': 'Mini-Game',
      'flagship.two.v2': '5 Gim Asah Otak',
      'flagship.two.k3': 'Peringkat',
      'flagship.two.v3': 'Top IQ & Top 50 Global',
      'flagship.two.k4': 'Evaluasi',
      'flagship.two.v4': 'Ringkasan AI 300 Kata',
      'flagship.two.btnPrimary': 'Mainkan di Android',
      'flagship.two.btnSecondary': 'Inspeksi Arena',
      'kinetic.eyebrow': 'SPEKTRUM MODUL & TEKNOLOGI',
      'kinetic.summary':
        'Menyatukan <strong>Flutter & SQLite</strong> di perangkat pengguna, <strong>Laravel Sanctum & MySQL</strong> untuk sinkronisasi cloud, serta <strong>Google Gemini API</strong> untuk rangkuman kognitif dan karakter yang personal.',
      'kinetic.cta': 'Buka Portal Verifikasi',
      'motion.pause': 'Pause Motion',
      'motion.resume': 'Resume Motion',
      'inst.eyebrow': '02 · ARSIP INSTRUMEN',
      'inst.titleStart': 'KATALOG TES &',
      'inst.titleAccent': 'MODUL ASAH OTAK',
      'inst.subcopy':
        'Jelajahi 10 instrumen inti mulai dari tes kognitif gratis, tes karakter & kepribadian, hingga paket PRO dan arena permainan otak.',
      'inst.rollerLabel': 'SOROTAN MODUL UTAMA · GESER ATAU SERET',
      'inst.prev': 'PREV',
      'inst.next': 'NEXT',
      'inst.filterAll': 'Semua (10)',
      'inst.filterCog': 'Kognitif & IQ (4)',
      'inst.filterPers': 'Kepribadian & Karier (4)',
      'inst.filterArena': 'Asah Otak & AI (2)',
      'inst.btnInspect': 'Rincian Modul',
      'ops.title': 'TABEL MATRIKS INSTRUMEN & CAKUPAN PLATFORM',
      'ops.link': 'VERIFIKASI SERTIFIKAT PRO',
      'ops.th1': 'ID',
      'ops.th2': 'INSTRUMEN / MODUL',
      'ops.th3': 'CAKUPAN & MEKANISME',
      'ops.th4': 'TARGET SISTEM',
      'ops.th5': 'AKSES',
      'cap.eyebrow': '03 · ARSITEKTUR SISTEM',
      'cap.titleStart': 'ENAM PILAR',
      'cap.titleAccent': 'TEKNOLOGI SMART TES IQ',
      'cap.subcopy':
        'Dibangun agar responsif secara lokal di perangkat, aman saat sinkronisasi lintas perangkat, dan terukur dari sisi skor maupun analisa AI.',
      'cap.c1.num': '01',
      'cap.c1.cat': 'ASESMEN KOGNITIF',
      'cap.c1.title': 'Tes Reguler & PRO Terstruktur',
      'cap.c1.desc':
        'Mengukur penalaran verbal, numerik, logika deduktif, rotasi spasial, dan klasifikasi pola visual dengan penghitungan skor otomatis.',
      'cap.c1.l1': '5 Instrumen Kognitif Reguler Gratis',
      'cap.c1.l2': '5 Modul Beruntun Paket IQ PRO',
      'cap.c1.l3': 'Grafik Progres Skor Historis',
      'cap.c2.num': '02',
      'cap.c2.cat': 'KARAKTER & MINAT',
      'cap.c2.title': 'Profil Kepribadian Multidimensi',
      'cap.c2.desc':
        'Menggali gaya belajar VAK, minat karier RIASEC, tipe MBTI, proyeksi gambar Wartegg, hingga kecerdasan emosional EQ dan spiritual SQ.',
      'cap.c2.l1': 'VAK 30 Soal · RIASEC 50 Soal · MBTI 40 Soal',
      'cap.c2.l2': 'Kanvas Gambar Digital Wartegg 8 Kotak',
      'cap.c2.l3': 'Asesmen EQ & SQ Berbasis Analisa AI',
      'cap.c3.num': '03',
      'cap.c3.cat': 'GEMINI AI',
      'cap.c3.title': 'Analisa Holistik & Konsultan Chat AI',
      'cap.c3.desc':
        'Hasil tes digabungkan menjadi konteks personal bagi konsultan AI untuk memberi rekomendasi belajar, kekuatan kognitif, dan arah karier.',
      'cap.c3.l1': 'Rangkuman Holistik Lintas Skor Tes',
      'cap.c3.l2': 'Mekanisme Retry Jika Koneksi Terputus',
      'cap.c3.l3': 'Riwayat Obrolan Tersinkronisasi',
      'cap.c4.num': '04',
      'cap.c4.cat': 'SERTIFIKASI QR',
      'cap.c4.title': 'Kredensial PDF/PNG & Portal Publik',
      'cap.c4.desc':
        'Setiap sesi IQ PRO yang selesai menerbitkan kode unik terenkripsi beserta QR Code untuk dicek keasliannya secara terbuka di web.',
      'cap.c4.l1': 'Format Ekspor PDF & PNG Siap Bagikan',
      'cap.c4.l2': 'Tanda Tangan Digital Peserta',
      'cap.c4.l3': 'Validasi Langsung di /verify/{kode}',
      'cap.c5.num': '05',
      'cap.c5.cat': 'CLOUD & KEAMANAN',
      'cap.c5.title': 'Google Sign-In & Sinkronisasi Monoton',
      'cap.c5.desc':
        'Rekam jejak tes, skor gim, chat AI, dan saldo kredit disimpan aman via Laravel Sanctum dengan sistem saldo anti-duplikasi.',
      'cap.c5.l1': 'Otentikasi Google & Firebase Auth',
      'cap.c5.l2': 'Pemulihan Transaksi Tertunda Google Play',
      'cap.c5.l3': 'Kendali Penuh Hapus Chat & Hapus Akun',
      'cap.c6.num': '06',
      'cap.c6.cat': 'ARENA HARIAN',
      'cap.c6.title': 'Kompetisi Harian & 5 Gim Latihan',
      'cap.c6.desc':
        'Menjaga ketajaman logika harian lewat tantangan terukur 30 soal dan papan peringkat Top IQ serta Top 50 Asah Otak.',
      'cap.c6.l1': 'Sudoku 9x9, Math Rush, Stroop, Anagram, Memory',
      'cap.c6.l2': 'Leaderboard Harian, Reguler, PRO & Gim',
      'cap.c6.l3': 'Antarmuka Dua Bahasa (Indonesia & English)',
      'tier.one.eyebrow': 'TINGKAT 01 · GRATIS',
      'tier.one.name': 'Tes Reguler & Asah Otak',
      'tier.one.price': 'Rp 0 / Gratis',
      'tier.one.desc':
        'Akses langsung ke 8 instrumen reguler, Tantangan IQ Harian, seluruh 5 gim Asah Otak, dan papan peringkat global.',
      'tier.one.p1': '5 Tes Kognitif Dasar + VAK + RIASEC + MBTI',
      'tier.one.p2': 'Tantangan IQ Harian & Leaderboard',
      'tier.one.p3': '5 Mini-Game Asah Otak Tanpa Batas',
      'tier.one.cta': 'Unduh Gratis di Play Store',
      'tier.two.eyebrow': 'TINGKAT 02 · PAKET IQ PRO',
      'tier.two.name': '10x Kuota Tes IQ PRO',
      'tier.two.price': 'Rp 10.000',
      'tier.two.desc':
        'Paket kuota premium via Google Play Billing untuk membuka evaluasi psikometri 5 modul berstandar tinggi dan sertifikat QR.',
      'tier.two.p1': '10 Sesi Penuh Tes IQ Komprehensif PRO',
      'tier.two.p2': 'Sertifikat PDF/PNG dengan QR Verifikasi',
      'tier.two.p3': 'Analisa Kognitif Gemini AI Mendalam',
      'tier.two.cta': 'Beli Paket di Aplikasi',
      'tier.three.eyebrow': 'TINGKAT 03 · KREDIT KHUSUS',
      'tier.three.name': 'Kredit Wartegg & EQ/SQ',
      'tier.three.price': 'Mulai Rp 3.000',
      'tier.three.desc':
        'Paket kredit terpisah untuk kebutuhan asesmen proyeksi gambar Wartegg dan analisa kecerdasan emosional serta spiritual.',
      'tier.three.p1': '5x Kredit EQ / SQ Analisa AI (Rp 3.000*)',
      'tier.three.p2': '5x Kredit Tes Proyeksi Wartegg (Rp 7.000*)',
      'tier.three.p3': '*Harga Play Store belum termasuk PPN',
      'tier.three.cta': 'Cek Sertifikat Anda',
      'ver.eyebrow': '04 · SISTEM KREDENSIAL DIGITAL',
      'ver.titleStart': 'ALUR VERIFIKASI',
      'ver.titleAccent': 'SERTIFIKAT IQ PRO',
      'ver.subcopy':
        'Setiap sertifikat yang diterbitkan oleh modul IQ PRO tercatat di server agar keaslian skor dan rincian 5 sub-tes dapat diverifikasi kapan saja.',
      'ver.s1.step': 'TAHAP 01 · TES PRO',
      'ver.s1.title': 'Penyelesaian 5 Modul Kognitif',
      'ver.s1.copy':
        'Peserta menyelesaikan Analogi Verbal, Deret Angka, Penalaran Logis, Spasial Gambar, dan Klasifikasi Gambar dalam satu sesi terkontrol.',
      'ver.s2.step': 'TAHAP 02 · PENDAFTARAN',
      'ver.s2.title': 'Penerbitan Kode Unik Server',
      'ver.s2.copy':
        'Aplikasi mendaftarkan hasil skor, kategori IQ, tanggal tes, dan akurasi per modul ke endpoint /api/certificates/issue untuk memperoleh kode STIQ.',
      'ver.s3.step': 'TAHAP 03 · EKSPOR',
      'ver.s3.title': 'Render Sertifikat PDF / PNG Ber-QR',
      'ver.s3.copy':
        'Dokumen sertifikat resmi dibuat lengkap dengan tanda tangan peserta dan QR Code yang mengarah langsung ke URL verifikasi publik.',
      'ver.s4.step': 'TAHAP 04 · VALIDASI',
      'ver.s4.title': 'Pemeriksaan Instan di Portal Web',
      'ver.s4.copy':
        'Siapa pun dapat memindai QR Code atau memasukkan kode STIQ di halaman /verify untuk mencocokkan nama, skor, dan rincian sub-tes.',
      'ver.cardEyebrow': 'PEMERIKSAAN LANGSUNG',
      'ver.cardTitle': 'Verifikasi Kode Sertifikat',
      'ver.cardDesc':
        'Masukkan nomor sertifikat (contoh format: STIQ-261214-8K4MP) untuk membuka arsip resmi pada basis data Smart Tes IQ.',
      'ver.inputLabel': 'Nomor / Kode Sertifikat',
      'ver.inputPlaceholder': 'STIQ-XXXXXX-XXXXX',
      'ver.submit': 'Periksa Sertifikat Sekarang',
      'ver.m1k': 'Endpoint Verifikasi',
      'ver.m1v': '/verify/{code}',
      'ver.m2k': 'Status Layanan',
      'ver.m2v': 'Aktif 24/7 Online',
      'disc.eyebrow': '05 · PERNYATAAN & DUKUNGAN',
      'disc.titleStart': 'BATASAN LAYANAN &',
      'disc.titleAccent': 'PUSAT PRIVASI DATA',
      'disc.subcopy':
        'Transparansi penggunaan aplikasi Smart Tes IQ, batasan klinis hasil analisa AI generatif, serta jalur resmi dukungan pengguna dan privasi.',
      'disc.l1.title': 'Bukan Diagnosa Medis atau Psikologis Resmi',
      'disc.l1.copy':
        'Aplikasi ini dirancang untuk edukasi, latihan kognitif, pengembangan diri, dan hiburan. Skor IQ, VAK, RIASEC, MBTI, EQ/SQ, dan Wartegg tidak dapat menggantikan evaluasi klinis atau psikometri resmi dari psikolog bersertifikat.',
      'disc.l2.title': 'Sifat AI Generatif (Google Gemini)',
      'disc.l2.copy':
        'Fitur analisa dan obrolan AI menggunakan model bahasa besar (LLM). Output AI bersifat informatif sebagai referensi pribadi; gunakan pertimbangan mandiri dalam menafsirkan saran belajar atau karier.',
      'disc.l3.title': 'Batasan Tanggung Jawab Pengembang',
      'disc.l3.copy':
        'Cellanoma Digital tidak bertanggung jawab atas keputusan akademis, karier, maupun kerugian material atau emosional yang diambil berdasarkan hasil simulasi tes dan percakapan di dalam aplikasi.',
      'sup.eyebrow': 'KONTAK & DOKUMEN LEGAL',
      'sup.title': 'Dukungan Pengguna Smart Tes IQ',
      'sup.k1': 'Email Dukungan',
      'sup.k2': 'Kebijakan Privasi',
      'sup.v2': 'privacy.html',
      'sup.k3': 'Penghapusan Akun',
      'sup.v3': 'penghapusan-akun.html',
      'sup.k4': 'Portal Sertifikat',
      'sup.v4': '/verify',
      'sup.k5': 'Pengembang Induk',
      'sup.v5': 'cellanoma.my.id',
      'sup.btnEmail': 'Kirim Email Dukungan',
      'sup.btnPrivacy': 'Baca Kebijakan Privasi',
      'footer.meta': 'smarttesiq.cellanoma.my.id · CELLANOMA DIGITAL',
      'footer.summary':
        'Platform Tes IQ Kognitif, Profil Kepribadian, Asah Otak Harian, dan Analisa AI Gemini untuk Android dengan sinkronisasi awan dan verifikasi sertifikat digital.',
      'footer.linksTitle': 'TAUTAN CEPAT',
      'footer.l1': 'Google Play Store',
      'footer.l2': 'Verifikasi Sertifikat',
      'footer.l3': 'Kebijakan Privasi',
      'footer.l4': 'Penghapusan Akun',
      'footer.l5': 'Studio Cellanoma Digital',
      'footer.copy': '© 2026 Cellanoma Digital. Smart Tes IQ & Asah Otak AI.',
      'drawer.brand': 'SMART TES IQ',
      'drawer.ctaPlay': 'Unduh di Play Store',
      'drawer.ctaVerify': 'Verifikasi Sertifikat',
      'modal.kickerPrefix': 'MODUL',
      'modal.highlightsTitle': 'Poin Utama & Mekanisme',
      'modal.ctaPlay': 'Buka di Google Play',
      'modal.ctaVerify': 'Buka Portal /verify',
      'modal.close': 'Tutup',
    },
    en: {
      'nav.overview': 'Overview',
      'nav.flagship': 'Flagship',
      'nav.instruments': 'Modules',
      'nav.architecture': 'Architecture',
      'nav.verify': 'Verify',
      'nav.support': 'Support',
      'nav.cta': 'Google Play',
      'hero.status': 'AVAILABLE ON GOOGLE PLAY · ANDROID & CLOUD SYNC',
      'hero.spec': 'SMART TES IQ · v2.3.8 · GEMINI AI',
      'hero.eyebrow': 'CELLANOMA DIGITAL · SMART TES IQ & AI BRAIN TRAINING',
      'hero.title1': 'MEASURE COGNITION',
      'hero.title2': 'BEYOND NUMBERS',
      'hero.lead':
        'Structured cognitive assessment and brain training platform powered by <strong>Gemini AI analysis</strong>, <strong>Daily IQ Challenge</strong>, <strong>5 cognitive mini-games</strong>, and <strong>online QR-verified PRO IQ certificates</strong>.',
      'hero.ctaPrimary': 'Get on Play Store',
      'hero.ctaSecondary': 'Verify Certificate',
      'hero.scrollCue': 'Scroll to explore',
      'ledger.instruments': 'Test & Game Modules',
      'ledger.proModules': 'PRO IQ Cognitive Sub-Tests',
      'ledger.dailyQuestions': 'Daily Challenge Questions',
      'ledger.sync': 'Cloud Sync & QR Verify',
      'flagship.eyebrow': '01 · FLAGSHIP RELEASES',
      'flagship.titleStart': 'PRECISION ASSESSMENT',
      'flagship.titleAccent': '& VERIFIED CREDENTIALS',
      'flagship.subcopy':
        'Two flagship pillars pairing a 5-module psychometric evaluation with tamper-checkable digital certificates and a competitive daily brain arena.',
      'flagship.one.badge': 'PRO 01 · QR VERIFIED',
      'flagship.one.kickerType': 'IQ PRO CREDENTIAL',
      'flagship.one.kickerVer': '5 MODULES · PDF & PNG',
      'flagship.one.title': 'Comprehensive IQ PRO Test & QR Verification Portal',
      'flagship.one.desc':
        'Evaluates 5 cognitive domains sequentially (Verbal Analogy, Number Series, Logical Reasoning, Spatial Pattern, and Figure Classification), then issues a PDF/PNG certificate with a QR code backed by server records.',
      'flagship.one.k1': 'Instrument',
      'flagship.one.v1': '5 PRO Cognitive Modules',
      'flagship.one.k2': 'AI Analysis',
      'flagship.one.v2': 'Deep Gemini AI Report',
      'flagship.one.k3': 'Export Format',
      'flagship.one.v3': 'PDF & PNG Certificate',
      'flagship.one.k4': 'Validation',
      'flagship.one.v4': 'Portal /verify/{code}',
      'flagship.one.btnPrimary': 'Open Verify Portal',
      'flagship.one.btnSecondary': 'Inspect Specs',
      'flagship.two.badge': 'LIVE 02 · DAILY ARENA',
      'flagship.two.kickerType': 'DAILY CHALLENGE & GAMES',
      'flagship.two.kickerVer': '30 QUESTIONS · TOP 50 BOARD',
      'flagship.two.title': 'Daily IQ Challenge & 5 Cognitive Training Games',
      'flagship.two.desc':
        'A fresh 30-question mixed set every day ranked by accuracy and speed, paired with 5 brain training games (Sudoku 9x9, Math Rush, Stroop, Anagram, Memory Match) that sync personal high scores.',
      'flagship.two.k1': 'Daily Set',
      'flagship.two.v1': '30 Mixed Items / Day',
      'flagship.two.k2': 'Mini-Games',
      'flagship.two.v2': '5 Brain Games',
      'flagship.two.k3': 'Rankings',
      'flagship.two.v3': 'Top IQ & Top 50 Global',
      'flagship.two.k4': 'Evaluation',
      'flagship.two.v4': '300-Word AI Insight',
      'flagship.two.btnPrimary': 'Play on Android',
      'flagship.two.btnSecondary': 'Inspect Arena',
      'kinetic.eyebrow': 'MODULE & TECHNOLOGY SPECTRUM',
      'kinetic.summary':
        'Combining <strong>Flutter & SQLite</strong> on-device responsiveness, <strong>Laravel Sanctum & MySQL</strong> for cloud sync, and <strong>Google Gemini API</strong> for tailored cognitive and personality synthesis.',
      'kinetic.cta': 'Open Verify Portal',
      'motion.pause': 'Pause Motion',
      'motion.resume': 'Resume Motion',
      'inst.eyebrow': '02 · INSTRUMENT ARCHIVE',
      'inst.titleStart': 'ASSESSMENT &',
      'inst.titleAccent': 'BRAIN TRAINING CATALOG',
      'inst.subcopy':
        'Browse 10 core modules spanning free cognitive tests, personality and career profiling, PRO certification, and daily brain games.',
      'inst.rollerLabel': 'FEATURED MODULE ROLLER · DRAG OR STEP',
      'inst.prev': 'PREV',
      'inst.next': 'NEXT',
      'inst.filterAll': 'All (10)',
      'inst.filterCog': 'Cognitive & IQ (4)',
      'inst.filterPers': 'Personality & Career (4)',
      'inst.filterArena': 'Brain Games & AI (2)',
      'inst.btnInspect': 'Module Details',
      'ops.title': 'INSTRUMENT MATRIX & PLATFORM COVERAGE',
      'ops.link': 'VERIFY PRO CERTIFICATE',
      'ops.th1': 'ID',
      'ops.th2': 'INSTRUMENT / MODULE',
      'ops.th3': 'SCOPE & MECHANICS',
      'ops.th4': 'TARGET PLATFORM',
      'ops.th5': 'ACCESS',
      'cap.eyebrow': '03 · SYSTEM ARCHITECTURE',
      'cap.titleStart': 'SIX ENGINEERING PILLARS',
      'cap.titleAccent': 'OF SMART TES IQ',
      'cap.subcopy':
        'Engineered for fast local test execution, reliable multi-device account sync, and verifiable digital credentials.',
      'cap.c1.num': '01',
      'cap.c1.cat': 'COGNITIVE ENGINE',
      'cap.c1.title': 'Structured Regular & PRO Tests',
      'cap.c1.desc':
        'Measures verbal analogy, numerical sequences, logical deduction, spatial rotation, and visual pattern classification with automated scoring.',
      'cap.c1.l1': '5 Free Regular Cognitive Tests',
      'cap.c1.l2': '5 Sequential PRO IQ Modules',
      'cap.c1.l3': 'Historical Score Progress Chart',
      'cap.c2.num': '02',
      'cap.c2.cat': 'PERSONALITY & FIT',
      'cap.c2.title': 'Multidimensional Profile Mapping',
      'cap.c2.desc':
        'Explores VAK learning style, RIASEC career interests, MBTI type, Wartegg 8-box drawing projection, plus EQ and SQ evaluations.',
      'cap.c2.l1': 'VAK 30 · RIASEC 50 · MBTI 40 Questions',
      'cap.c2.l2': 'Wartegg 8-Frame Digital Drawing Canvas',
      'cap.c2.l3': 'AI-Guided EQ & SQ Assessment',
      'cap.c3.num': '03',
      'cap.c3.cat': 'GEMINI AI',
      'cap.c3.title': 'Holistic Report & AI Consultant Chat',
      'cap.c3.desc':
        'Combines test scores into rich context so the AI consultant delivers personalized learning strategies, cognitive strengths, and career fit.',
      'cap.c3.l1': 'Cross-Test Holistic Synthesis',
      'cap.c3.l2': 'Automatic Retry on Network Drops',
      'cap.c3.l3': 'Cloud-Synced Conversation History',
      'cap.c4.num': '04',
      'cap.c4.cat': 'QR CREDENTIALS',
      'cap.c4.title': 'PDF/PNG Export & Public Web Registry',
      'cap.c4.desc':
        'Every completed IQ PRO session issues a unique server-registered code and QR code for instant public authenticity checks.',
      'cap.c4.l1': 'Share-Ready PDF & PNG Certificates',
      'cap.c4.l2': 'Participant Digital Signature Support',
      'cap.c4.l3': 'Live Validation at /verify/{code}',
      'cap.c5.num': '05',
      'cap.c5.cat': 'CLOUD & BILLING',
      'cap.c5.title': 'Google Sign-In & Monotonic Credit Sync',
      'cap.c5.desc':
        'Test records, game high scores, AI chat logs, and credit counters sync securely via Laravel Sanctum with idempotent IAP recovery.',
      'cap.c5.l1': 'Google Sign-In & Firebase Auth',
      'cap.c5.l2': 'Pending Google Play Purchase Recovery',
      'cap.c5.l3': 'Full Controls for Chat & Account Deletion',
      'cap.c6.num': '06',
      'cap.c6.cat': 'DAILY ARENA',
      'cap.c6.title': 'Daily Competition & 5 Brain Games',
      'cap.c6.desc':
        'Build daily mental agility with a timed 30-question challenge and compete across Top IQ and Top 50 Brain Game leaderboards.',
      'cap.c6.l1': 'Sudoku 9x9, Math Rush, Stroop, Anagram, Memory',
      'cap.c6.l2': 'Daily, Regular, PRO & Game Leaderboards',
      'cap.c6.l3': 'Bilingual Interface (Indonesian & English)',
      'tier.one.eyebrow': 'TIER 01 · FREE ACCESS',
      'tier.one.name': 'Regular Tests & Brain Games',
      'tier.one.price': 'Free ($0)',
      'tier.one.desc':
        'Immediate access to 8 regular test instruments, Daily IQ Challenge, all 5 Brain Training games, and global leaderboards.',
      'tier.one.p1': '5 Core Cognitive Tests + VAK + RIASEC + MBTI',
      'tier.one.p2': 'Daily IQ Challenge & Leaderboards',
      'tier.one.p3': 'Unlimited 5 Cognitive Mini-Games',
      'tier.one.cta': 'Download Free on Play Store',
      'tier.two.eyebrow': 'TIER 02 · IQ PRO QUOTA',
      'tier.two.name': '10x IQ PRO Test Credits',
      'tier.two.price': 'IDR 10,000',
      'tier.two.desc':
        'In-app Google Play quota pack unlocking full 5-module psychometric evaluation, deep AI reporting, and QR-verified certificates.',
      'tier.two.p1': '10 Full Comprehensive IQ PRO Sessions',
      'tier.two.p2': 'PDF/PNG Certificate with QR Verification',
      'tier.two.p3': 'Deep Gemini AI Cognitive Breakdown',
      'tier.two.cta': 'Purchase Inside App',
      'tier.three.eyebrow': 'TIER 03 · SPECIALTY CREDITS',
      'tier.three.name': 'Wartegg & EQ/SQ Credits',
      'tier.three.price': 'From IDR 3,000',
      'tier.three.desc':
        'Dedicated credit packs for Wartegg drawing projection analysis and AI-assisted Emotional & Spiritual Intelligence tests.',
      'tier.three.p1': '5x EQ / SQ AI Analysis Credits (IDR 3,000*)',
      'tier.three.p2': '5x Wartegg Projection Credits (IDR 7,000*)',
      'tier.three.p3': '*Play Store prices exclude applicable VAT',
      'tier.three.cta': 'Verify Your Certificate',
      'ver.eyebrow': '04 · DIGITAL CREDENTIAL SYSTEM',
      'ver.titleStart': 'IQ PRO CERTIFICATE',
      'ver.titleAccent': 'VERIFICATION FLOW',
      'ver.subcopy':
        'Every certificate issued by the IQ PRO module is registered on our backend so anyone can confirm score authenticity and module accuracy.',
      'ver.s1.step': 'STAGE 01 · PRO TEST',
      'ver.s1.title': 'Complete 5 Cognitive Modules',
      'ver.s1.copy':
        'Participants complete Verbal Analogy, Number Series, Logical Reasoning, Spatial Pattern, and Figure Classification in one structured session.',
      'ver.s2.step': 'STAGE 02 · ISSUANCE',
      'ver.s2.title': 'Server-Registered Unique Code',
      'ver.s2.copy':
        'The app registers final IQ score, classification, test timestamp, and module accuracy via /api/certificates/issue to receive a STIQ code.',
      'ver.s3.step': 'STAGE 03 · EXPORT',
      'ver.s3.title': 'PDF / PNG Document with QR Code',
      'ver.s3.copy':
        'Generates a formal certificate layout featuring participant signature and an embedded QR code linking straight to the verification portal.',
      'ver.s4.step': 'STAGE 04 · VALIDATION',
      'ver.s4.title': 'Instant Public Web Check',
      'ver.s4.copy':
        'Scan the QR code or enter any STIQ code on /verify to inspect participant details, overall IQ score, and 5-module accuracy bars.',
      'ver.cardEyebrow': 'DIRECT LOOKUP',
      'ver.cardTitle': 'Verify Certificate Code',
      'ver.cardDesc':
        'Enter a certificate code (example format: STIQ-261214-8K4MP) to query the official Smart Tes IQ registry.',
      'ver.inputLabel': 'Certificate Number / Code',
      'ver.inputPlaceholder': 'STIQ-XXXXXX-XXXXX',
      'ver.submit': 'Check Certificate Now',
      'ver.m1k': 'Verification Endpoint',
      'ver.m1v': '/verify/{code}',
      'ver.m2k': 'Registry Status',
      'ver.m2v': 'Active 24/7 Online',
      'disc.eyebrow': '05 · DISCLAIMER & SUPPORT',
      'disc.titleStart': 'SERVICE BOUNDARIES &',
      'disc.titleAccent': 'PRIVACY CENTER',
      'disc.subcopy':
        'Clear disclosure on educational scope, generative AI limitations, user privacy rights, and direct support contacts.',
      'disc.l1.title': 'Not an Official Medical or Psychological Diagnosis',
      'disc.l1.copy':
        'Smart Tes IQ is built for education, self-development, and cognitive training. IQ, VAK, RIASEC, MBTI, EQ/SQ, and Wartegg outputs do NOT replace clinical evaluation or certified psychometric testing.',
      'disc.l2.title': 'Generative AI Nature (Google Gemini)',
      'disc.l2.copy':
        'Smart AI summaries and chat responses are powered by large language models (LLM). Treat AI feedback as supportive guidance and apply personal judgment for academic or career choices.',
      'disc.l3.title': 'Developer Liability Limitation',
      'disc.l3.copy':
        'Cellanoma Digital is not liable for material, emotional, academic, or career outcomes resulting from test estimates or AI conversations inside the app.',
      'sup.eyebrow': 'CONTACTS & LEGAL LINKS',
      'sup.title': 'Smart Tes IQ User Support',
      'sup.k1': 'Support Email',
      'sup.k2': 'Privacy Policy',
      'sup.v2': 'privacy.html',
      'sup.k3': 'Account Deletion',
      'sup.v3': 'penghapusan-akun.html',
      'sup.k4': 'Certificate Portal',
      'sup.v4': '/verify',
      'sup.k5': 'Parent Studio',
      'sup.v5': 'cellanoma.my.id',
      'sup.btnEmail': 'Email Support Team',
      'sup.btnPrivacy': 'Read Privacy Policy',
      'footer.meta': 'smarttesiq.cellanoma.my.id · CELLANOMA DIGITAL',
      'footer.summary':
        'Cognitive IQ Testing, Personality Profiling, Daily Brain Challenges, and Gemini AI Analysis for Android with Cloud Sync and QR Credential Verification.',
      'footer.linksTitle': 'DIRECT LINKS',
      'footer.l1': 'Google Play Store',
      'footer.l2': 'Verify Certificate',
      'footer.l3': 'Privacy Policy',
      'footer.l4': 'Account Deletion',
      'footer.l5': 'Cellanoma Digital Studio',
      'footer.copy': '© 2026 Cellanoma Digital. Smart Tes IQ & AI Brain Training.',
      'drawer.brand': 'SMART TES IQ',
      'drawer.ctaPlay': 'Get on Play Store',
      'drawer.ctaVerify': 'Verify Certificate',
      'modal.kickerPrefix': 'MODULE',
      'modal.highlightsTitle': 'Key Capabilities & Mechanics',
      'modal.ctaPlay': 'Open on Google Play',
      'modal.ctaVerify': 'Open /verify Portal',
      'modal.close': 'Close',
    },
  };

  const MODULES = [
    {
      id: 'iq-pro',
      num: '01',
      category: 'cognitive',
      featured: true,
      scheme: 'pro',
      image: 'assets/img/pro-iq-person.png',
      badge: { id: 'PRO · QR VERIFIED', en: 'PRO · QR VERIFIED' },
      title: {
        id: 'Tes IQ Komprehensif PRO (5 Modul)',
        en: 'Comprehensive IQ PRO Test (5 Modules)',
      },
      subtitle: {
        id: 'Kognitif Standar Terintegrasi + Sertifikat Digital',
        en: 'Integrated Cognitive Suite + Digital Certificate',
      },
      summary: {
        id: 'Sesi asesmen menyeluruh yang menggabungkan Analogi Verbal, Deret Angka, Penalaran Logis, Spasial Gambar, dan Klasifikasi Gambar, lengkap dengan grafik progres skor dan sertifikat PDF/PNG ber-QR.',
        en: 'Full cognitive session combining Verbal Analogy, Number Series, Logical Reasoning, Spatial Pattern, and Figure Classification with progress charts and QR-verified PDF/PNG certificates.',
      },
      tags: ['5 Modul PRO', 'Gemini AI', 'PDF / PNG', 'QR /verify'],
      access: { id: 'PAKET IQ PRO', en: 'IQ PRO QUOTA' },
      specs: {
        id: [
          ['Komposisi', '5 Sub-Tes Beruntun'],
          ['Sertifikasi', 'PDF & PNG + QR Code'],
          ['Analisa AI', 'Gemini AI Mendalam'],
          ['Validasi', 'Portal /verify/{kode}'],
        ],
        en: [
          ['Composition', '5 Sequential Sub-Tests'],
          ['Credential', 'PDF & PNG + QR Code'],
          ['AI Insight', 'Deep Gemini Report'],
          ['Validation', 'Portal /verify/{code}'],
        ],
      },
      highlights: {
        id: [
          'Penilaian gabungan 5 dimensi kognitif dalam satu skor komprehensif dan rincian akurasi per modul.',
          'Dilengkapi grafik riwayat skor IQ PRO serta fitur retry analisa AI jika terjadi gangguan jaringan.',
          'Terhubung ke endpoint /api/certificates/issue untuk verifikasi keaslian sertifikat secara online.',
        ],
        en: [
          'Unified evaluation across 5 cognitive domains with overall IQ score and per-module accuracy.',
          'Includes historical IQ PRO score progress chart and AI retry fallback on network timeouts.',
          'Connected to /api/certificates/issue for instant public certificate authenticity lookup.',
        ],
      },
      verifyEnabled: true,
    },
    {
      id: 'daily-arena',
      num: '02',
      category: 'arena',
      featured: true,
      scheme: 'arena',
      image: 'assets/img/daily-arena-person.png',
      badge: { id: 'LIVE · HARIAN', en: 'LIVE · DAILY' },
      title: {
        id: 'Tantangan IQ Harian & Top IQ Leaderboard',
        en: 'Daily IQ Challenge & Top IQ Leaderboard',
      },
      subtitle: {
        id: '30 Soal Campuran Baru Setiap Hari',
        en: '30 Fresh Mixed Questions Every Day',
      },
      summary: {
        id: 'Adu ketepatan dan kecepatan harian berisi 30 soal campuran dari 5 kategori kognitif, dilengkapi sistem poin tier, peringkat harian, Top IQ Global, dan rangkuman AI 300 kata.',
        en: 'Daily speed and accuracy competition with 30 mixed cognitive questions, tiered daily points, Top IQ global rankings, and a 300-word Gemini AI analysis.',
      },
      tags: ['30 Soal/Hari', 'Top IQ', 'Leaderboard', 'AI 300 Kata'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['Frekuensi', '1 Set Baru / Hari'],
          ['Jumlah Soal', '30 Soal Campuran'],
          ['Peringkat', 'Harian & Top IQ'],
          ['Evaluasi', 'Analisa AI 300 Kata'],
        ],
        en: [
          ['Cadence', '1 Fresh Set / Day'],
          ['Volume', '30 Mixed Items'],
          ['Ranking', 'Daily & Top IQ'],
          ['Review', '300-Word AI Insight'],
        ],
      },
      highlights: {
        id: [
          'Menggabungkan soal verbal, deret angka, penalaran logis, spasial, dan klasifikasi gambar.',
          'Peringkat dihitung berdasarkan ketepatan jawaban dan kecepatan waktu pengerjaan.',
          'Pengguna dapat mengatur nama tampilan leaderboard atau memilih mode sembunyi.',
        ],
        en: [
          'Blends verbal, numerical series, logical reasoning, spatial, and visual classification items.',
          'Rankings factor in both answer accuracy and completion speed.',
          'Users can customize their public leaderboard handle or opt out anytime.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'cog-verbal-logic',
      num: '03',
      category: 'cognitive',
      featured: false,
      scheme: 'wave',
      badge: { id: 'GRATIS · REGULER', en: 'FREE · REGULAR' },
      title: {
        id: 'Analogi Verbal, Deret Angka & Penalaran Logis',
        en: 'Verbal Analogy, Number Series & Logical Reasoning',
      },
      subtitle: {
        id: '75 Soal Kognitif Dasar (30 + 20 + 25)',
        en: '75 Core Cognitive Items (30 + 20 + 25)',
      },
      summary: {
        id: 'Tiga modul kognitif reguler untuk menguji hubungan kata, pola progresi matematis, dan silogisme logika deduktif dengan penyimpanan progres lokal maupun cloud.',
        en: 'Three free cognitive instruments measuring word relationships, mathematical progression patterns, and deductive syllogisms with local and cloud sync.',
      },
      tags: ['Verbal 30', 'Deret 20', 'Logika 25'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['Analogi Verbal', '30 Soal Hubungan Kata'],
          ['Deret Angka', '20 Soal Pola Numerik'],
          ['Penalaran Logis', '25 Soal Silogisme'],
          ['Leaderboard', 'Peringkat Reguler'],
        ],
        en: [
          ['Verbal Analogy', '30 Word Relation Items'],
          ['Number Series', '20 Numerical Sequences'],
          ['Logical Reasoning', '25 Syllogism Items'],
          ['Leaderboard', 'Regular Global Rank'],
        ],
      },
      highlights: {
        id: [
          'Bebas diakses kapan saja tanpa kredit untuk melatih ketajaman bahasa dan logika dasar.',
          'Skor otomatis masuk ke penghitungan estimasi IQ Reguler dan konteks Konsultan AI.',
        ],
        en: [
          'Openly accessible without credits to sharpen core language and deductive reasoning.',
          'Scores feed directly into Regular IQ estimation and AI Consultant context.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'cog-spatial',
      num: '04',
      category: 'cognitive',
      featured: false,
      scheme: 'grid',
      badge: { id: 'GRATIS · VISUAL', en: 'FREE · VISUAL' },
      title: {
        id: 'Tes Spasial Gambar & Klasifikasi Gambar',
        en: 'Spatial Pattern & Figure Classification',
      },
      subtitle: {
        id: '30 Soal Penalaran Visual (15 + 15)',
        en: '30 Visual Reasoning Items (15 + 15)',
      },
      summary: {
        id: 'Menguji kemampuan rotasi mental, simetri bangun, serta pengelompokan pola gambar abstrak 4 bab instruksi tanpa bergantung pada kemampuan bahasa.',
        en: 'Evaluates mental rotation, geometric symmetry, and multi-chapter abstract figure grouping independent of verbal fluency.',
      },
      tags: ['Spasial 15', 'Klasifikasi 15', 'Visual Logic'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['Spasial Gambar', '15 Soal Rotasi & Bentuk'],
          ['Klasifikasi Gambar', '15 Soal 4 Bab Aturan'],
          ['Aset Visual', 'Gambar Soal Resolusi Tinggi'],
          ['Akses', '100% Gratis'],
        ],
        en: [
          ['Spatial Pattern', '15 Rotation & Shape Items'],
          ['Classification', '15 4-Chapter Rule Items'],
          ['Visual Assets', 'High-Clarity Test Plates'],
          ['Access', '100% Free'],
        ],
      },
      highlights: {
        id: [
          'Menguji kecerdasan non-verbal melalui pola rotasi dan perbedaan aturan antar bab.',
          'Tersedia juga versi lanjutan dengan bank soal lebih kompleks di paket IQ PRO.',
        ],
        en: [
          'Tests non-verbal fluid intelligence across rotational and rule-switching chapters.',
          'Expanded high-difficulty variants are also included in the IQ PRO suite.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'cog-progress',
      num: '05',
      category: 'cognitive',
      featured: false,
      scheme: 'chart',
      badge: { id: 'TRACKING · PRO', en: 'TRACKING · PRO' },
      title: {
        id: 'Grafik Progres IQ & Kartu Ringkasan Skor',
        en: 'IQ Progress Chart & Shareable Rank Card',
      },
      subtitle: {
        id: 'Rekam Jejak Kognitif Lintas Waktu',
        en: 'Longitudinal Cognitive Score Tracking',
      },
      summary: {
        id: 'Visualisasi perkembangan skor IQ dari sesi ke sesi pada layar Profil dan Dashboard PRO, lengkap dengan kartu ringkasan peringkat siap bagikan.',
        en: 'Visualizes IQ score progression across sessions on the Profile and PRO Dashboard screens, paired with shareable rank summary cards.',
      },
      tags: ['Progress Chart', 'Share Card', 'Cloud History'],
      access: { id: 'TERINTEGRASI', en: 'INTEGRATED' },
      specs: {
        id: [
          ['Sumber Data', 'SQLite + Cloud Sync'],
          ['Tampilan', 'Grafik Tren Skor IQ'],
          ['Berbagi', 'Kartu Skor & Peringkat'],
          ['Sinkronisasi', 'Multi-Perangkat'],
        ],
        en: [
          ['Data Store', 'SQLite + Cloud Sync'],
          ['Display', 'IQ Score Trend Chart'],
          ['Sharing', 'Score & Rank Cards'],
          ['Sync', 'Cross-Device Account'],
        ],
      },
      highlights: {
        id: [
          'Memantau kenaikan atau konsistensi performa kognitif setelah rutin berlatih.',
          'Seluruh riwayat tersimpan aman ketika berpindah perangkat melalui Google Sign-In.',
        ],
        en: [
          'Tracks cognitive improvement and score consistency over repeated practice.',
          'Full test history restores seamlessly on new devices via Google Sign-In.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'pers-vak-riasec',
      num: '06',
      category: 'personality',
      featured: false,
      scheme: 'bars',
      badge: { id: 'GRATIS · KARIER', en: 'FREE · CAREER' },
      title: {
        id: 'Gaya Belajar (VAK) & Bakat Minat (RIASEC)',
        en: 'Learning Style (VAK) & Career Interest (RIASEC)',
      },
      subtitle: {
        id: '80 Instrumen Pemetaan Belajar & Profesi',
        en: '80 Learning & Vocational Mapping Items',
      },
      summary: {
        id: 'Mengidentifikasi dominasi modalitas belajar Visual, Auditori, Kinestetik (30 soal) serta 6 klaster minat karier Holland RIASEC (50 soal).',
        en: 'Identifies Visual, Auditory, and Kinesthetic learning dominance (30 items) alongside the 6 Holland RIASEC career clusters (50 items).',
      },
      tags: ['VAK 30 Soal', 'RIASEC 50 Soal', 'Rekomendasi AI'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['VAK', '30 Pertanyaan Modalitas'],
          ['RIASEC', '50 Pertanyaan 6 Tipe'],
          ['Output', 'Profil Belajar & Jurusan'],
          ['Konteks AI', 'Terhubung ke Chat AI'],
        ],
        en: [
          ['VAK', '30 Modality Questions'],
          ['RIASEC', '50 6-Cluster Questions'],
          ['Output', 'Study & Career Profile'],
          ['AI Context', 'Linked to AI Chat'],
        ],
      },
      highlights: {
        id: [
          'Membantu pelajar dan profesional memilih metode belajar serta jalur karier yang selaras.',
          'Hasil VAK dan RIASEC otomatis dibaca oleh fitur Konsultan Chat AI.',
        ],
        en: [
          'Helps students and professionals align study methods and vocational paths.',
          'Results automatically feed into the AI Consultant Chat context.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'pers-mbti',
      num: '07',
      category: 'personality',
      featured: false,
      scheme: 'matrix',
      badge: { id: 'GRATIS · 16 TIPE', en: 'FREE · 16 TYPES' },
      title: {
        id: 'Tes 16 Kepribadian (MBTI 40 Soal)',
        en: '16-Type Personality Test (MBTI 40 Items)',
      },
      subtitle: {
        id: 'Pemetaan 4 Dikotomi Kepribadian',
        en: '4-Dichotomy Personality Mapping',
      },
      summary: {
        id: 'Mengukur kecenderungan E/I, S/N, T/F, dan J/P melalui 40 butir terstruktur untuk memahami gaya komunikasi, kerja tim, dan pengambilan keputusan.',
        en: 'Assesses E/I, S/N, T/F, and J/P preferences across 40 structured items to illuminate communication, teamwork, and decision-making style.',
      },
      tags: ['40 Soal', '16 Tipe', 'Profil Kerja'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['Jumlah Soal', '40 Butir Preferensi'],
          ['Dimensi', '4 Dikotomi (16 Tipe)'],
          ['Analisa', 'Ringkasan + Gemini AI'],
          ['Akses', 'Gratis di Menu Utama'],
        ],
        en: [
          ['Item Count', '40 Preference Items'],
          ['Dimensions', '4 Dichotomies (16 Types)'],
          ['Insight', 'Profile + Gemini AI'],
          ['Access', 'Free on Home Menu'],
        ],
      },
      highlights: {
        id: [
          'Memberi gambaran kekuatan karakter dan dinamika interaksi dalam tim maupun studi.',
          'Dapat dikonsultasikan lebih lanjut bersama asisten AI di dalam aplikasi.',
        ],
        en: [
          'Highlights character strengths and interpersonal dynamics in study or work teams.',
          'Can be explored deeper inside the in-app AI Consultant Chat.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'pers-wartegg',
      num: '08',
      category: 'personality',
      featured: false,
      scheme: 'canvas',
      badge: { id: 'KREDIT · KANVAS AI', en: 'CREDIT · AI CANVAS' },
      title: {
        id: 'Tes Proyeksi Gambar Wartegg (8 Kotak)',
        en: 'Wartegg Drawing Projection Test (8 Panels)',
      },
      subtitle: {
        id: 'Kanvas Menggambar Digital + Analisa Visual AI',
        en: 'Digital Drawing Canvas + AI Visual Analysis',
      },
      summary: {
        id: 'Pengguna melanjutkan 8 stimulus pancingan dasar langsung pada kanvas sentuh berdurasi 20 menit dengan tombol revisi, lalu dianalisa pola proyeksinya oleh AI.',
        en: 'Users complete 8 foundational visual prompts on a 20-minute interactive drawing canvas with revision controls for AI projection synthesis.',
      },
      tags: ['8 Kotak Gambar', 'Timer 20 Menit', 'Kanvas Sentuh'],
      access: { id: 'KREDIT WARTEGG', en: 'WARTEGG CREDIT' },
      specs: {
        id: [
          ['Format', '8 Kotak Stimulus Dasar'],
          ['Durasi', '20 Menit Terukur'],
          ['Kontrol', 'Sebelumnya / Selanjutnya'],
          ['Paket Kredit', '5x Tes (wartegg_premium_01)'],
        ],
        en: [
          ['Format', '8 Stimulus Drawing Panels'],
          ['Timer', '20-Minute Session'],
          ['Controls', 'Step-by-Step Revision'],
          ['Credit Pack', '5x Sessions (wartegg_premium_01)'],
        ],
      },
      highlights: {
        id: [
          'Mendukung revisi gambar di tiap kotak sebelum dikirim untuk evaluasi AI.',
          'Saldo kredit Wartegg diproteksi penghitung monoton anti-duplikasi dan dapat dipulihkan lintas perangkat.',
        ],
        en: [
          'Supports revising individual frames before submitting for AI evaluation.',
          'Wartegg credits use monotonic sync protection and pending purchase recovery.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'pers-eq-sq',
      num: '09',
      category: 'personality',
      featured: false,
      scheme: 'rings',
      badge: { id: 'KREDIT · EQ / SQ', en: 'CREDIT · EQ / SQ' },
      title: {
        id: 'Tes Kecerdasan Emosional (EQ) & Spiritual (SQ)',
        en: 'Emotional (EQ) & Spiritual (SQ) Intelligence',
      },
      subtitle: {
        id: 'Asesmen Kematangan Emosi & Makna Hidup',
        en: 'Emotional Regulation & Purpose Assessment',
      },
      summary: {
        id: 'Mengukur kesadaran diri, empati, pengendalian emosi, serta orientasi nilai dan ketenangan batin dengan laporan reflektif berbasis Gemini AI.',
        en: 'Evaluates self-awareness, empathy, emotional regulation, and inner values with reflective reporting powered by Gemini AI.',
      },
      tags: ['EQ & SQ', 'Gemini AI', '5x Kredit Bebas Pilih'],
      access: { id: 'KREDIT EQ/SQ', en: 'EQ/SQ CREDIT' },
      specs: {
        id: [
          ['Cakupan', 'Modul EQ & Modul SQ'],
          ['Analisa', 'Laporan Reflektif AI'],
          ['Paket Kredit', '5x Kesempatan Bebas Pilih'],
          ['SKU Billing', 'premium_credits_eq_sq_5'],
        ],
        en: [
          ['Coverage', 'EQ Module & SQ Module'],
          ['Analysis', 'Reflective AI Report'],
          ['Credit Pack', '5x Flexible Sessions'],
          ['Billing SKU', 'premium_credits_eq_sq_5'],
        ],
      },
      highlights: {
        id: [
          'Kredit berlaku fleksibel untuk memilih tes EQ maupun SQ sesuai kebutuhan refleksi Anda.',
          'Hasil tersimpan otomatis pada riwayat akun yang terhubung dengan Google Sign-In.',
        ],
        en: [
          'Credits apply flexibly across either EQ or SQ sessions.',
          'Results archive automatically to your Google Sign-In account history.',
        ],
      },
      verifyEnabled: false,
    },
    {
      id: 'arena-games-chat',
      num: '10',
      category: 'arena',
      featured: false,
      scheme: 'games',
      badge: { id: 'GRATIS · 5 GIM + AI', en: 'FREE · 5 GAMES + AI' },
      title: {
        id: '5 Gim Asah Otak & Konsultan Chat AI',
        en: '5 Brain Training Games & AI Consultant Chat',
      },
      subtitle: {
        id: 'Sudoku 9x9, Math Rush, Stroop, Anagram, Memory Match',
        en: 'Sudoku 9x9, Math Rush, Stroop, Anagram, Memory Match',
      },
      summary: {
        id: 'Latihan memori kerja, kecepatan hitung, dan fokus selektif lewat 5 mini-game dengan Top 50 Leaderboard serta asisten Chat AI yang memahami seluruh riwayat skor tes Anda.',
        en: 'Trains working memory, calculation speed, and selective attention across 5 mini-games with a Top 50 Leaderboard plus an AI chat consultant aware of your full test profile.',
      },
      tags: ['Sudoku 9x9', 'Math Rush', 'Stroop', 'Chat AI'],
      access: { id: 'GRATIS', en: 'FREE' },
      specs: {
        id: [
          ['Gim Logika', 'Sudoku 9x9 & Anagram'],
          ['Gim Kecepatan', 'Math Rush, Stroop, Memory'],
          ['Kompetisi', 'Papan Top 50 Asah Otak'],
          ['Asisten', 'Chat AI Konteks Holistik'],
        ],
        en: [
          ['Logic Games', 'Sudoku 9x9 & Anagram'],
          ['Speed Games', 'Math Rush, Stroop, Memory'],
          ['Competition', 'Top 50 Brain Leaderboard'],
          ['Assistant', 'Holistic Context AI Chat'],
        ],
      },
      highlights: {
        id: [
          'Dilengkapi rekor tertinggi pribadi dan opsi lanjut main +15 detik.',
          'Chat AI membaca ringkasan hasil IQ, VAK, RIASEC, dan MBTI agar jawaban tetap relevan.',
        ],
        en: [
          'Tracks personal high scores and supports +15s continuation mode.',
          'AI Chat reads your IQ, VAK, RIASEC, and MBTI summaries for tailored coaching.',
        ],
      },
      verifyEnabled: false,
    },
  ];

  const OPS_ROWS = [
    {
      id: '01',
      name: { id: 'Tes IQ Komprehensif PRO', en: 'Comprehensive IQ PRO Test' },
      arch: '5 Modul Kognitif · PDF/PNG · QR Code · Gemini AI',
      platform: { id: 'Android + Portal /verify', en: 'Android + /verify Portal' },
      status: { id: 'IQ PRO', en: 'IQ PRO' },
    },
    {
      id: '02',
      name: { id: 'Tantangan IQ Harian', en: 'Daily IQ Challenge' },
      arch: '30 Soal Campuran/Hari · Poin Tier · AI 300 Kata',
      platform: { id: 'Android + Leaderboard', en: 'Android + Leaderboard' },
      status: { id: 'GRATIS', en: 'FREE' },
    },
    {
      id: '03',
      name: { id: '5 Tes Kognitif Reguler', en: '5 Regular Cognitive Tests' },
      arch: 'Verbal (30) · Deret (20) · Logis (25) · Spasial (15) · Klasifikasi (15)',
      platform: { id: 'Android (Offline + Sync)', en: 'Android (Offline + Sync)' },
      status: { id: 'GRATIS', en: 'FREE' },
    },
    {
      id: '04',
      name: { id: 'VAK, RIASEC & MBTI', en: 'VAK, RIASEC & MBTI' },
      arch: 'Gaya Belajar (30) · Bakat Minat (50) · 16 Kepribadian (40)',
      platform: { id: 'Android + AI Context', en: 'Android + AI Context' },
      status: { id: 'GRATIS', en: 'FREE' },
    },
    {
      id: '05',
      name: { id: 'Tes Proyeksi Wartegg', en: 'Wartegg Drawing Projection' },
      arch: '8 Kotak Stimulus · Kanvas Gambar 20 Menit · Analisa AI',
      platform: { id: 'Android + Play Billing', en: 'Android + Play Billing' },
      status: { id: 'KREDIT', en: 'CREDITS' },
    },
    {
      id: '06',
      name: { id: 'Tes EQ & SQ Berbasis AI', en: 'AI-Based EQ & SQ Tests' },
      arch: 'Kecerdasan Emosional & Spiritual · Kredit Fleksibel 5x',
      platform: { id: 'Android + Play Billing', en: 'Android + Play Billing' },
      status: { id: 'KREDIT', en: 'CREDITS' },
    },
    {
      id: '07',
      name: { id: '5 Gim Asah Otak', en: '5 Brain Training Games' },
      arch: 'Sudoku 9x9 · Math Rush · Stroop · Anagram · Memory Match',
      platform: { id: 'Android + Top 50 Board', en: 'Android + Top 50 Board' },
      status: { id: 'GRATIS', en: 'FREE' },
    },
    {
      id: '08',
      name: { id: 'Konsultan Chat AI & Cloud Sync', en: 'AI Chat Consultant & Cloud Sync' },
      arch: 'Google Sign-In · Laravel Sanctum · Riwayat Chat & Kredit',
      platform: { id: 'smarttesiq.cellanoma.my.id', en: 'smarttesiq.cellanoma.my.id' },
      status: { id: 'ONLINE', en: 'ONLINE' },
    },
  ];

  function el(tag, className, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text !== undefined) node.textContent = text;
    return node;
  }

  function createSvgSchematic(scheme) {
    const ns = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(ns, 'svg');
    svg.setAttribute('viewBox', '0 0 320 120');
    svg.setAttribute('class', 'card-visual-svg');
    svg.setAttribute('aria-hidden', 'true');

    const gold = '#38bdf8';
    const amber = '#2979ff';
    const faint = 'rgba(148,197,255,0.22)';

    function add(tagName, attrs) {
      const n = document.createElementNS(ns, tagName);
      Object.keys(attrs).forEach((k) => n.setAttribute(k, String(attrs[k])));
      svg.appendChild(n);
      return n;
    }

    if (scheme === 'pro') {
      add('rect', { x: 18, y: 14, width: 170, height: 92, fill: 'rgba(56,189,248,0.08)', stroke: gold, 'stroke-width': 1.5 });
      add('line', { x1: 30, y1: 34, x2: 120, y2: 34, stroke: gold, 'stroke-width': 3 });
      add('line', { x1: 30, y1: 52, x2: 155, y2: 52, stroke: faint, 'stroke-width': 2 });
      add('line', { x1: 30, y1: 68, x2: 140, y2: 68, stroke: faint, 'stroke-width': 2 });
      add('line', { x1: 30, y1: 84, x2: 112, y2: 84, stroke: amber, 'stroke-width': 2 });
      add('rect', { x: 214, y: 20, width: 76, height: 76, fill: 'none', stroke: gold, 'stroke-width': 1.5 });
      add('rect', { x: 224, y: 30, width: 20, height: 20, fill: gold });
      add('rect', { x: 260, y: 30, width: 20, height: 20, fill: amber });
      add('rect', { x: 224, y: 66, width: 20, height: 20, fill: amber });
      add('rect', { x: 256, y: 62, width: 24, height: 24, fill: 'none', stroke: '#ffffff', 'stroke-width': 1.5 });
    } else if (scheme === 'arena') {
      [26, 78, 130, 182, 234].forEach((x, idx) => {
        const h = [42, 68, 86, 56, 74][idx];
        add('rect', { x, y: 102 - h, width: 32, height: h, fill: idx === 2 ? gold : 'rgba(56,189,248,0.22)', stroke: amber, 'stroke-width': 1 });
      });
      add('line', { x1: 14, y1: 102, x2: 296, y2: 102, stroke: faint, 'stroke-width': 1.5 });
    } else if (scheme === 'wave') {
      add('path', { d: 'M16 86 L72 48 L128 66 L192 28 L248 44 L302 18', fill: 'none', stroke: gold, 'stroke-width': 2.5 });
      [16, 72, 128, 192, 248, 302].forEach((x, i) => {
        const y = [86, 48, 66, 28, 44, 18][i];
        add('rect', { x: x - 4, y: y - 4, width: 8, height: 8, fill: i % 2 === 0 ? gold : amber });
      });
    } else if (scheme === 'grid') {
      for (let r = 0; r < 3; r++) {
        for (let c = 0; c < 4; c++) {
          const active = (r + c) % 3 === 0;
          add('rect', {
            x: 34 + c * 66,
            y: 12 + r * 34,
            width: 52,
            height: 26,
            fill: active ? 'rgba(56,189,248,0.24)' : 'none',
            stroke: active ? gold : faint,
            'stroke-width': 1.2,
          });
        }
      }
    } else if (scheme === 'chart') {
      add('polyline', { points: '20,96 86,74 148,78 214,42 294,22', fill: 'none', stroke: gold, 'stroke-width': 2.5 });
      add('line', { x1: 20, y1: 96, x2: 294, y2: 96, stroke: faint, 'stroke-width': 1.2 });
      add('line', { x1: 20, y1: 20, x2: 20, y2: 96, stroke: faint, 'stroke-width': 1.2 });
    } else if (scheme === 'bars') {
      [0, 1, 2, 3].forEach((row) => {
        const w = [210, 160, 245, 130][row];
        add('rect', { x: 24, y: 16 + row * 24, width: 268, height: 12, fill: 'rgba(255,255,255,0.06)' });
        add('rect', { x: 24, y: 16 + row * 24, width: w, height: 12, fill: row % 2 === 0 ? gold : amber });
      });
    } else if (scheme === 'matrix') {
      add('line', { x1: 160, y1: 12, x2: 160, y2: 108, stroke: gold, 'stroke-width': 1.5 });
      add('line', { x1: 40, y1: 60, x2: 280, y2: 60, stroke: gold, 'stroke-width': 1.5 });
      add('rect', { x: 96, y: 26, width: 128, height: 68, fill: 'none', stroke: faint, 'stroke-width': 1.2 });
      add('rect', { x: 152, y: 52, width: 16, height: 16, fill: amber });
    } else if (scheme === 'canvas') {
      for (let i = 0; i < 8; i++) {
        const col = i % 4;
        const row = Math.floor(i / 4);
        const x = 36 + col * 64;
        const y = 14 + row * 48;
        add('rect', { x, y, width: 52, height: 40, fill: 'rgba(255,255,255,0.03)', stroke: i === 2 || i === 5 ? gold : faint, 'stroke-width': 1.2 });
        add('line', { x1: x + 12, y1: y + 20, x2: x + 40, y2: y + (i % 2 === 0 ? 12 : 28), stroke: amber, 'stroke-width': 1.6 });
      }
    } else if (scheme === 'rings') {
      [44, 30, 16].forEach((r, i) => {
        add('circle', { cx: 160, cy: 60, r, fill: 'none', stroke: i === 1 ? amber : gold, 'stroke-width': 1.6 });
      });
      add('rect', { x: 156, y: 56, width: 8, height: 8, fill: '#ffffff' });
    } else {
      for (let r = 0; r < 3; r++) {
        for (let c = 0; c < 3; c++) {
          const x = 106 + c * 36;
          const y = 12 + r * 32;
          const hit = (r === 1 && c === 1) || (r === 0 && c === 2);
          add('rect', { x, y, width: 30, height: 26, fill: hit ? gold : 'rgba(255,255,255,0.05)', stroke: amber, 'stroke-width': 1.2 });
        }
      }
    }

    return svg;
  }

  function applyTranslations() {
    const dict = I18N[currentLang];
    document.documentElement.lang = currentLang;

    document.querySelectorAll('[data-i18n]').forEach((node) => {
      const key = node.getAttribute('data-i18n');
      if (key && Object.prototype.hasOwnProperty.call(dict, key)) {
        if (node.hasAttribute('data-i18n-html')) {
          node.innerHTML = dict[key];
        } else {
          node.textContent = dict[key];
        }
      }
    });

    document.querySelectorAll('[data-i18n-placeholder]').forEach((node) => {
      const key = node.getAttribute('data-i18n-placeholder');
      if (key && Object.prototype.hasOwnProperty.call(dict, key)) {
        node.setAttribute('placeholder', dict[key]);
      }
    });

    document.querySelectorAll('[data-lang-btn]').forEach((btn) => {
      const isMatch = btn.getAttribute('data-lang-btn') === currentLang;
      btn.classList.toggle('is-active', isMatch);
      btn.setAttribute('aria-pressed', String(isMatch));
    });

    updateMotionButtons();
    renderRoller();
    renderInstrumentGrid();
    renderOpsTable();
  }

  function renderRoller() {
    const track = document.getElementById('rollerTrack');
    if (!track) return;
    track.textContent = '';

    const featured = MODULES.slice(0, 6);
    const btnText = I18N[currentLang]['inst.btnInspect'];

    featured.forEach((mod) => {
      const slide = el('article', 'roller-slide');

      const top = el('div', 'roller-slide-top');
      top.appendChild(el('span', 'roller-slide-num', mod.num));
      top.appendChild(el('span', 'roller-slide-cat', mod.badge[currentLang]));

      const mid = el('div');
      mid.appendChild(el('h3', 'roller-slide-title', mod.title[currentLang]));
      mid.appendChild(el('p', 'roller-slide-desc', mod.summary[currentLang]));

      const foot = el('div', 'roller-slide-foot');
      foot.appendChild(el('span', 'card-access', mod.access[currentLang]));

      const btn = el('button', 'btn btn-ghost-dark btn--sm', btnText);
      btn.type = 'button';
      btn.setAttribute('data-module-id', mod.id);
      foot.appendChild(btn);

      slide.appendChild(top);
      slide.appendChild(mid);
      slide.appendChild(foot);
      track.appendChild(slide);
    });
  }

  function renderInstrumentGrid() {
    const grid = document.getElementById('instrumentGrid');
    const countEl = document.getElementById('filterCount');
    if (!grid) return;

    const list =
      currentFilter === 'all'
        ? MODULES
        : MODULES.filter((m) => m.category === currentFilter);

    if (currentFilter === 'all') {
      grid.setAttribute('data-layout', 'all');
    } else if (list.length % 2 === 0 && list.length <= 4) {
      grid.setAttribute('data-layout', 'pair');
    } else {
      grid.setAttribute('data-layout', 'triple');
    }

    grid.textContent = '';
    const btnText = I18N[currentLang]['inst.btnInspect'];

    list.forEach((mod, idx) => {
      const card = el(
        'article',
        'instrument-card pop-obj' +
          (mod.featured && currentFilter === 'all' ? ' instrument-card--featured' : '')
      );
      card.style.setProperty('--pop-d', `${Math.min(idx, 5) * 60}ms`);

      if (mod.image) {
        const visual = el('div', 'card-visual card-visual--photo');
        const img = document.createElement('img');
        img.className = 'card-visual-img';
        img.src = mod.image;
        img.alt = mod.title[currentLang];
        img.loading = 'lazy';
        visual.appendChild(img);
        visual.appendChild(el('div', 'card-visual-scrim'));
        visual.appendChild(el('span', 'card-visual-badge', mod.badge[currentLang]));
        card.appendChild(visual);
      } else {
        const visual = el('div', 'card-visual');
        visual.appendChild(el('div', 'card-visual-bg'));
        visual.appendChild(el('span', 'card-visual-badge', mod.badge[currentLang]));
        visual.appendChild(createSvgSchematic(mod.scheme));
        card.appendChild(visual);
      }

      const body = el('div', 'card-body');
      const topBlock = el('div');

      const meta = el('div', 'card-meta');
      meta.appendChild(el('span', 'card-num', mod.num));
      meta.appendChild(el('span', 'card-cat', mod.subtitle[currentLang]));
      topBlock.appendChild(meta);

      topBlock.appendChild(el('h3', 'card-title', mod.title[currentLang]));
      topBlock.appendChild(el('p', 'card-desc', mod.summary[currentLang]));

      const tagRow = el('div', 'card-tags');
      mod.tags.forEach((t) => tagRow.appendChild(el('span', 'card-tag', t)));
      topBlock.appendChild(tagRow);

      const foot = el('div', 'card-foot');
      foot.appendChild(el('span', 'card-access', mod.access[currentLang]));
      const btn = el('button', 'btn btn-ghost-dark btn--sm', btnText);
      btn.type = 'button';
      btn.setAttribute('data-module-id', mod.id);
      foot.appendChild(btn);

      body.appendChild(topBlock);
      body.appendChild(foot);
      card.appendChild(body);
      grid.appendChild(card);
    });

    if (countEl) {
      countEl.textContent =
        currentLang === 'en'
          ? `SHOWING ${list.length} / ${MODULES.length} MODULES`
          : `MENAMPILKAN ${list.length} / ${MODULES.length} MODUL`;
    }

    window.requestAnimationFrame(() => {
      grid.querySelectorAll('.pop-obj').forEach((node) => node.classList.add('is-popped'));
    });
  }

  function renderOpsTable() {
    const tbody = document.getElementById('opsTableBody');
    if (!tbody) return;
    tbody.textContent = '';

    OPS_ROWS.forEach((row) => {
      const tr = document.createElement('tr');
      const tdId = el('td', 'ops-id', row.id);
      const tdName = document.createElement('td');
      const strong = document.createElement('strong');
      strong.textContent = row.name[currentLang];
      tdName.appendChild(strong);
      const tdArch = el('td', 'ops-arch', row.arch);
      const tdPlatform = el('td', '', row.platform[currentLang]);
      const tdStatus = document.createElement('td');
      tdStatus.appendChild(el('span', 'ops-status', row.status[currentLang]));

      tr.append(tdId, tdName, tdArch, tdPlatform, tdStatus);
      tbody.appendChild(tr);
    });
  }

  function initScrollOrchestrator() {
    const progressEl = document.getElementById('scrollProgress');
    const header = document.getElementById('siteHeader');
    const heroMedia = document.querySelector('.hero-media');
    const lightSections = Array.from(document.querySelectorAll('[data-theme="light"]'));
    const sectionTargets = ['hero', 'flagship', 'instruments', 'capabilities', 'verification', 'disclaimer']
      .map((id) => document.getElementById(id))
      .filter(Boolean);

    const navLinks = Array.from(document.querySelectorAll('.primary-nav a[data-nav-target]'));
    const railLinks = Array.from(document.querySelectorAll('.section-rail a[data-nav-target]'));

    const supportsScrollTimeline = CSS.supports('animation-timeline', 'scroll()');
    const supportsViewTimeline = CSS.supports('animation-timeline', 'view()');

    let ticking = false;

    function update() {
      ticking = false;
      const scrollY = window.scrollY;
      const docHeight = document.documentElement.scrollHeight - window.innerHeight;

      if (progressEl && !supportsScrollTimeline && !reducedMotionQuery.matches) {
        const ratio = docHeight > 0 ? Math.min(1, Math.max(0, scrollY / docHeight)) : 0;
        progressEl.style.transform = `scaleX(${ratio})`;
      }

      if (header) {
        header.classList.toggle('is-scrolled', scrollY > 36);
        const headerBottom = header.getBoundingClientRect().bottom;
        const onLight = lightSections.some((sec) => {
          const r = sec.getBoundingClientRect();
          return r.top <= headerBottom && r.bottom >= 0;
        });
        header.classList.toggle('is-on-light', onLight);
      }

      if (heroMedia && !supportsViewTimeline && !reducedMotionQuery.matches) {
        const shift = Math.min(scrollY * 0.16, 120);
        heroMedia.style.transform = `translate3d(0, ${shift}px, 0)`;
      }

      const pivot = window.innerHeight * 0.36;
      let activeId = sectionTargets[0]?.id || 'hero';
      sectionTargets.forEach((sec) => {
        if (sec.getBoundingClientRect().top <= pivot) {
          activeId = sec.id;
        }
      });

      navLinks.forEach((a) => {
        a.classList.toggle('is-active', a.getAttribute('data-nav-target') === activeId);
      });
      railLinks.forEach((a) => {
        a.classList.toggle('is-active', a.getAttribute('data-nav-target') === activeId);
      });
    }

    function onScroll() {
      if (!ticking) {
        ticking = true;
        window.requestAnimationFrame(update);
      }
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll, { passive: true });
    update();
  }

  function initDigitRollers() {
    const rollers = Array.from(document.querySelectorAll('[data-roller]'));
    if (!rollers.length) return;

    function buildRoller(node) {
      const targetStr = (node.getAttribute('data-target') || '0').trim();
      const suffix = node.getAttribute('data-suffix') || '';
      node.textContent = '';

      const strips = [];
      Array.from(targetStr).forEach((ch, idx) => {
        if (!/\d/.test(ch)) {
          node.appendChild(el('span', '', ch));
          return;
        }
        const digitWrap = el('span', 'roller-digit');
        const strip = el('span', 'roller-strip');
        strip.style.setProperty('--digit-delay', `${120 + idx * 130}ms`);
        for (let d = 0; d <= 9; d++) {
          strip.appendChild(el('span', '', String(d)));
        }
        digitWrap.appendChild(strip);
        node.appendChild(digitWrap);
        strips.push({ strip, target: Number(ch) });
      });

      if (suffix) {
        node.appendChild(el('span', 'roller-suffix', suffix));
      }

      function settle(instant) {
        strips.forEach(({ strip, target }) => {
          if (instant) strip.style.transition = 'none';
          strip.style.transform = `translateY(${-target * 1.08}em)`;
        });
      }

      if (reducedMotionQuery.matches) {
        settle(true);
        return;
      }

      if ('IntersectionObserver' in window) {
        const io = new IntersectionObserver(
          (entries) => {
            entries.forEach((entry) => {
              if (entry.isIntersecting) {
                settle(false);
                io.disconnect();
              }
            });
          },
          { threshold: 0.2 }
        );
        io.observe(node);
      } else {
        settle(false);
      }
    }

    rollers.forEach(buildRoller);
  }

  function initPopUpChoreography() {
    const targets = () => Array.from(document.querySelectorAll('.pop-text, .pop-obj'));

    if (reducedMotionQuery.matches) {
      targets().forEach((n) => n.classList.add('is-popped'));
      return;
    }

    let rafId = 0;

    function evaluate() {
      rafId = 0;
      const vh = window.innerHeight || 900;
      targets().forEach((node) => {
        const rect = node.getBoundingClientRect();
        if (rect.top <= vh * 0.92) {
          node.classList.add('is-popped');
        } else if (rect.top > vh * 1.14) {
          node.classList.remove('is-popped');
        }
      });
    }

    function schedule() {
      if (!rafId) {
        rafId = window.requestAnimationFrame(evaluate);
      }
    }

    window.addEventListener('scroll', schedule, { passive: true });
    window.addEventListener('resize', schedule, { passive: true });
    evaluate();
  }

  function initPointerCraft() {
    const fineDesktop =
      window.matchMedia('(pointer: fine) and (min-width: 1025px)').matches &&
      !reducedMotionQuery.matches;

    if (fineDesktop) {
      const dot = document.getElementById('cursorDot');
      const frame = document.getElementById('cursorFrame');
      if (dot && frame) {
        document.documentElement.classList.add('has-cursor');
        let tx = -100;
        let ty = -100;
        let fx = -100;
        let fy = -100;

        window.addEventListener(
          'pointermove',
          (e) => {
            tx = e.clientX;
            ty = e.clientY;
            dot.style.transform = `translate3d(${tx - 2.5}px, ${ty - 2.5}px, 0)`;
          },
          { passive: true }
        );

        document.addEventListener('pointerover', (e) => {
          const hit = e.target.closest('a, button, input, [data-module-id]');
          frame.classList.toggle('is-active', Boolean(hit));
        });

        function tick() {
          fx += (tx - fx) * 0.16;
          fy += (ty - fy) * 0.16;
          const half = frame.classList.contains('is-active') ? 20 : 13;
          frame.style.transform = `translate3d(${fx - half}px, ${fy - half}px, 0)`;
          window.requestAnimationFrame(tick);
        }
        window.requestAnimationFrame(tick);
      }
    }

    document.querySelectorAll('.flagship-row').forEach((row) => {
      row.addEventListener(
        'pointermove',
        (e) => {
          const r = row.getBoundingClientRect();
          row.style.setProperty('--mx', `${e.clientX - r.left}px`);
          row.style.setProperty('--my', `${e.clientY - r.top}px`);
        },
        { passive: true }
      );
    });
  }

  function initRollerShowcase() {
    const viewport = document.getElementById('rollerTrack');
    const prevBtn = document.getElementById('rollerPrev');
    const nextBtn = document.getElementById('rollerNext');
    if (!viewport) return;

    function stepBy(dir) {
      const slide = viewport.querySelector('.roller-slide');
      const distance = slide ? slide.getBoundingClientRect().width + 18 : 410;
      viewport.scrollBy({
        left: dir * distance,
        behavior: reducedMotionQuery.matches ? 'auto' : 'smooth',
      });
    }

    prevBtn?.addEventListener('click', () => stepBy(-1));
    nextBtn?.addEventListener('click', () => stepBy(1));

    let isDown = false;
    let startX = 0;
    let startScroll = 0;
    let moved = false;

    viewport.addEventListener('pointerdown', (e) => {
      if (e.target.closest('button, a')) return;
      isDown = true;
      moved = false;
      startX = e.clientX;
      startScroll = viewport.scrollLeft;
      viewport.classList.add('is-dragging');
    });

    window.addEventListener('pointermove', (e) => {
      if (!isDown) return;
      const dx = e.clientX - startX;
      if (Math.abs(dx) > 5) moved = true;
      viewport.scrollLeft = startScroll - dx * 1.25;
    });

    window.addEventListener('pointerup', () => {
      if (!isDown) return;
      isDown = false;
      viewport.classList.remove('is-dragging');
      if (moved) {
        viewport.dataset.suppressClick = '1';
        window.setTimeout(() => delete viewport.dataset.suppressClick, 60);
      }
    });
  }

  function initInstrumentFilters() {
    const bar = document.getElementById('filterTabs');
    if (!bar) return;

    bar.addEventListener('click', (e) => {
      const btn = e.target.closest('.filter-tab[data-filter]');
      if (!btn) return;
      const nextFilter = btn.getAttribute('data-filter') || 'all';
      if (nextFilter === currentFilter) return;
      currentFilter = nextFilter;

      bar.querySelectorAll('.filter-tab').forEach((t) => {
        const active = t === btn;
        t.classList.toggle('is-active', active);
        t.setAttribute('aria-selected', String(active));
      });

      renderInstrumentGrid();
    });
  }

  function wireSafariClosedByAnyFallback(dialog) {
    if ('closedBy' in HTMLDialogElement.prototype) return;
    const isOutside = (e) => {
      const r = dialog.getBoundingClientRect();
      return e.clientX < r.left || e.clientX > r.right || e.clientY < r.top || e.clientY > r.bottom;
    };
    let pressedOutside = false;
    dialog.addEventListener('pointerdown', (e) => {
      pressedOutside = isOutside(e);
    });
    dialog.addEventListener('pointerup', (e) => {
      if (pressedOutside && isOutside(e)) dialog.close();
    });
  }

  function initDialogs() {
    const drawer = document.getElementById('navDrawer');
    const menuToggle = document.getElementById('menuToggle');
    const drawerClose = document.getElementById('drawerClose');

    if (drawer && menuToggle) {
      wireSafariClosedByAnyFallback(drawer);

      menuToggle.addEventListener('click', () => {
        drawer.showModal();
        menuToggle.setAttribute('aria-expanded', 'true');
      });

      drawerClose?.addEventListener('click', () => drawer.close());

      drawer.addEventListener('close', () => {
        menuToggle.setAttribute('aria-expanded', 'false');
      });

      drawer.querySelectorAll('a[href^="#"]').forEach((link) => {
        link.addEventListener('click', () => drawer.close());
      });
    }

    const moduleDialog = document.getElementById('moduleDialog');
    const moduleClose = document.getElementById('moduleDialogClose');
    const moduleCloseBtn = document.getElementById('moduleDialogCloseBtn');

    if (moduleDialog) {
      wireSafariClosedByAnyFallback(moduleDialog);

      moduleClose?.addEventListener('click', () => moduleDialog.close());
      moduleCloseBtn?.addEventListener('click', () => moduleDialog.close());

      document.addEventListener('click', (e) => {
        const trigger = e.target.closest('[data-module-id]');
        if (!trigger) return;
        const roller = trigger.closest('#rollerTrack');
        if (roller && roller.dataset.suppressClick === '1') return;

        const modId = trigger.getAttribute('data-module-id');
        const mod = MODULES.find((m) => m.id === modId);
        if (!mod) return;

        openModuleDialog(mod, moduleDialog);
      });
    }
  }

  function openModuleDialog(mod, dialog) {
    const dict = I18N[currentLang];
    const kicker = document.getElementById('moduleDialogKicker');
    const title = document.getElementById('moduleDialogTitle');
    const summary = document.getElementById('moduleDialogSummary');
    const specs = document.getElementById('moduleDialogSpecs');
    const tags = document.getElementById('moduleDialogTags');
    const highlights = document.getElementById('moduleDialogHighlights');
    const primaryLink = document.getElementById('moduleDialogPrimary');

    if (kicker) kicker.textContent = `${dict['modal.kickerPrefix']} ${mod.num} · ${mod.badge[currentLang]}`;
    if (title) title.textContent = mod.title[currentLang];
    if (summary) summary.textContent = mod.summary[currentLang];

    if (specs) {
      specs.textContent = '';
      mod.specs[currentLang].forEach(([k, v]) => {
        const cell = el('div', 'spec-cell');
        cell.appendChild(el('div', 'spec-key', k));
        cell.appendChild(el('div', 'spec-val', v));
        specs.appendChild(cell);
      });
    }

    if (tags) {
      tags.textContent = '';
      mod.tags.forEach((t) => tags.appendChild(el('span', 'tag-chip', t)));
    }

    if (highlights) {
      highlights.textContent = '';
      mod.highlights[currentLang].forEach((item) => {
        highlights.appendChild(el('li', '', item));
      });
    }

    if (primaryLink) {
      if (mod.verifyEnabled) {
        primaryLink.href = '/verify';
        primaryLink.removeAttribute('target');
        primaryLink.removeAttribute('rel');
        primaryLink.textContent = dict['modal.ctaVerify'];
      } else {
        primaryLink.href = PLAY_STORE_URL;
        primaryLink.target = '_blank';
        primaryLink.rel = 'noopener noreferrer';
        primaryLink.textContent = dict['modal.ctaPlay'];
      }
    }

    dialog.showModal();
  }

  function updateMotionButtons() {
    const dict = I18N[currentLang];
    const label = motionPaused ? dict['motion.resume'] : dict['motion.pause'];
    document.querySelectorAll('[data-motion-toggle]').forEach((btn) => {
      btn.textContent = label;
    });
  }

  function initMotionToggle() {
    const band = document.getElementById('kineticBand');
    const footer = document.getElementById('mainFooter');

    document.querySelectorAll('[data-motion-toggle]').forEach((btn) => {
      btn.addEventListener('click', () => {
        motionPaused = !motionPaused;
        band?.classList.toggle('is-paused', motionPaused);
        footer?.classList.toggle('is-paused', motionPaused);
        updateMotionButtons();
      });
    });
  }

  function initLangSwitcher() {
    document.querySelectorAll('[data-lang-btn]').forEach((btn) => {
      btn.addEventListener('click', () => {
        const next = btn.getAttribute('data-lang-btn');
        if (next !== 'id' && next !== 'en') return;
        if (next === currentLang) return;
        currentLang = next;
        localStorage.setItem(STORAGE_LANG_KEY, currentLang);
        applyTranslations();
      });
    });
  }

  function initQuickVerifyForm() {
    const form = document.getElementById('quickVerifyForm');
    const input = document.getElementById('quick-cert-code');
    if (!form || !input) return;

    input.addEventListener('input', () => {
      const upper = input.value.toUpperCase();
      if (input.value !== upper) input.value = upper;
    });

    form.addEventListener('submit', () => {
      input.value = input.value.trim().toUpperCase();
    });
  }

  document.addEventListener('DOMContentLoaded', () => {
    initLangSwitcher();
    initMotionToggle();
    initInstrumentFilters();
    initRollerShowcase();
    initDialogs();
    initQuickVerifyForm();
    applyTranslations();
    initDigitRollers();
    initScrollOrchestrator();
    initPopUpChoreography();
    initPointerCraft();
  });
})();
