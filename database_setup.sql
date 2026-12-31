SET SQL_SAFE_UPDATES = 0;
SET FOREIGN_KEY_CHECKS = 0;

-- =====================================================================
-- 1. ESKİ TABLOLARI TEMİZLEME (DDL)
-- =====================================================================
DROP TABLE IF EXISTS KULLANICI_BENZERLIK;
DROP TABLE IF EXISTS KULLANICI_KATEGORI_TERCIH;
DROP TABLE IF EXISTS KULLANICI_ETKILESIMI;
DROP TABLE IF EXISTS VIDEO_KATEGORI;
DROP TABLE IF EXISTS KATEGORI;
DROP TABLE IF EXISTS VIDEO;
DROP TABLE IF EXISTS KULLANICI;

-- =====================================================================
-- 2. YENİ KUSURSUZ TABLOLARIN OLUŞTURULMASI (DDL)
-- =====================================================================
CREATE TABLE KULLANICI (
    kullanici_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_adi VARCHAR(50) NOT NULL UNIQUE,
    eposta VARCHAR(100) NOT NULL UNIQUE,
    sifre_hash VARCHAR(256) NOT NULL,
    kayit_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE VIDEO (
    video_id INT AUTO_INCREMENT PRIMARY KEY,
    baslik VARCHAR(255) NOT NULL,
    uzunluk_saniye INT NOT NULL,
    is_mock TINYINT(1) DEFAULT 0,
    yuklenme_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE KATEGORI (
    kategori_id INT AUTO_INCREMENT PRIMARY KEY,
    kategori_adi VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE VIDEO_KATEGORI (
    video_id INT,
    kategori_id INT,
    PRIMARY KEY (video_id, kategori_id),
    FOREIGN KEY (video_id) REFERENCES VIDEO(video_id) ON DELETE CASCADE,
    FOREIGN KEY (kategori_id) REFERENCES KATEGORI(kategori_id) ON DELETE CASCADE
);

CREATE TABLE KULLANICI_ETKILESIMI (
    islem_id INT AUTO_INCREMENT PRIMARY KEY,
    kullanici_id INT,
    video_id INT,
    islem_tipi VARCHAR(20) NOT NULL,
    islem_tarihi DATETIME DEFAULT CURRENT_TIMESTAMP,
    izleme_suresi_saniye INT NOT NULL DEFAULT 0,
    izlenme_yuzdesi DECIMAL(5,2) NOT NULL DEFAULT 0.00,
    etkilesim_puani DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    FOREIGN KEY (kullanici_id) REFERENCES KULLANICI(kullanici_id) ON DELETE CASCADE,
    FOREIGN KEY (video_id) REFERENCES VIDEO(video_id) ON DELETE CASCADE
);

CREATE TABLE KULLANICI_KATEGORI_TERCIH (
    kullanici_id INT,
    kategori_id INT,
    agirlik_puani DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    son_guncelleme DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (kullanici_id, kategori_id),
    FOREIGN KEY (kullanici_id) REFERENCES KULLANICI(kullanici_id) ON DELETE CASCADE,
    FOREIGN KEY (kategori_id) REFERENCES KATEGORI(kategori_id) ON DELETE CASCADE
);

CREATE TABLE KULLANICI_BENZERLIK (
    kullanici_1_id INT,
    kullanici_2_id INT,
    benzerlik_skoru DECIMAL(5,2) NOT NULL,
    son_hesaplanma DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (kullanici_1_id, kullanici_2_id),
    FOREIGN KEY (kullanici_1_id) REFERENCES KULLANICI(kullanici_id) ON DELETE CASCADE,
    FOREIGN KEY (kullanici_2_id) REFERENCES KULLANICI(kullanici_id) ON DELETE CASCADE
);

-- =====================================================================
-- 3. KATEGORİ VERİLERİNİN YÜKLENMESİ (DML)
-- =====================================================================
INSERT INTO KATEGORI (kategori_id, kategori_adi) VALUES 
(1, 'Sokak Röportajı'), (2, 'Finans & Yatırım'), (3, 'Hayvanlar'), 
(4, 'Arabalar & Modifiye'), (5, 'Doğa & Kampçılık'), (6, 'Bilim & Uzay'), 
(7, 'Fitness & Sağlık'), (8, 'Eğlence & Mizah'), (9, 'Oyun & E-Spor'), 
(10, 'Tarih & Mitoloji'), (11, 'Yemek Tadımı/Tarifleri'), (12, 'K-Pop & Müzik'), 
(13, 'Yazılım & Geliştirme');

-- =====================================================================
-- 4. GÜNCEL VİDEO VERİ SETİNİN YÜKLENMESİ (DML)
-- =====================================================================
INSERT INTO VIDEO (baslik, uzunluk_saniye, is_mock) VALUES 
-- Sokak Röportajı
('YKS son 3 ayda neler yaptın?', FLOOR(20 + RAND() * 160), TRUE),
('KPSSye gireceklere sorduk.', FLOOR(20 + RAND() * 160), TRUE),
('Erken Seçim Olacak Mı?', FLOOR(20 + RAND() * 160), TRUE),
('Halkın Ekonomi İsyanı', FLOOR(20 + RAND() * 160), TRUE),
('Vatandaşa Sorduk', FLOOR(20 + RAND() * 160), TRUE),
('Pazardaki fiyatları halktan dinledik.', FLOOR(20 + RAND() * 160), TRUE),
('ODTÜde neler oluyor? Öğrencilerin ağzından.', FLOOR(20 + RAND() * 160), TRUE),
('Geçmişe Gitmek mi Geleceğe Gitmek mi?', FLOOR(20 + RAND() * 160), TRUE),
('Emekliye Sorduk', FLOOR(20 + RAND() * 160), TRUE),
('Bu Pazar Seçim Olsa?', FLOOR(20 + RAND() * 160), TRUE),
('Sokak Röportajları Derlemesi', FLOOR(20 + RAND() * 160), TRUE),
('En Büyük Pişmanlığınız? ', FLOOR(20 + RAND() * 160), TRUE),
-- Finans & Yatırım
('Altın Düşecek Mi?', FLOOR(20 + RAND() * 160), TRUE),
('Temettü Emekliliği', FLOOR(20 + RAND() * 160), TRUE),
('Asgari Ücret Zam Oranları', FLOOR(20 + RAND() * 160), TRUE),
('Borsa İstanbul Analizi', FLOOR(20 + RAND() * 160), TRUE),
('Kripto Boğa Sezonu', FLOOR(20 + RAND() * 160), TRUE),
('Amerikan borsası analiz', FLOOR(20 + RAND() * 160), TRUE),
('Dolar Kuru Tahminleri', FLOOR(20 + RAND() * 160), TRUE),
('BTC Yükseliyor', FLOOR(20 + RAND() * 160), TRUE),
('Ünlü Yatırımcıdan Düzenli Biriktirmenin Sırrı', FLOOR(20 + RAND() * 160), TRUE),
('10 Yıl Önce Her Ay Gram Altın Alsaydınız Bugün Ne Kadarınız Olurdu?', FLOOR(20 + RAND() * 160), TRUE),
('Çip Krizi Teknoloji Hisselerini Nasıl Etkiler?', FLOOR(20 + RAND() * 160), TRUE),
('Borsa İstanbul Yatırımcısını Üzecek Mi?', FLOOR(20 + RAND() * 160), TRUE),
('FED Faiz Kararını Açıkladı!', FLOOR(20 + RAND() * 160), TRUE),
('Savaşın Borsaya Etkisi ', FLOOR(20 + RAND() * 160), TRUE),
('ABD Enflasyonu Beklentiyi Aştı!', FLOOR(20 + RAND() * 160), TRUE),
('Şu Anda Cazip Olan Hisseler', FLOOR(20 + RAND() * 160), TRUE),
-- Hayvanlar
('Köpek Eğitimi Temelleri', FLOOR(20 + RAND() * 160), TRUE),
('Kediler Uzaylı mı?', FLOOR(20 + RAND() * 160), TRUE),
('Kedi insanı nasıl olur', FLOOR(20 + RAND() * 160), TRUE),
('Temel İtaat Nedir?', FLOOR(20 + RAND() * 160), TRUE),
('Komik Kedi Videoları', FLOOR(20 + RAND() * 160), TRUE),
('Belgesel: Aslanların Avı', FLOOR(20 + RAND() * 160), TRUE),
('Arıların Mimarisi', FLOOR(20 + RAND() * 160), TRUE),
('Barınaktan Sahiplenin!', FLOOR(20 + RAND() * 160), TRUE),
('Sokak Hayvanlarını Nasıl Beslemelisiniz?', FLOOR(20 + RAND() * 160), TRUE),
('Papağan Konuşturma', FLOOR(20 + RAND() * 160), TRUE),
('Köpeğiniz Bu Hareketi Yapıyorsa Dikkat!', FLOOR(20 + RAND() * 160), TRUE),
('Belçika Kurdu Nasıl Eğitilir?', FLOOR(20 + RAND() * 160), TRUE),
('Belgesel:Dünyanın En Güçlü Hayvanları', FLOOR(20 + RAND() * 160), TRUE),
('Ahtapotların İlginç Özellikleri', FLOOR(20 + RAND() * 160), TRUE),
-- Arabalar & Modifiye
('Egzoz Değişimi', FLOOR(20 + RAND() * 160), TRUE),
('Tesla Model 3', FLOOR(20 + RAND() * 160), TRUE),
('Elektrikli araba mantıklı mı?', FLOOR(20 + RAND() * 160), TRUE),
('V8 Motor Sesleri', FLOOR(20 + RAND() * 160), TRUE),
('BYD mi Tesla mı?', FLOOR(20 + RAND() * 160), TRUE),
('Tofaş Drift', FLOOR(20 + RAND() * 160), TRUE),
('Hybrid mi elektrikli mi? Tartışalım.', FLOOR(20 + RAND() * 160), TRUE),
('Makas nasıl atılır ders veriyor!', FLOOR(20 + RAND() * 160), TRUE),
('Araba yağı doldurma', FLOOR(20 + RAND() * 160), TRUE),
('Antifriz Aslında Ne İşe Yarar?', FLOOR(20 + RAND() * 160), TRUE),
('Arabadan Gelen Sesleri Yorumluyoruz', FLOOR(20 + RAND() * 160), TRUE),
('Polis çevirmesinde en çok dikkat çeken şeyler', FLOOR(20 + RAND() * 160), TRUE),
('Alman mı Japon mu almalı?', FLOOR(20 + RAND() * 160), TRUE),
('500 Bin TL’ye Alınabilecek En Mantıklı Araçlar', FLOOR(20 + RAND() * 160), TRUE),
('Drift Yarışları: Japonya', FLOOR(20 + RAND() * 160), TRUE),
('İstanbul Gece Yarışları', FLOOR(20 + RAND() * 160), TRUE),
('Bu Sesi Duyuyorsanız Masraf Büyük!', FLOOR(20 + RAND() * 160), TRUE),
('5 Dakikada Arabanızın Ömrünü Uzatın', FLOOR(20 + RAND() * 160), TRUE),
('Nissan GT-R Cold Start', FLOOR(20 + RAND() * 160), TRUE),
('Ankara’daki Klasik Araba Sergisine Katıldım!', FLOOR(20 + RAND() * 160), TRUE),
('Kaza Sonrasında Mutlaka Yapın!', FLOOR(20 + RAND() * 160), TRUE),
('Formula1’de Hybrid Çağının Sonu Mu Geliyor?', FLOOR(20 + RAND() * 160), TRUE),
('NASCAR’da Öne Çıkanlar', FLOOR(20 + RAND() * 160), TRUE),
('V6 ile V8 Karşılaştırması', FLOOR(20 + RAND() * 160), TRUE),
('Toyota mı Honda mı?', FLOOR(20 + RAND() * 160), TRUE),
('Porsche 911 GT3 Top Speed Denemesi', FLOOR(20 + RAND() * 160), TRUE),
('Depoyu Hep Fulleyenler Dikkat!', FLOOR(20 + RAND() * 160), TRUE),
('İkinci El Piyasası Çöktü!', FLOOR(20 + RAND() * 160), TRUE),
('Araba Alıp Satarken Dikkat Edin!', FLOOR(20 + RAND() * 160), TRUE),
('Araba Fiyatlarında Sert Düşüş!', FLOOR(20 + RAND() * 160), TRUE),
('Yeni Araba Alacaklara Dikkat:ÖTV İndirimi Kapıda', FLOOR(20 + RAND() * 160), TRUE),
-- Doğa & Kampçılık
('Karavan Yapımı', FLOOR(20 + RAND() * 160), TRUE),
('Uyku Tulumu Seçimi', FLOOR(20 + RAND() * 160), TRUE),
('Karavanda Olmazsa Olmazlar!', FLOOR(20 + RAND() * 160), TRUE),
('Kamp Ateşi Nasıl Yakılır?', FLOOR(20 + RAND() * 160), TRUE),
('Kampta Mutlaka Yanınızda Olması Gerekenler!', FLOOR(20 + RAND() * 160), TRUE),
('Maceracı Karavan Hayatı', FLOOR(20 + RAND() * 160), TRUE),
('Ormanda Hayatta Kalma', FLOOR(20 + RAND() * 160), TRUE),
('Ormanda Hayatta Kalma (Yeni)', FLOOR(20 + RAND() * 160), TRUE), -- Kayıp video eklendi!
('Free Solo: İmkansız tırmanış', FLOOR(20 + RAND() * 160), TRUE),
('Kamp Çantası Nasıl Hazırlanır?', FLOOR(20 + RAND() * 160), TRUE),
('Donmuş Gölde Kamp', FLOOR(20 + RAND() * 160), TRUE),
('Ormanda Barınak Nasıl İnşa Edilir?', FLOOR(20 + RAND() * 160), TRUE),
('Dağ Manzarasında Çamurda Levrek Pişirdim!', FLOOR(20 + RAND() * 160), TRUE),
('1 Haftalık Kamp Yapmanın Maliyeti', FLOOR(20 + RAND() * 160), TRUE),
-- Bilim & Uzay
('Güneş Patlaması Etkileri', FLOOR(20 + RAND() * 160), TRUE),
('Evrenin Genişlemesi', FLOOR(20 + RAND() * 160), TRUE),
('Neden Ayın Hep Aynı Yüzünü Görürüz?', FLOOR(20 + RAND() * 160), TRUE),
('Mars''a Yolculuk', FLOOR(20 + RAND() * 160), TRUE),
('Kutup yıldızı nasıl bulunur?', FLOOR(20 + RAND() * 160), TRUE),
('Kara Delikler Gerçek mi?', FLOOR(20 + RAND() * 160), TRUE),
('Marsa gidebilecek miyiz?', FLOOR(20 + RAND() * 160), TRUE),
('İlgi Çekici Galaksiler', FLOOR(20 + RAND() * 160), TRUE),
('Starship 12. Test Uçuşunu Gerçekleştirecek!', FLOOR(20 + RAND() * 160), TRUE),
('Voyager 1’in Sınır Tanımayan Yolculuğu!', FLOOR(20 + RAND() * 160), TRUE),
('Evren Nasıl Oluştu:Big Bang', FLOOR(20 + RAND() * 160), TRUE),
('Dyson Küresi', FLOOR(20 + RAND() * 160), TRUE),
('Yıldız Haritası Nasıl Okunur?', FLOOR(20 + RAND() * 160), TRUE),
('Jupiter’in Uyduları', FLOOR(20 + RAND() * 160), TRUE),
-- Fitness & Sağlık
('Kardiyo mu Ağırlık mı?', FLOOR(20 + RAND() * 160), TRUE),
('Vücudunuz Alarm Veriyor Olabilir!', FLOOR(20 + RAND() * 160), TRUE),
('Evde Sırt Egzersizleri', FLOOR(20 + RAND() * 160), TRUE),
('Günde En Az 15 Dakika Bu Hareketleri Yapın!', FLOOR(20 + RAND() * 160), TRUE),
('Türk Kahvesinin Sağlığa Faydaları', FLOOR(20 + RAND() * 160), TRUE),
('Karaciğerinize Faydalı 10 Sebze', FLOOR(20 + RAND() * 160), TRUE),
('İşte Fit Olmanın Sırrı!', FLOOR(20 + RAND() * 160), TRUE),
('Deadlift Formunu Düzelt!', FLOOR(20 + RAND() * 160), TRUE),
('Sporcular İçin Supplement Önerisi', FLOOR(20 + RAND() * 160), TRUE),
('Stressi Bu Yöntemlerle Azalt!', FLOOR(20 + RAND() * 160), TRUE),
('Şekeri Bırakırsanız Vücudunuzda Neler Olur?', FLOOR(20 + RAND() * 160), TRUE),
-- Eğlence & Mizah
('Gülmeme Challenge', FLOOR(20 + RAND() * 160), TRUE),
('Absürt Hitaplarla Konuşma Şakası', FLOOR(20 + RAND() * 160), TRUE),
('Üniversite İtirafları', FLOOR(20 + RAND() * 160), TRUE),
('Arkadaşı Trolleme', FLOOR(20 + RAND() * 160), TRUE),
('Kardeşimi korkuttum!', FLOOR(20 + RAND() * 160), TRUE),
('Aykut Elmas videoları', FLOOR(20 + RAND() * 160), TRUE),
('Eski vine videoları', FLOOR(20 + RAND() * 160), TRUE),
('Dejavu Şakası', FLOOR(20 + RAND() * 160), TRUE),
('Cem Yılmaz Fundamentals', FLOOR(20 + RAND() * 160), TRUE),
('Gibi Kesit', FLOOR(20 + RAND() * 160), TRUE),
('Arkadaşım Hoşgeldin En Komik Anlar', FLOOR(20 + RAND() * 160), TRUE),
-- Oyun & E-Spor
('CS2 mi Valorant mı?', FLOOR(20 + RAND() * 160), TRUE),
('RDR2 Gizli Görevler', FLOOR(20 + RAND() * 160), TRUE),
('Faker LoL Mekanikleri', FLOOR(20 + RAND() * 160), TRUE),
('CoC Klan Savaşı İçin En Güçlü 3 Ordu!', FLOOR(20 + RAND() * 160), TRUE),
('Valorant Aim Geliştirme', FLOOR(20 + RAND() * 160), TRUE),
('Minecraft Survival', FLOOR(20 + RAND() * 160), TRUE),
('GTA6 ne zaman çıkacak', FLOOR(20 + RAND() * 160), TRUE),
('Minecraft Speedrun Rekoru', FLOOR(20 + RAND() * 160), TRUE),
('Valoranta Yeni Gelecek Harita', FLOOR(20 + RAND() * 160), TRUE),
('Eray yayında korkudan zıplıyor', FLOOR(20 + RAND() * 160), TRUE),
('PlayStation Satış Rekoru Kırdı!', FLOOR(20 + RAND() * 160), TRUE),
('Star Citizen Oyun Rehberi', FLOOR(20 + RAND() * 160), TRUE),
('Yasuo Nasıl Oynanır?', FLOOR(20 + RAND() * 160), TRUE),
('Clash Royale Golem Destesi', FLOOR(20 + RAND() * 160), TRUE),
('Valve’dan Farklı Bir Moba Oyunu: Deadlock', FLOOR(20 + RAND() * 160), TRUE),
('CS2 Smoke Taktikleri', FLOOR(20 + RAND() * 160), TRUE),
('PlayStation6 Hakkında Bilinen Her Şey', FLOOR(20 + RAND() * 160), TRUE),
('144Hz Monitor vs. 360Hz Monitor', FLOOR(20 + RAND() * 160), TRUE),
('Sıfırdan Espor Takımı Kurmanın Maliyeti', FLOOR(20 + RAND() * 160), TRUE),
('PC mi Konsol Mu?', FLOOR(20 + RAND() * 160), TRUE),
('Kimsenin Satın Alamayacağı Lol Kostümü!', FLOOR(20 + RAND() * 160), TRUE),
('GTA6’dan Yeni Sızıntı!', FLOOR(20 + RAND() * 160), TRUE),
('Hile Yazılımları Nasıl Çalışır?', FLOOR(20 + RAND() * 160), TRUE),
('Oyun İçin En İyi İşlemci: Intel mi AMD mi?', FLOOR(20 + RAND() * 160), TRUE),
('Oyun Dünyasının En İkonik 5 Kötü Karakteri', FLOOR(20 + RAND() * 160), TRUE),
('Minecraft''ta Saniyeler İçinde Elmas Bulma Taktiği!', FLOOR(20 + RAND() * 160), TRUE),
('HOI 4 Nasıl Oynanır:Rehber', FLOOR(20 + RAND() * 160), TRUE),
('LoL’de Kore Dominasyonu Neden Bitmiyor?', FLOOR(20 + RAND() * 160), TRUE),
-- Tarih & Mitoloji
('Yunan Mitolojisi Tanrıları', FLOOR(20 + RAND() * 160), TRUE),
('Göbeklitepe Sırları', FLOOR(20 + RAND() * 160), TRUE),
('Babil Asma Bahçeleri', FLOOR(20 + RAND() * 160), TRUE),
('İkinci Dünya Savaşı Belgeseli', FLOOR(20 + RAND() * 160), TRUE),
('Antik Roma''nın Çöküşü', FLOOR(20 + RAND() * 160), TRUE),
('Friglerin Gizemli Tarihi', FLOOR(20 + RAND() * 160), TRUE),
('Yavuz Sultan Selim’in Saltanat Süreci', FLOOR(20 + RAND() * 160), TRUE),
('Mayalar’ın Muazzam Medeniyeti', FLOOR(20 + RAND() * 160), TRUE),
('Mısır’daki Piramitlerin Arkasındaki Mühendislik', FLOOR(20 + RAND() * 160), TRUE),
('Odysseus''un Öyküsü', FLOOR(20 + RAND() * 160), TRUE),
-- Yemek Tadımı/Tarifleri
('Airfryer Tavuk Tarifi', FLOOR(20 + RAND() * 160), TRUE),
('Gerçek İtalyan Pizzası', FLOOR(20 + RAND() * 160), TRUE),
('Kremalı tavuklu makarna tarifi', FLOOR(20 + RAND() * 160), TRUE),
('5 Dakikada Kahvaltı', FLOOR(20 + RAND() * 160), TRUE),
('Sokak Lezzetleri Gurme', FLOOR(20 + RAND() * 160), TRUE),
('Yumurta nasıl kırılır', FLOOR(20 + RAND() * 160), TRUE),
('Atom Tost Tarifi', FLOOR(20 + RAND() * 160), TRUE),
('Pilav Yapmanın Püf Noktaları', FLOOR(20 + RAND() * 160), TRUE),
('Evde İskender Nasıl Yapılır?', FLOOR(20 + RAND() * 160), TRUE),
('Adana’da Ne Yenir?', FLOOR(20 + RAND() * 160), TRUE),
('Evde Sporcu Menüsü', FLOOR(20 + RAND() * 160), TRUE),
('Lor Peynirinden San Sebastian Yaptım!', FLOOR(20 + RAND() * 160), TRUE),
-- K-Pop & Müzik
('Gitar Nasıl Çalınır?', FLOOR(20 + RAND() * 160), TRUE),
('Yeni Rap Albümü İncelemesi', FLOOR(20 + RAND() * 160), TRUE),
('Bir Pesimistin Gözyaşları albümü', FLOOR(20 + RAND() * 160), TRUE),
('90lar Türkçe Pop Mix', FLOOR(20 + RAND() * 160), TRUE),
('Hayko Cepkin Ses Analizi', FLOOR(20 + RAND() * 160), TRUE),
('Blackpink-Boombayah', FLOOR(20 + RAND() * 160), TRUE),
('Gojira Bloodstock Canlı Konseri', FLOOR(20 + RAND() * 160), TRUE),
('Model Geri Dönüyor!', FLOOR(20 + RAND() * 160), TRUE),
-- Yazılım & Geliştirme
('Veritabanı Normalizasyon', FLOOR(20 + RAND() * 160), TRUE),
('Veritabanı Projesi nasıl yapılır', FLOOR(20 + RAND() * 160), TRUE),
('Sıfırdan React JS', FLOOR(20 + RAND() * 160), TRUE),
('Claude Nasıl Hacklendi?', FLOOR(20 + RAND() * 160), TRUE),
('Yeni Başlayanlar İçin Backend', FLOOR(20 + RAND() * 160), TRUE),
('Python Kodlama Dersleri', FLOOR(20 + RAND() * 160), TRUE),
('Web Sitesi Nasıl Tasarlanmalı?', FLOOR(20 + RAND() * 160), TRUE),
('Hacker veritabanına nasıl sızdı?', FLOOR(20 + RAND() * 160), TRUE),
('VS Code’da Bu Eklentileri Kesinlikle Kullan!', FLOOR(20 + RAND() * 160), TRUE),
('Bu Yöntemle Yapay Zekayı Daha Verimli Kullanın!', FLOOR(20 + RAND() * 160), TRUE);

-- =====================================================================
-- 5. KESİN EŞLEŞTİRME (VİDEOLARI KATEGORİLERİNE BAĞLAMA)
-- =====================================================================
INSERT INTO VIDEO_KATEGORI (video_id, kategori_id)
SELECT v.video_id, k.kategori_id 
FROM VIDEO v JOIN KATEGORI k ON 
    (v.baslik IN ('YKS son 3 ayda neler yaptın?', 'KPSSye gireceklere sorduk.', 'Erken Seçim Olacak Mı?', 'Halkın Ekonomi İsyanı', 'Vatandaşa Sorduk', 'Pazardaki fiyatları halktan dinledik.', 'ODTÜde neler oluyor? Öğrencilerin ağzından.', 'Geçmişe Gitmek mi Geleceğe Gitmek mi?', 'Emekliye Sorduk', 'Bu Pazar Seçim Olsa?', 'Sokak Röportajları Derlemesi', 'En Büyük Pişmanlığınız? ') AND k.kategori_adi = 'Sokak Röportajı')
    OR
    (v.baslik IN ('Altın Düşecek Mi?', 'Temettü Emekliliği', 'Asgari Ücret Zam Oranları', 'Borsa İstanbul Analizi', 'Kripto Boğa Sezonu', 'Amerikan borsası analiz', 'Dolar Kuru Tahminleri', 'BTC Yükseliyor', 'Ünlü Yatırımcıdan Düzenli Biriktirmenin Sırrı', '10 Yıl Önce Her Ay Gram Altın Alsaydınız Bugün Ne Kadarınız Olurdu?', 'Çip Krizi Teknoloji Hisselerini Nasıl Etkiler?', 'Borsa İstanbul Yatırımcısını Üzecek Mi?', 'FED Faiz Kararını Açıkladı!', 'Savaşın Borsaya Etkisi ', 'ABD Enflasyonu Beklentiyi Aştı!', 'Şu Anda Cazip Olan Hisseler') AND k.kategori_adi = 'Finans & Yatırım')
    OR
    (v.baslik IN ('Köpek Eğitimi Temelleri', 'Kediler Uzaylı mı?', 'Kedi insanı nasıl olur', 'Temel İtaat Nedir?', 'Komik Kedi Videoları', 'Belgesel: Aslanların Avı', 'Arıların Mimarisi', 'Barınaktan Sahiplenin!', 'Sokak Hayvanlarını Nasıl Beslemelisiniz?', 'Papağan Konuşturma', 'Köpeğiniz Bu Hareketi Yapıyorsa Dikkat!', 'Belçika Kurdu Nasıl Eğitilir?', 'Belgesel:Dünyanın En Güçlü Hayvanları', 'Ahtapotların İlginç Özellikleri') AND k.kategori_adi = 'Hayvanlar')
    OR
    (v.baslik IN ('Egzoz Değişimi', 'Tesla Model 3', 'Elektrikli araba mantıklı mı?', 'V8 Motor Sesleri', 'BYD mi Tesla mı?', 'Tofaş Drift', 'Hybrid mi elektrikli mi? Tartışalım.', 'Makas nasıl atılır ders veriyor!', 'Araba yağı doldurma', 'Antifriz Aslında Ne İşe Yarar?', 'Arabadan Gelen Sesleri Yorumluyoruz', 'Polis çevirmesinde en çok dikkat çeken şeyler', 'Alman mı Japon mu almalı?', '500 Bin TL’ye Alınabilecek En Mantıklı Araçlar', 'Drift Yarışları: Japonya', 'İstanbul Gece Yarışları', 'Bu Sesi Duyuyorsanız Masraf Büyük!', '5 Dakikada Arabanızın Ömrünü Uzatın', 'Nissan GT-R Cold Start', 'Ankara’daki Klasik Araba Sergisine Katıldım!', 'Kaza Sonrasında Mutlaka Yapın!', 'Formula1’de Hybrid Çağının Sonu Mu Geliyor?', 'NASCAR’da Öne Çıkanlar', 'V6 ile V8 Karşılaştırması', 'Toyota mı Honda mı?', 'Porsche 911 GT3 Top Speed Denemesi', 'Depoyu Hep Fulleyenler Dikkat!', 'İkinci El Piyasası Çöktü!', 'Araba Alıp Satarken Dikkat Edin!', 'Araba Fiyatlarında Sert Düşüş!', 'Yeni Araba Alacaklara Dikkat:ÖTV İndirimi Kapıda') AND k.kategori_adi = 'Arabalar & Modifiye')
    OR
    (v.baslik IN ('Karavan Yapımı', 'Uyku Tulumu Seçimi', 'Karavanda Olmazsa Olmazlar!', 'Kamp Ateşi Nasıl Yakılır?', 'Kampta Mutlaka Yanınızda Olması Gerekenler!', 'Maceracı Karavan Hayatı', 'Ormanda Hayatta Kalma', 'Ormanda Hayatta Kalma (Yeni)', 'Free Solo: İmkansız tırmanış', 'Kamp Çantası Nasıl Hazırlanır?', 'Donmuş Gölde Kamp', 'Ormanda Barınak Nasıl İnşa Edilir?', 'Dağ Manzarasında Çamurda Levrek Pişirdim!', '1 Haftalık Kamp Yapmanın Maliyeti') AND k.kategori_adi = 'Doğa & Kampçılık')
    OR
    (v.baslik IN ('Güneş Patlaması Etkileri', 'Evrenin Genişlemesi', 'Neden Ayın Hep Aynı Yüzünü Görürüz?', 'Mars''a Yolculuk', 'Kutup yıldızı nasıl bulunur?', 'Kara Delikler Gerçek mi?', 'Marsa gidebilecek miyiz?', 'İlgi Çekici Galaksiler', 'Starship 12. Test Uçuşunu Gerçekleştirecek!', 'Voyager 1’in Sınır Tanımayan Yolculuğu!', 'Evren Nasıl Oluştu:Big Bang', 'Dyson Küresi', 'Yıldız Haritası Nasıl Okunur?', 'Jupiter’in Uyduları') AND k.kategori_adi = 'Bilim & Uzay')
    OR
    (v.baslik IN ('Kardiyo mu Ağırlık mı?', 'Vücudunuz Alarm Veriyor Olabilir!', 'Evde Sırt Egzersizleri', 'Günde En Az 15 Dakika Bu Hareketleri Yapın!', 'Türk Kahvesinin Sağlığa Faydaları', 'Karaciğerinize Faydalı 10 Sebze', 'İşte Fit Olmanın Sırrı!', 'Deadlift Formunu Düzelt!', 'Sporcular İçin Supplement Önerisi', 'Stressi Bu Yöntemlerle Azalt!', 'Şekeri Bırakırsanız Vücudunuzda Neler Olur?') AND k.kategori_adi = 'Fitness & Sağlık')
    OR
    (v.baslik IN ('Gülmeme Challenge', 'Absürt Hitaplarla Konuşma Şakası', 'Üniversite İtirafları', 'Arkadaşı Trolleme', 'Kardeşimi korkuttum!', 'Aykut Elmas videoları', 'Eski vine videoları', 'Dejavu Şakası', 'Cem Yılmaz Fundamentals', 'Gibi Kesit', 'Arkadaşım Hoşgeldin En Komik Anlar') AND k.kategori_adi = 'Eğlence & Mizah')
    OR
    (v.baslik IN ('CS2 mi Valorant mı?', 'RDR2 Gizli Görevler', 'Faker LoL Mekanikleri', 'CoC Klan Savaşı İçin En Güçlü 3 Ordu!', 'Valorant Aim Geliştirme', 'Minecraft Survival', 'GTA6 ne zaman çıkacak', 'Minecraft Speedrun Rekoru', 'Valoranta Yeni Gelecek Harita', 'Eray yayında korkudan zıplıyor', 'PlayStation Satış Rekoru Kırdı!', 'Star Citizen Oyun Rehberi', 'Yasuo Nasıl Oynanır?', 'Clash Royale Golem Destesi', 'Valve’dan Farklı Bir Moba Oyunu: Deadlock', 'CS2 Smoke Taktikleri', 'PlayStation6 Hakkında Bilinen Her Şey', '144Hz Monitor vs. 360Hz Monitor', 'Sıfırdan Espor Takımı Kurmanın Maliyeti', 'PC mi Konsol Mu?', 'Kimsenin Satın Alamayacağı Lol Kostümü!', 'GTA6’dan Yeni Sızıntı!', 'Hile Yazılımları Nasıl Çalışır?', 'Oyun İçin En İyi İşlemci: Intel mi AMD mi?', 'Oyun Dünyasının En İkonik 5 Kötü Karakteri', 'Minecraft''ta Saniyeler İçinde Elmas Bulma Taktiği!', 'HOI 4 Nasıl Oynanır:Rehber', 'LoL’de Kore Dominasyonu Neden Bitmiyor?') AND k.kategori_adi = 'Oyun & E-Spor')
    OR
    (v.baslik IN ('Yunan Mitolojisi Tanrıları', 'Göbeklitepe Sırları', 'Babil Asma Bahçeleri', 'İkinci Dünya Savaşı Belgeseli', 'Antik Roma''nın Çöküşü', 'Friglerin Gizemli Tarihi', 'Yavuz Sultan Selim’in Saltanat Süreci', 'Mayalar’ın Muazzam Medeniyeti', 'Mısır’daki Piramitlerin Arkasındaki Mühendislik', 'Odysseus''un Öyküsü') AND k.kategori_adi = 'Tarih & Mitoloji')
    OR
    (v.baslik IN ('Airfryer Tavuk Tarifi', 'Gerçek İtalyan Pizzası', 'Kremalı tavuklu makarna tarifi', '5 Dakikada Kahvaltı', 'Sokak Lezzetleri Gurme', 'Yumurta nasıl kırılır', 'Atom Tost Tarifi', 'Pilav Yapmanın Püf Noktaları', 'Evde İskender Nasıl Yapılır?', 'Adana’da Ne Yenir?', 'Evde Sporcu Menüsü', 'Lor Peynirinden San Sebastian Yaptım!') AND k.kategori_adi = 'Yemek Tadımı/Tarifleri')
    OR
    (v.baslik IN ('Gitar Nasıl Çalınır?', 'Yeni Rap Albümü İncelemesi', 'Bir Pesimistin Gözyaşları albümü', '90lar Türkçe Pop Mix', 'Hayko Cepkin Ses Analizi', 'Blackpink-Boombayah', 'Gojira Bloodstock Canlı Konseri', 'Model Geri Dönüyor!') AND k.kategori_adi = 'K-Pop & Müzik')
    OR
    (v.baslik IN ('Veritabanı Normalizasyon', 'Veritabanı Projesi nasıl yapılır', 'Sıfırdan React JS', 'Claude Nasıl Hacklendi?', 'Yeni Başlayanlar İçin Backend', 'Python Kodlama Dersleri', 'Web Sitesi Nasıl Tasarlanmalı?', 'Hacker veritabanına nasıl sızdı?', 'VS Code’da Bu Eklentileri Kesinlikle Kullan!', 'Bu Yöntemle Yapay Zekayı Daha Verimli Kullanın!') AND k.kategori_adi = 'Yazılım & Geliştirme');

-- =====================================================================
-- 6. TEST KULLANICILARI VE CACHE TABLOLARININ ÖN AYARLARI (DML)
-- =====================================================================
INSERT INTO KULLANICI (kullanici_id, kullanici_adi, eposta, sifre_hash) VALUES 
(1, 'eren_guner', 'eren@ankara.edu.tr', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532bfc95c4d19eec6d4f'),
(2, 'ali_yilmaz', 'ali@ankara.edu.tr', '8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92');

-- Eren'e başlangıç A (Oyun) ve B (Araba) tercih puanlarının tanımlanması
INSERT INTO KULLANICI_KATEGORI_TERCIH (kullanici_id, kategori_id, agirlik_puani) VALUES 
(1, (SELECT kategori_id FROM KATEGORI WHERE kategori_adi = 'Oyun & E-Spor'), 250.00),
(1, (SELECT kategori_id FROM KATEGORI WHERE kategori_adi = 'Arabalar & Modifiye'), 150.00);

-- Eren ile Ali arasındaki %85'lik Zevk İkizi benzerlik katsayısı
INSERT INTO KULLANICI_BENZERLIK (kullanici_1_id, kullanici_2_id, benzerlik_skoru) VALUES 
(1, 2, 85.00);

SET FOREIGN_KEY_CHECKS = 1;
SET SQL_SAFE_UPDATES = 1;