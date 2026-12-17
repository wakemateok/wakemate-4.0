String feedbackText(String key, String language) {
  const texts = <String, List<String>>{
    'title': ['問題回報與建議', 'Report a problem', 'Laporkan masalah'],
    'recipient': ['收件信箱', 'Recipient', 'Penerima'],
    'category': ['問題類型', 'Category', 'Kategori'],
    'general': ['操作問題', 'App issue', 'Masalah aplikasi'],
    'recommendation': ['推薦結果', 'Recommendations', 'Rekomendasi'],
    'notification': ['通知提醒', 'Notifications', 'Notifikasi'],
    'account': ['帳號與資料', 'Account and data', 'Akun dan data'],
    'suggestion': ['功能建議', 'Suggestion', 'Saran'],
    'subject': ['主旨（選填）', 'Subject (optional)', 'Subjek (opsional)'],
    'description': [
      '遇到什麼問題？有什麼建議？',
      'Description or suggestion',
      'Deskripsi atau saran',
    ],
    'required': [
      '先寫下你的問題或建議。',
      'Enter a description or suggestion',
      'Masukkan deskripsi atau saran',
    ],
    'privacy': [
      '不要附上密碼、病歷，或能認出病人身分的資料。',
      'Do not include passwords, medical records or identifiable patient information.',
      'Jangan sertakan kata sandi, rekam medis, atau informasi yang dapat mengidentifikasi pasien.',
    ],
    'includeVersion': [
      '附上 App 版本與測試版本',
      'Include app version and test mode',
      'Sertakan versi aplikasi dan mode tes',
    ],
    'send': ['送出回饋', 'Send feedback', 'Kirim masukan'],
    'addImage': [
      '附上截圖（選填）',
      'Attach screenshot (optional)',
      'Lampirkan tangkapan layar (opsional)',
    ],
    'removeImage': ['移除截圖', 'Remove screenshot', 'Hapus tangkapan layar'],
    'imageInvalid': [
      '請選擇 2 MB 以內的 JPG 或 PNG 截圖。',
      'Choose a JPG or PNG screenshot up to 2 MB.',
      'Pilih tangkapan layar JPG atau PNG hingga 2 MB.',
    ],
    'limited': [
      '回報次數太多，請晚點再試。',
      'Too many reports. Please try again later.',
      'Terlalu banyak laporan. Coba lagi nanti.',
    ],
    'copy': ['複製回報內容', 'Copy report', 'Salin laporan'],
    'copied': ['回報內容已複製', 'Report copied', 'Laporan disalin'],
    'copyFailed': [
      '沒複製成功，你可以選取文字再複製。',
      'Unable to copy. Select the text manually.',
      'Tidak dapat menyalin. Pilih teks secara manual.',
    ],
    'accepted': [
      '你的回饋已交給寄信服務，謝謝你！',
      'Your feedback was accepted for delivery. Thank you.',
      'Masukanmu sudah diterima untuk dikirim. Terima kasih.',
    ],
    'sendUnavailable': [
      '還不確定有沒有送出，內容還在。等一下再試。',
      'Delivery could not be confirmed. Your report is still here. Try again later.',
      'Pengiriman belum dapat dipastikan. Masukanmu masih di sini. Coba lagi nanti.',
    ],
    'discardTitle': [
      '離開問題回報？',
      'Leave this report?',
      'Tinggalkan laporan ini?',
    ],
    'discardBody': [
      '還沒送出的內容，離開後不會保留。',
      'Unsent text will not be saved in the app.',
      'Teks yang belum dikirim tidak disimpan di aplikasi.',
    ],
    'stay': ['繼續填寫', 'Keep editing', 'Lanjutkan mengedit'],
    'leave': ['離開', 'Leave', 'Keluar'],
    'version': ['App 版本', 'App version', 'Versi aplikasi'],
  };
  final index =
      language.startsWith('id')
          ? 2
          : language.startsWith('en')
          ? 1
          : 0;
  return (texts[key] ?? [key, key, key])[index];
}
