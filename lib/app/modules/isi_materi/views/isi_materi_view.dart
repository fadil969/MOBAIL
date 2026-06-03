import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../models/materi_model.dart';
import '../controllers/isi_materi_controller.dart';

class IsiMateriView extends GetView<IsiMateriController> {
  const IsiMateriView({Key? key}) : super(key: key);

  // ── Data konten per bahasa ─────────────────────────────────────────────────
  static const Map<String, _MateriData> _konten = {
    // ── JAWA ──────────────────────────────────────────────────────────────────
    'jawa': _MateriData(
      judulPoint2: 'Tingkatan Bahasa Jawa',
      isiPoint1:
          'Bahasa Jawa adalah bahasa daerah yang digunakan oleh '
          'masyarakat Jawa dan merupakan bahasa daerah dengan jumlah penutur '
          'terbesar di Indonesia, sekitar 75–82 juta orang. Bahasa ini berasal '
          'dari perkembangan Bahasa Jawa Kuno dan Jawa Tengahan serta termasuk '
          'dalam rumpun bahasa Austronesia. Digunakan secara luas di Jawa '
          'Tengah, Jawa Timur, dan Daerah Istimewa Yogyakarta.',
      isiPoint2:
          'Bahasa Jawa memiliki sistem tingkatan tutur yang disebut '
          'Unggah-Ungguh Basa, yang mencerminkan nilai kesopanan dan hierarki '
          'sosial. Ada tiga tingkatan utama:\n\n'
          '• Ngoko — digunakan antara teman sebaya atau orang yang sudah '
          'akrab. Contoh: "Kowe arep menyang ngendi?" (Kamu mau ke mana?)\n\n'
          '• Madya — tingkatan menengah, lebih sopan dari ngoko namun '
          'tidak seresmi krama. Dipakai dalam percakapan sehari-hari yang '
          'memerlukan sedikit kesopanan.\n\n'
          '• Krama — digunakan untuk menghormati orang yang lebih tua, '
          'lebih tinggi derajatnya, atau belum akrab. Contoh: "Panjenengan '
          'badhe tindak pundi?" (Anda mau ke mana?)\n\n'
          'Sistem ini mengajarkan kepekaan sosial sejak dini dan menjadi '
          'cerminan budaya Jawa yang kaya.',
      kosakata: [
        _Vocab('Makan', 'Dhahar / Mangan'),
        _Vocab('Minum', 'Ngunjuk / Ngombe'),
        _Vocab('Tidur', 'Sare / Turu'),
        _Vocab('Pergi', 'Tindak / Lunga'),
        _Vocab('Datang', 'Rawuh / Teko'),
        _Vocab('Selamat Pagi', 'Sugeng Enjing'),
        _Vocab('Selamat Siang', 'Sugeng Siang'),
        _Vocab('Selamat Sore', 'Sugeng Sonten'),
        _Vocab('Selamat Malam', 'Sugeng Dalu'),
        _Vocab('Terima Kasih', 'Matur Nuwun'),
        _Vocab('Mohon Maaf', 'Pangapunten'),
        _Vocab('Minta Tolong', 'Nyuwun Tulung'),
      ],
    ),

    // ── BALI ──────────────────────────────────────────────────────────────────
    'bali': _MateriData(
      judulPoint2: 'Tingkatan Bahasa Bali',
      isiPoint1:
          'Bahasa Bali adalah bahasa daerah yang dituturkan oleh '
          'masyarakat Bali dan sebagian wilayah Lombok Barat. Bahasa ini '
          'termasuk dalam rumpun Austronesia, berkerabat dekat dengan Bahasa '
          'Jawa Kuno, dan memiliki aksara sendiri yang disebut Aksara Bali '
          '(Hanacaraka). Jumlah penuturnya diperkirakan sekitar 3,9 juta orang.',
      isiPoint2:
          'Seperti Bahasa Jawa, Bahasa Bali juga memiliki sistem '
          'tingkatan tutur yang disebut Sor-Singgih Basa, mencerminkan '
          'tatanan sosial masyarakat Hindu Bali:\n\n'
          '• Bali Alus (Bahasa Halus) — digunakan kepada orang yang '
          'dihormati, kaum Brahmana, atau dalam upacara keagamaan. Contoh: '
          '"Driki napi?" (Di sini ada apa?)\n\n'
          '• Bali Madya — tingkatan menengah yang dipakai dalam percakapan '
          'formal namun tidak terlalu resmi.\n\n'
          '• Bali Kasar (Bahasa Kasar) — digunakan antara teman sebaya '
          'yang sudah sangat akrab, atau kadang dipakai tanpa kesadaran '
          'tingkatan. Contoh: "Kija cai?" (Kamu mau ke mana?)\n\n'
          'Sistem ini erat kaitannya dengan sistem kasta (Warna) dalam '
          'masyarakat Bali.',
      kosakata: [
        _Vocab('Satu', 'Siki / Besik'),
        _Vocab('Dua', 'Dua'),
        _Vocab('Tiga', 'Telu'),
        _Vocab('Makan', 'Naar / Ngajeng'),
        _Vocab('Air', 'Yeh / Toya'),
        _Vocab('Selamat Pagi', 'Rahajeng Semeng'),
        _Vocab('Selamat Sore', 'Rahajeng Sore'),
        _Vocab('Terima Kasih', 'Suksma'),
        _Vocab('Permisi', 'Nunas Ica'),
        _Vocab('Tidak', 'Tusing / Nenten'),
        _Vocab('Iya / Ya', 'Inggih'),
        _Vocab('Rumah', 'Umah / Griya'),
      ],
    ),

    // ── BANJAR ────────────────────────────────────────────────────────────────
    'banjar': _MateriData(
      judulPoint2: 'Keunikan Bahasa Banjar',
      isiPoint1:
          'Bahasa Banjar adalah bahasa daerah masyarakat Banjar yang '
          'mendiami Kalimantan Selatan, sebagian Kalimantan Tengah, dan '
          'Kalimantan Timur. Bahasa ini merupakan lingua franca di seluruh '
          'wilayah Kalimantan dengan penutur sekitar 3,5–4 juta orang. '
          'Termasuk rumpun Melayu dalam keluarga Austronesia.',
      isiPoint2:
          'Bahasa Banjar memiliki beberapa keunikan yang '
          'membedakannya dari bahasa daerah lain:\n\n'
          '• Dua dialek utama: Banjar Hulu (daerah pedalaman, lebih '
          'kuno) dan Banjar Kuala (daerah pesisir, lebih dipengaruhi '
          'Melayu). Kedua dialek ini dapat saling dipahami.\n\n'
          '• Lingua franca Kalimantan — Bahasa Banjar digunakan sebagai '
          'bahasa penghubung antar suku di Kalimantan, termasuk suku '
          'Dayak, Jawa, dan Bugis yang tinggal di sana.\n\n'
          '• Pengaruh multi-etnis — kosakata Bahasa Banjar menyerap '
          'banyak unsur dari Bahasa Jawa (pengaruh kerajaan Demak), '
          'Bahasa Arab (pengaruh Islam), dan Bahasa Melayu Tua.\n\n'
          '• Tidak mengenal tingkatan tutur seperti Jawa/Bali — '
          'komunikasi cenderung egaliter dan langsung.',
      kosakata: [
        _Vocab('Apa kabar?', 'Apa banar?'),
        _Vocab('Baik / Bagus', 'Banar'),
        _Vocab('Makan', 'Makan / Mandulang'),
        _Vocab('Minum', 'Minum'),
        _Vocab('Pergi', 'Tulak'),
        _Vocab('Datang', 'Datang / Tiba'),
        _Vocab('Rumah', 'Rumah / Banua'),
        _Vocab('Air', 'Banyu'),
        _Vocab('Terima Kasih', 'Hatur Suksma / Makasih'),
        _Vocab('Ya / Iya', 'Iih'),
        _Vocab('Tidak', 'Kada'),
        _Vocab('Di mana?', 'Di mana?'),
      ],
    ),

    // ── MINANGKABAU ───────────────────────────────────────────────────────────
    'minangkabau': _MateriData(
      judulPoint2: 'Keunikan & Penggunaan dalam Adat Minangkabau',
      isiPoint1:
          'Bahasa Minangkabau adalah bahasa daerah masyarakat '
          'Minangkabau yang mendiami Sumatera Barat, Riau, Jambi, dan '
          'komunitas perantau di seluruh Indonesia bahkan mancanegara. '
          'Penuturnya diperkirakan mencapai 6–7 juta orang. Bahasa ini '
          'sangat berkerabat dengan Bahasa Melayu dan menjadi salah satu '
          'sumber kosakata Bahasa Indonesia modern.',
      isiPoint2:
          'Bahasa Minangkabau memegang peran sentral dalam kehidupan '
          'adat Minangkabau yang matrilineal (garis keturunan ibu):\n\n'
          '• Pasambahan — bahasa resmi adat Minangkabau yang digunakan '
          'dalam upacara adat seperti pernikahan, pengangkatan penghulu '
          '(kepala adat), dan musyawarah kaum. Bahasa ini sangat kaya '
          'kiasan dan pantun.\n\n'
          '• Petatah-Petitih — peribahasa khas Minangkabau yang menjadi '
          'pedoman hidup. Contoh: "Alam takambang jadi guru" (alam '
          'terkembang menjadi guru — belajarlah dari alam).\n\n'
          '• Pantun dan Gurindam — bentuk sastra lisan Minangkabau yang '
          'disampaikan dalam dialek dan ungkapan khas setempat.\n\n'
          '• Bahasa pergaulan sehari-hari — berbeda dengan bahasa adat '
          'yang formal, bahasa pergaulan lebih santai dan bervariasi '
          'menurut daerah (dialek Padang, Pariaman, Payakumbuh, dll).',
      kosakata: [
        _Vocab('Apa kabar?', 'Baa kaba?'),
        _Vocab('Baik', 'Elok / Baik'),
        _Vocab('Makan', 'Makan'),
        _Vocab('Minum', 'Minum'),
        _Vocab('Pergi', 'Pai'),
        _Vocab('Pulang', 'Pulang / Balik'),
        _Vocab('Rumah', 'Rumah Gadang'),
        _Vocab('Ibu', 'Amak / Mandeh'),
        _Vocab('Ayah', 'Apak / Bapak'),
        _Vocab('Terima Kasih', 'Tarimo kasih'),
        _Vocab('Tidak', 'Indak / Ndak'),
        _Vocab('Ya', 'Iyo'),
      ],
    ),

    // ── GORONTALO ─────────────────────────────────────────────────────────────
    'gorontalo': _MateriData(
      judulPoint2: 'Ciri Khas Bahasa Gorontalo',
      isiPoint1:
          'Bahasa Gorontalo adalah bahasa daerah masyarakat Gorontalo '
          'di Provinsi Gorontalo, Sulawesi Utara. Penuturnya sekitar '
          '900 ribu hingga 1 juta orang. Bahasa ini termasuk rumpun '
          'Gorontalo-Mongondow dalam keluarga Austronesia dan memiliki '
          'sejarah panjang sebagai bahasa kerajaan Gorontalo yang berdiri '
          'sejak abad ke-14.',
      isiPoint2:
          'Bahasa Gorontalo memiliki beberapa ciri khas yang '
          'membedakannya dari bahasa daerah Sulawesi lainnya:\n\n'
          '• Sistem bunyi (fonologi) khas — Bahasa Gorontalo memiliki '
          'bunyi konsonan glotal (hamzah) yang sering muncul di akhir '
          'kata, dan vokal panjang yang membedakan makna.\n\n'
          '• Dua ragam bahasa — terdapat bahasa sehari-hari (Bahasa '
          'Gorontalo biasa) dan bahasa resmi adat yang disebut Bahasa '
          'Upacara, digunakan dalam prosesi adat dan pemerintahan '
          'tradisional.\n\n'
          '• Sistem sapaan kekerabatan yang kaya — Bahasa Gorontalo '
          'memiliki kata sapaan yang sangat rinci untuk menunjukkan '
          'posisi dalam keluarga besar.\n\n'
          '• Pengaruh Islam sangat kuat — banyak kosakata serapan dari '
          'Bahasa Arab dan Melayu masuk sejak Islam berkembang di '
          'Gorontalo abad ke-17.',
      kosakata: [
        _Vocab('Selamat datang', 'Mohileyiya'),
        _Vocab('Terima kasih', 'Motota'),
        _Vocab('Ya', 'Io'),
        _Vocab('Tidak', 'Dila'),
        _Vocab('Makan', 'Momia'),
        _Vocab('Minum', 'Mobui'),
        _Vocab('Air', 'Eya'),
        _Vocab('Rumah', 'Bele'),
        _Vocab('Orang tua', 'Totua'),
        _Vocab('Anak', 'Wumbato'),
        _Vocab('Pergi', 'Molali'),
        _Vocab('Di mana?', 'Olo?'),
      ],
    ),

    // ── BUGIS ─────────────────────────────────────────────────────────────────
    'bugis': _MateriData(
      judulPoint2: 'Keunikan Bahasa Bugis',
      isiPoint1:
          'Bahasa Bugis adalah bahasa daerah suku Bugis yang '
          'merupakan suku terbesar di Sulawesi Selatan. Penuturnya '
          'diperkirakan mencapai 4–5 juta orang dan tersebar luas di '
          'seluruh Indonesia karena tradisi merantau (mappasoro) suku '
          'Bugis. Bahasa ini termasuk rumpun Sulawesi Selatan dalam '
          'keluarga Austronesia.',
      isiPoint2:
          'Bahasa Bugis memiliki sejumlah keunikan yang '
          'membuatnya istimewa:\n\n'
          '• Aksara Lontara — Bahasa Bugis memiliki aksara tradisional '
          'sendiri yang disebut Aksara Lontara atau Sure\'. Aksara ini '
          'bersifat silabis (setiap huruf mewakili suku kata) dan '
          'digunakan untuk menuliskan naskah-naskah kuno seperti I '
          'La Galigo, salah satu karya sastra terpanjang di dunia.\n\n'
          '• Kosakata gender (bissu) — Bahasa Bugis mengenal konsep '
          'gender ke-lima (bissu) yang tercermin dalam sistem '
          'kosakatanya, sesuatu yang langka dalam bahasa-bahasa '
          'di dunia.\n\n'
          '• Bahasa pelayaran — karena suku Bugis dikenal sebagai '
          'pelaut ulung, Bahasa Bugis kaya akan kosakata kelautan, '
          'navigasi bintang, dan perdagangan antarpulau.\n\n'
          '• Ungkapan ada tongeng — "perkataan yang benar/jujur", '
          'menjadi nilai inti dalam budaya Bugis.',
      kosakata: [
        _Vocab('Apa kabar?', 'Aga kareba?'),
        _Vocab('Baik', 'Madeceng'),
        _Vocab('Terima kasih', 'Mauliate / Engkalingai'),
        _Vocab('Ya', 'Engka'),
        _Vocab('Tidak', 'Dé\''),
        _Vocab('Makan', 'Manre\''),
        _Vocab('Minum', 'Inru\''),
        _Vocab('Air', 'Wae'),
        _Vocab('Rumah', 'Bola'),
        _Vocab('Pergi', 'Lao'),
        _Vocab('Orang', 'To'),
        _Vocab('Besar', 'Abborong'),
      ],
    ),

    // ── DANI ──────────────────────────────────────────────────────────────────
    'dani': _MateriData(
      judulPoint2: 'Ciri Khas Bahasa Dani',
      isiPoint1:
          'Bahasa Dani adalah bahasa yang dituturkan oleh suku '
          'Dani di Lembah Baliem, Pegunungan Tengah Papua. Penuturnya '
          'diperkirakan sekitar 180.000–200.000 orang. Bahasa Dani '
          'termasuk keluarga bahasa Trans-Nugini (Papua), bukan '
          'Austronesia seperti kebanyakan bahasa Indonesia lainnya, '
          'sehingga strukturnya sangat berbeda dari bahasa-bahasa '
          'Nusantara pada umumnya.',
      isiPoint2:
          'Bahasa Dani memiliki ciri-ciri khas yang sangat '
          'membedakannya dari bahasa Austronesia:\n\n'
          '• Tata bahasa aglutinatif — Bahasa Dani menggabungkan '
          'banyak morfem (satuan makna) dalam satu kata panjang untuk '
          'menyatakan ide yang dalam Bahasa Indonesia memerlukan '
          'beberapa kata.\n\n'
          '• Urutan kata: Objek–Verba — berbeda dengan Bahasa '
          'Indonesia (Subjek–Predikat–Objek), Bahasa Dani cenderung '
          'menempatkan objek sebelum kata kerja.\n\n'
          '• Kosakata alam dan ritual — sangat kaya dalam hal '
          'istilah pertanian ubi jalar (hipere), peternakan babi, '
          'upacara suku, dan perang antar klen.\n\n'
          '• Tidak memiliki tradisi tulis — Bahasa Dani secara '
          'historis adalah bahasa lisan yang diwariskan melalui '
          'tutur (cerita rakyat, nyanyian, upacara), baru ditulis '
          'menggunakan alfabet Latin oleh misionaris sejak '
          'pertengahan abad ke-20.',
      kosakata: [
        _Vocab('Ya', 'O'),
        _Vocab('Tidak', 'Mbue'),
        _Vocab('Air', 'Ele'),
        _Vocab('Api', 'Ake'),
        _Vocab('Ubi jalar', 'Hipere'),
        _Vocab('Babi', 'Wam'),
        _Vocab('Orang / Manusia', 'Ap'),
        _Vocab('Perempuan', 'Ami'),
        _Vocab('Laki-laki', 'Ap Kain'),
        _Vocab('Rumah', 'Honai (rumah tradisional)'),
        _Vocab('Satu', 'Meke'),
        _Vocab('Dua', 'Hanekon'),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final materi = controller.materi.value;
      final displayName = _firstNonEmpty([
        materi?.name,
        controller.name,
        'Bahasa ${_capitalize(controller.bahasa)}',
      ]);
      final displayImage = _firstNonEmpty([materi?.image, controller.image]);
      final displayImageUrl = _firstNonEmpty([
        materi?.imageUrl,
        controller.imageUrl,
      ]);
      final firestorePoints = materi?.konten ?? [];
      final points = _displayPoints(
        firestorePoints: firestorePoints,
        description: _firstNonEmpty([
          materi?.description,
          controller.description,
        ]),
        bahasa: controller.bahasa,
        displayName: displayName,
      );

      return Scaffold(
        body: Stack(
          children: [
            // ── Background gambar — sama persis dengan gambar di list materi ──
            Container(
              height: 300,
              width: double.infinity,
              child: _buildMaterialImage(displayImage, displayImageUrl),
            ),

            Column(
              children: [
                // ── Tombol back & favorit ────────────────────────────────
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back
                        InkWell(
                          onTap: controller.goBack,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade700,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),

                        // Simpan / Favorit
                        Obx(
                          () => InkWell(
                            onTap: () => controller.toggleFavorite(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade700,
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                controller.isFavorite.value
                                    ? 'gambar/icon/hati2.png'
                                    : 'gambar/icon/hati1.png',
                                width: 24,
                                height: 24,
                                errorBuilder: (_, __, ___) => Icon(
                                  controller.isFavorite.value
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 100),

                // ── Konten utama ─────────────────────────────────────────
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1565C0),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          children: [
                            // Judul
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Yuk cari tahu lebih dalam tentang $displayName!',
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            // ── Point 1: Apa itu bahasa ini? ──────────────
                            if (points.isEmpty)
                              _buildExpandableCard(
                                title: 'Konten Materi',
                                content: 'Konten materi belum tersedia.',
                              )
                            else
                              ...List.generate(points.length, (index) {
                                final point = points[index];
                                return Padding(
                                  padding: EdgeInsets.only(
                                    bottom: index == points.length - 1 ? 0 : 16,
                                  ),
                                  child: _buildExpandableCard(
                                    title: _firstNonEmpty([
                                      point.judul,
                                      'Point ${index + 1}',
                                    ]),
                                    content: _pointContent(point),
                                  ),
                                );
                              }),

                            // ── Point 2: Dinamis per bahasa ───────────────

                            // ── Point 3: Contoh kata ──────────────────────
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }

  // ── Builder helpers ─────────────────────────────────────────────────────────
  Widget _buildMaterialImage(String image, String imageUrl) {
    final trimmedImageUrl = imageUrl.trim();
    final trimmedImage = image.trim();

    if (trimmedImageUrl.isNotEmpty) {
      return Image.network(
        trimmedImageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(color: const Color(0xFF1565C0));
        },
      );
    }

    return Image.asset(
      trimmedImage,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(color: const Color(0xFF1565C0));
      },
    );
  }

  List<MateriKonten> _fallbackPoints(String bahasa, String displayName) {
    final data = _konten[bahasa.toLowerCase()];
    if (data == null) return [];
    return [
      MateriKonten(
        tipe: 'teks',
        judul: 'Apa itu $displayName?',
        teks: data.isiPoint1,
      ),
      MateriKonten(tipe: 'teks', judul: data.judulPoint2, teks: data.isiPoint2),
      MateriKonten(
        tipe: 'kosakata',
        judul: 'Contoh Kata dalam $displayName',
        items: data.kosakata
            .map((v) => {'indonesia': v.indonesia, 'bahasa': v.bahasa})
            .toList(),
      ),
    ];
  }

  List<MateriKonten> _displayPoints({
    required List<MateriKonten> firestorePoints,
    required String description,
    required String bahasa,
    required String displayName,
  }) {
    if (firestorePoints.isEmpty) {
      return _fallbackPoints(bahasa, displayName);
    }

    final cleanedPoints = firestorePoints.take(3).map((point) {
      final pointText = point.teks?.trim() ?? '';
      if (description.trim().isNotEmpty && pointText == description.trim()) {
        return MateriKonten(
          tipe: point.tipe,
          judul: point.judul,
          items: point.items,
        );
      }
      return point;
    }).toList();

    final hasVisibleContent = cleanedPoints.any((point) {
      final text = point.teks?.trim() ?? '';
      final items = point.items ?? [];
      return text.isNotEmpty || items.isNotEmpty;
    });

    return hasVisibleContent
        ? cleanedPoints
        : _fallbackPoints(bahasa, displayName);
  }

  dynamic _pointContent(MateriKonten point) {
    final text = point.teks?.trim() ?? '';
    if (text.isNotEmpty) return text;

    final items = point.items ?? [];
    if (items.isEmpty) return '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        final values = item.values.where((value) => value.trim().isNotEmpty);
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            values.join(' = '),
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExpandableCard({
    required String title,
    required dynamic content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Theme(
        data: ThemeData(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1565C0),
            ),
          ),
          iconColor: const Color(0xFF1565C0),
          collapsedIconColor: const Color(0xFF1565C0),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: content is String
                  ? Text(
                      content,
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.black87,
                        height: 1.6,
                      ),
                    )
                  : content,
            ),
          ],
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  String _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim() ?? '';
      if (trimmed.isNotEmpty) return trimmed;
    }
    return '';
  }
}

// ── Model data konten materi ─────────────────────────────────────────────────
class _MateriData {
  final String judulPoint2;
  final String isiPoint1;
  final String isiPoint2;
  final List<_Vocab> kosakata;

  const _MateriData({
    required this.judulPoint2,
    required this.isiPoint1,
    required this.isiPoint2,
    required this.kosakata,
  });
}

class _Vocab {
  final String indonesia;
  final String bahasa;
  const _Vocab(this.indonesia, this.bahasa);
}
