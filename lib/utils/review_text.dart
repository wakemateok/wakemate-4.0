String reviewText(String key, String language) {
  const texts = <String, List<String>>{
    'date': ['日期', 'Date', 'Tanggal'],
    'timeTab': ['時間', 'Time', 'Waktu'],
    'caffeine': ['咖啡因攝取', 'Caffeine intake', 'Asupan kafein'],
    'time': ['時間（24 小時制）', 'Time (24-hour)', 'Waktu (24 jam)'],
    'recommendations': [
      '當日咖啡因推薦',
      'Daily caffeine recommendations',
      'Rekomendasi kafein harian',
    ],
    'refreshFailed': [
      '沒更新成功，下面可能是上次的資料。請檢查網路再試一次。',
      'Unable to refresh. Check your connection and retry. Previous data may still be shown.',
      'Data tidak dapat diperbarui. Periksa koneksi dan coba lagi. Data sebelumnya mungkin masih ditampilkan.',
    ],
    'missingSleep': [
      '還沒記睡眠',
      'Sleep record missing',
      'Catatan tidur belum diisi',
    ],
    'missingWake': [
      '還沒設清醒時段',
      'Target wake period missing',
      'Target waktu terjaga belum diisi',
    ],
    'noDose': [
      '這天沒有建議喝的時段，不用另外補喝。',
      'No intake times are currently recommended for this day. This does not mean you need extra caffeine.',
      'Belum ada waktu konsumsi yang direkomendasikan untuk tanggal ini. Ini tidak berarti Anda perlu menambah kafein.',
    ],
    'updating': ['更新中', 'Updating', 'Memperbarui'],
    'firstSteps': ['待完成事項', 'Getting started', 'Langkah awal'],
    'profile': ['基本資料', 'Personal details', 'Data pribadi'],
    'sleep': ['睡眠紀錄', 'Sleep record', 'Catatan tidur'],
    'wake': ['清醒時段', 'Wake period', 'Waktu terjaga'],
    'test': ['清醒度測試', 'Alertness test', 'Tes kewaspadaan'],
    'guide': ['開始事項', 'Getting started', 'Langkah awal'],
    'done': ['完成', 'Done', 'Selesai'],
    'sleepByWakeDate': [
      '睡眠算在起床那天',
      'Sleep hours are grouped by wake-up date',
      'Jam tidur dikelompokkan berdasarkan tanggal bangun',
    ],
    'drinkOptions': ['對應咖啡因飲料', 'Drink options', 'Pilihan minuman'],
    'generateRecommendation': ['產生推薦', 'Generate', 'Buat rekomendasi'],
    'viewRecommendations': ['推薦紀錄', 'History', 'Riwayat rekomendasi'],
    'viewDrinks': ['查看咖啡因飲料', 'View drinks', 'Lihat minuman'],
    'doseReference': [
      '以下按標示含量換算咖啡因飲料的份量，實際含量可能不同。不用多喝，也不必喝完整杯。',
      'Actual caffeine may differ from labels. These are portion conversions, not advice to consume extra caffeine. A full cup is not required.',
      'Kafein aktual dapat berbeda dari label. Ini hanya konversi porsi, bukan anjuran menambah kafein. Tidak perlu menghabiskan satu gelas.',
    ],
    'noDrinkMatch': [
      '沒有剛好的份量，不用為了湊數多喝。',
      'No suitable portion was found in the current catalog. Do not increase intake just to match a dose.',
      'Tidak ada porsi yang sesuai di katalog saat ini. Jangan menambah konsumsi hanya untuk mencocokkan dosis.',
    ],
    'allBrands': ['所有品牌', 'All brands', 'Semua merek'],
    'whole': ['整杯', 'Full cup', 'Satu gelas'],
    'half': ['半杯', 'Half cup', 'Setengah gelas'],
    'quarter': ['1/4 杯', 'Quarter cup', 'Seperempat gelas'],
    'threeQuarters': ['3/4 杯', 'Three-quarter cup', 'Tiga perempat gelas'],
    'portion': ['實際喝了多少', 'Consumed portion', 'Porsi yang diminum'],
    'recordActual': ['記錄實際飲用量', 'Log actual intake', 'Catat konsumsi aktual'],
    'perCup': ['整杯標示', 'Full-cup label', 'Label satu gelas'],
    'feedback': ['本次測驗回饋', 'Your test summary', 'Ringkasan tes Anda'],
    'testMeaning': [
      '平均時間越短，代表這次反應越快。單次測試不能診斷疾病，長短版也不能直接比。',
      'A lower mean time indicates faster valid responses in this test. One result is not a diagnosis; short and long versions are not directly comparable.',
      'Rata-rata waktu yang lebih kecil menunjukkan respons valid yang lebih cepat pada tes ini. Satu hasil bukan diagnosis; versi pendek dan panjang tidak dapat dibandingkan langsung.',
    ],
    'earlyAdvice': [
      '這次有提早按。下次等提示出現再點，結果會比較準。',
      'Early responses were recorded. Wait for the signal before pressing next time to avoid affecting the result.',
      'Ada respons terlalu awal. Tunggu tanda muncul sebelum menekan agar hasil tidak terpengaruh.',
    ],
    'lapseAdvice': [
      '這次有些反應比較慢或沒按到。累了、分心或周圍干擾都可能影響結果，休息後可以再測。',
      'Slow or missed responses were recorded. Fatigue, distraction or testing conditions may affect the result. You can test again after resting.',
      'Ada respons lambat atau terlewat. Kelelahan, gangguan perhatian, atau kondisi tes dapat memengaruhi hasil. Anda dapat mengulang setelah beristirahat.',
    ],
    'sleepyAdvice': [
      '你填的分數顯示你現在想睡。先休息，避免開車或做需要專心的事。',
      'Your sleepiness rating indicates that you feel sleepy. Rest first and avoid driving or other activities requiring close attention.',
      'Nilai kantuk Anda menunjukkan bahwa Anda mengantuk. Beristirahatlah dan hindari mengemudi atau aktivitas yang memerlukan perhatian tinggi.',
    ],
    'generalAdvice': [
      '如果常常想睡或睡不好，可以和研究團隊或醫師聊聊。咖啡因不能代替休息。',
      'Discuss persistent sleepiness or sleep problems with the research team or a clinician. Caffeine should not replace rest.',
      'Diskusikan kantuk atau masalah tidur yang menetap dengan tim penelitian atau dokter. Kafein tidak menggantikan istirahat.',
    ],
    'testRecorded': ['有效反應', 'Valid responses', 'Respons valid'],
    'calculating': [
      '正在更新推薦',
      'Updating recommendations',
      'Memperbarui rekomendasi',
    ],
    'calculationFailed': [
      '紀錄存好了，推薦還沒更新。等一下再重新整理。',
      'Your records are saved, but recommendations could not be updated. Refresh again later.',
      'Catatan tersimpan, tetapi rekomendasi belum dapat diperbarui. Muat ulang nanti.',
    ],
    'savedRecommendationPending': [
      '紀錄存好了，不用再填。推薦還沒更新。',
      'Your records are saved, but recommendations are not updated. Do not add the same records again.',
      'Catatan sudah tersimpan, tetapi rekomendasi belum diperbarui. Jangan menambah catatan yang sama lagi.',
    ],
  };
  final index =
      language.startsWith('id')
          ? 2
          : language.startsWith('en')
          ? 1
          : 0;
  return (texts[key] ?? [key, key, key])[index];
}

String portionText(double fraction, String language) => reviewText(
  fraction == 1
      ? 'whole'
      : fraction == .75
      ? 'threeQuarters'
      : fraction == .5
      ? 'half'
      : 'quarter',
  language,
);
