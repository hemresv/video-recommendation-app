from flask import Flask, render_template, request, jsonify
import mysql.connector

app = Flask(__name__)

# Veritabanı Bağlantısı
def get_db_connection():
    return mysql.connector.connect(
        host='localhost',
        user='root',
        password='Eren2004', 
        database='video_reels_db'
    )

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/get_video', methods=['GET'])
def get_video():
    kullanici_id = 1
    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)

    # 1. İzlenen videolar (DISTINCT eklendi: Aynı videoya hem LIKE hem SKIP atılırsa sayaç 2 atlamasın diye!)
    cursor.execute("SELECT DISTINCT video_id FROM KULLANICI_ETKILESIMI WHERE kullanici_id = %s", (kullanici_id,))
    izlenen_videolar = [str(row['video_id']) for row in cursor.fetchall()]
    izlenenler_sql = ",".join(izlenen_videolar) if izlenen_videolar else "0"
    toplam_izleme = len(izlenen_videolar)

    # 2. Zevk İkizini Bul
    cursor.execute("""
        SELECT kullanici_2_id FROM KULLANICI_BENZERLIK 
        WHERE kullanici_1_id = %s 
        ORDER BY benzerlik_skoru DESC LIMIT 1
    """, (kullanici_id,))
    ikiz_row = cursor.fetchone()
    ikiz_id = ikiz_row['kullanici_2_id'] if ikiz_row else None

    ikiz_join = ""
    ikiz_select = "0"
    if ikiz_id:
        ikiz_join = f"LEFT JOIN (SELECT kategori_id, agirlik_puani FROM KULLANICI_KATEGORI_TERCIH WHERE kullanici_id = {ikiz_id}) t_puan ON t.kategori_id = t_puan.kategori_id"
        ikiz_select = "IFNULL(t_puan.agirlik_puani * 0.1, 0)"

    # En Yüksek Puanlı A ve B Kategorilerini Seçelim
    cursor.execute(f"""
        SELECT t.kategori_id, k.kategori_adi, 
               (IFNULL(t.agirlik_puani, 0) + {ikiz_select}) AS total_score
        FROM KULLANICI_KATEGORI_TERCIH t
        JOIN KATEGORI k ON t.kategori_id = k.kategori_id
        {ikiz_join}
        WHERE t.kullanici_id = %s AND t.kategori_id NOT IN (
            SELECT DISTINCT vk.kategori_id FROM KULLANICI_ETKILESIMI e
            JOIN VIDEO_KATEGORI vk ON e.video_id = vk.video_id
            WHERE e.kullanici_id = %s AND e.islem_tipi = 'DISLIKE'
        )
        ORDER BY total_score DESC
        LIMIT 2
    """, (kullanici_id, kullanici_id))
    
    top_kategoriler = cursor.fetchall()
    
    # KLONLANMA HATASI ÇÖZÜLDÜ: Eğer 2. kategori yoksa (len < 2), A'yı B'ye kopyalama, "0" yap!
    top1_id = str(top_kategoriler[0]['kategori_id']) if len(top_kategoriler) > 0 else "0"
    top2_id = str(top_kategoriler[1]['kategori_id']) if len(top_kategoriler) > 1 else "0"

    video = None
    sira_modu = toplam_izleme % 4 # 0, 1 -> A | 2 -> B | 3 -> C

    def get_video_from_category(kat_id, log_prefix):
        if kat_id == "0": return None
        cursor.execute(f"""
            SELECT v.video_id, v.baslik AS onerilen_video, k.kategori_adi AS video_kategorisi, v.uzunluk_saniye
            FROM VIDEO v JOIN VIDEO_KATEGORI vk ON v.video_id = vk.video_id JOIN KATEGORI k ON vk.kategori_id = k.kategori_id
            WHERE v.video_id NOT IN ({izlenenler_sql}) AND k.kategori_id = {kat_id}
            ORDER BY RAND() LIMIT 1
        """)
        res = cursor.fetchone()
        if res: print(f"\n{log_prefix} {res['video_kategorisi']} -> {res['onerilen_video']}")
        return res

    # =====================================================================
    # YAYIN AKIŞI DÖNGÜSÜ
    # =====================================================================

    if sira_modu in [0, 1]:
        video = get_video_from_category(top1_id, f"🥇 [SLOT {sira_modu+1}] A Kategorisi (En Yüksek):")

    elif sira_modu == 2:
        video = get_video_from_category(top2_id, "🥈 [SLOT 3] B Kategorisi (2. En Yüksek):")

    elif sira_modu == 3:
        cursor.execute("""
            SELECT k.kategori_id FROM KATEGORI k
            LEFT JOIN KULLANICI_KATEGORI_TERCIH t ON k.kategori_id = t.kategori_id AND t.kullanici_id = %s
            WHERE k.kategori_id NOT IN (%s, %s)
              AND IFNULL(t.agirlik_puani, 0) = 0
              AND k.kategori_id NOT IN (
                  SELECT DISTINCT vk.kategori_id FROM KULLANICI_ETKILESIMI e
                  JOIN VIDEO_KATEGORI vk ON e.video_id = vk.video_id
                  WHERE e.kullanici_id = %s AND e.islem_tipi = 'DISLIKE'
              )
        """, (kullanici_id, top1_id, top2_id, kullanici_id))
        temiz_c_kategorileri = [str(row['kategori_id']) for row in cursor.fetchall()]

        if temiz_c_kategorileri:
            c_sql_ids = ",".join(temiz_c_kategorileri)
            cursor.execute(f"""
                SELECT v.video_id, v.baslik AS onerilen_video, k.kategori_adi AS video_kategorisi, v.uzunluk_saniye
                FROM VIDEO v JOIN VIDEO_KATEGORI vk ON v.video_id = vk.video_id JOIN KATEGORI k ON vk.kategori_id = k.kategori_id
                WHERE v.video_id NOT IN ({izlenenler_sql}) AND k.kategori_id IN ({c_sql_ids})
                ORDER BY RAND() LIMIT 1
            """)
            video = cursor.fetchone()
            if video: print(f"\n🎯 [SLOT 4] C Kategorisi (Temiz Mod - Puanı 0): {video['video_kategorisi']} -> {video['onerilen_video']}")

        if not video:
            cursor.execute(f"""
                SELECT v.video_id, v.baslik AS onerilen_video, k.kategori_adi AS video_kategorisi, v.uzunluk_saniye
                FROM VIDEO v JOIN VIDEO_KATEGORI vk ON v.video_id = vk.video_id JOIN KATEGORI k ON vk.kategori_id = k.kategori_id
                WHERE v.video_id NOT IN ({izlenenler_sql})
                  AND k.kategori_id NOT IN ({top1_id}, {top2_id})
                  AND k.kategori_id IN (
                      SELECT DISTINCT vk2.kategori_id FROM KULLANICI_ETKILESIMI e2
                      JOIN VIDEO_KATEGORI vk2 ON e2.video_id = vk2.video_id
                      WHERE e2.kullanici_id = %s AND e2.islem_tipi = 'DISLIKE'
                  )
                ORDER BY RAND() LIMIT 1
            """, (kullanici_id,))
            video = cursor.fetchone()
            if video: print(f"\n⚠️ [SLOT 4] C Kategorisi (Çaresiz Mod - Dislike Edilenlerden): {video['video_kategorisi']} -> {video['onerilen_video']}")

    if not video:
        cursor.execute(f"""
            SELECT v.video_id, v.baslik AS onerilen_video, k.kategori_adi AS video_kategorisi, v.uzunluk_saniye
            FROM VIDEO v JOIN VIDEO_KATEGORI vk ON v.video_id = vk.video_id JOIN KATEGORI k ON vk.kategori_id = k.kategori_id
            WHERE v.video_id NOT IN ({izlenenler_sql})
            ORDER BY RAND() LIMIT 1
        """)
        video = cursor.fetchone()
        if video: print(f"\n🎲 [GLOBAL YEDEK] Rastgele Video Geldi: {video['video_kategorisi']} -> {video['onerilen_video']}")

    cursor.close()
    conn.close()

    if not video:
        return jsonify({"video_id": 0, "onerilen_video": "Tüm videoları izlediniz!", "video_kategorisi": "Tebrikler", "uzunluk_saniye": 0})

    return jsonify(video)

@app.route('/interact', methods=['POST'])
def interact():
    data = request.json
    video_id = data['video_id']
    islem_tipi = data['islem_tipi']
    izleme_suresi = float(data.get('izleme_suresi', 5)) 
    kullanici_id = 1 

    conn = get_db_connection()
    cursor = conn.cursor(dictionary=True)
    
    cursor.execute("SELECT uzunluk_saniye, vk.kategori_id FROM VIDEO v JOIN VIDEO_KATEGORI vk ON v.video_id = vk.video_id WHERE v.video_id = %s LIMIT 1", (video_id,))
    video_info = cursor.fetchone()
    
    toplam_uzunluk = float(video_info['uzunluk_saniye']) if video_info else 60.0
    kategori_id = video_info['kategori_id'] if video_info else None
    izleme_yuzdesi = min((izleme_suresi / toplam_uzunluk) * 100.0, 100.0)

    yuzdesel_carpan = izleme_yuzdesi / 100.0
    ham_puan = (izleme_suresi * 2.0) * yuzdesel_carpan

    if islem_tipi == 'DISLIKE':
        son_puan = 0.0    
    elif islem_tipi == 'SHARE':
        son_puan = 100.0  
    elif islem_tipi == 'LIKE':
        son_puan = ham_puan + 20.0  
    else: 
        son_puan = ham_puan

    son_puan = min(son_puan, 100.0)
    son_puan = round(son_puan, 2)
    izleme_yuzdesi = round(izleme_yuzdesi, 2)

    cursor.execute("""
        INSERT INTO KULLANICI_ETKILESIMI (kullanici_id, video_id, islem_tipi, izleme_suresi_saniye, izleme_yuzdesi, etkilesim_puani)
        VALUES (%s, %s, %s, %s, %s, %s)
    """, (kullanici_id, video_id, islem_tipi, int(izleme_suresi), izleme_yuzdesi, son_puan))
    
    if kategori_id and son_puan > 0:
        cursor.execute("""
            INSERT INTO KULLANICI_KATEGORI_TERCIH (kullanici_id, kategori_id, agirlik_puani)
            VALUES (%s, %s, %s)
            ON DUPLICATE KEY UPDATE agirlik_puani = agirlik_puani + %s
        """, (kullanici_id, kategori_id, son_puan, son_puan))

    conn.commit()
    cursor.close()
    conn.close()
    return jsonify({"status": "success"})

if __name__ == '__main__':
    app.run(debug=True)