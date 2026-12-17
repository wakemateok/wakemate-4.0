String authText(String key, String language) {
  final texts = <String, List<String>>{
    'googleRetry': [
      '重新載入 Google 登入',
      'Retry Google sign-in',
      'Coba lagi login Google',
    ],
    'googleSignIn': [
      '使用 Google 帳號登入',
      'Sign in with Google',
      'Masuk dengan Google',
    ],
    'googleContinue': [
      '使用 Google 帳號繼續',
      'Continue with Google',
      'Lanjutkan dengan Google',
    ],
    'googleAccount': ['Google 帳號綁定', 'Google account', 'Akun Google'],
    'googleLinked': [
      '已綁定 Google 帳號',
      'Google account linked',
      'Akun Google terhubung',
    ],
    'googleLinkHint': [
      '先輸入 WakeMate 密碼，再選同一個信箱的 Google 帳號。原本的紀錄都會保留。',
      'Enter your current WakeMate password, then select the Google account with the same email. Your records will be kept.',
      'Masukkan kata sandi WakeMate saat ini, lalu pilih akun Google dengan email yang sama. Catatan Anda tetap tersimpan.',
    ],
    'google_existing_account_sign_in_first': [
      '這個信箱已註冊過。先用原密碼登入，再到選單點「Google 帳號綁定」。',
      'This email already has a WakeMate account. Sign in with your password, then open Google account in the menu to link it.',
      'Email ini sudah memiliki akun WakeMate. Masuk dengan kata sandi, lalu buka Akun Google di menu untuk menghubungkannya.',
    ],
    'google_email_mismatch': [
      '請選跟 WakeMate 用同一個信箱的 Google 帳號。',
      'Choose the Google account with the same email as your WakeMate account.',
      'Pilih akun Google dengan email yang sama dengan akun WakeMate Anda.',
    ],
    'google_account_already_linked': [
      '這個 Google 帳號或 WakeMate 帳號已有其他綁定，請聯絡研究團隊。',
      'This Google or WakeMate account is already linked. Contact the research team.',
      'Akun Google atau WakeMate ini sudah terhubung. Hubungi tim peneliti.',
    ],
    'google_not_configured': [
      'Google 登入還沒開放，先用原本的帳號和密碼登入。',
      'Google sign-in is not configured yet. Use your email and password for now.',
      'Login Google belum disiapkan. Gunakan email dan kata sandi untuk sementara.',
    ],
    'google_temporarily_unavailable': [
      '暫時不能用 Google 登入。可以晚點再試，或用帳號和密碼登入。',
      'Google sign-in is temporarily unavailable. Try again later or use your password.',
      'Login Google sementara tidak tersedia. Coba lagi nanti atau gunakan kata sandi.',
    ],
    'invalid_google_token': [
      '無法驗證 Google 登入，請重新選擇帳號。',
      'Google sign-in could not be verified. Select your account again.',
      'Login Google tidak dapat diverifikasi. Pilih kembali akun Anda.',
    ],
    'google_configuration_changed': [
      'Google 登入設定已更新，請關閉並重新開啟 WakeMate。',
      'Google sign-in settings changed. Close and reopen WakeMate.',
      'Pengaturan login Google berubah. Tutup dan buka kembali WakeMate.',
    ],
    'google_platform_unavailable': [
      '這個裝置無法使用 Google 登入，請改用帳密登入。',
      'Google sign-in is not available on this device. Use your email and password.',
      'Login Google tidak tersedia di perangkat ini. Gunakan email dan kata sandi.',
    ],
    'googleLineBrowser': [
      'LINE 內請用上方的帳號密碼登入。Google 登入需要改在外部瀏覽器開啟。',
      'Inside LINE, use the email and password above. Google sign-in has to open in an external browser.',
      'Di dalam LINE, gunakan email dan kata sandi di atas. Login Google harus dibuka di browser eksternal.',
    ],
    'googleLineLink': [
      'LINE 內無法綁定 Google。請在外部瀏覽器開啟 WakeMate，用帳密登入後再綁定。',
      'Google cannot be linked inside LINE. Open WakeMate in an external browser, sign in with your password, then link Google.',
      'Google tidak dapat dihubungkan di dalam LINE. Buka WakeMate di browser eksternal, masuk dengan kata sandi, lalu hubungkan Google.',
    ],
    'google_services_unavailable': [
      '手機暫時不能用 Google 登入。請安裝或更新 Google Play 服務，也可以用帳號和密碼登入。',
      'Google sign-in services are unavailable. Check that Google Play services are installed and updated, or use your password.',
      'Layanan login Google tidak tersedia. Pastikan layanan Google Play terpasang dan diperbarui, atau gunakan kata sandi.',
    ],
    'auth_flow_in_progress': [
      '正在登入，請稍等。',
      'Sign-in is in progress. Please wait.',
      'Proses masuk sedang berlangsung. Harap tunggu.',
    ],
    'password_login_not_available': [
      '你用的是 Google 登入，還沒設定 WakeMate 密碼。',
      'This account uses Google sign-in and has no WakeMate password.',
      'Akun ini menggunakan login Google dan belum memiliki kata sandi WakeMate.',
    ],
    'retry': ['重試', 'Retry', 'Coba lagi'],
    'passwordHint': [
      '密碼不能留白。建議設長一點，不要和其他帳號共用。',
      'Password cannot be blank. A longer, unique password is recommended.',
      'Kata sandi tidak boleh kosong. Sebaiknya gunakan kata sandi panjang dan unik.',
    ],
    'passwordPolicy': [
      '密碼不能留白，不限組合，最多 72 個 UTF-8 位元組。建議設長一點，不要和其他帳號共用。',
      'Password cannot be blank. No minimum length or character mix is required. A longer, unique password is recommended. Maximum: 72 UTF-8 bytes.',
      'Kata sandi tidak boleh kosong. Tidak ada batas minimum atau kombinasi karakter wajib. Sebaiknya gunakan kata sandi panjang dan unik. Maksimal 72 byte UTF-8.',
    ],
    'passwordChangeRequired': [
      '請先更新密碼，或登出再登入，確認帳號狀態。',
      'Update your password, or sign out and sign in again to check your current account status.',
      'Perbarui kata sandi, atau keluar dan masuk kembali untuk memeriksa status akun terbaru.',
    ],
    'currentPassword': ['目前密碼', 'Current password', 'Kata sandi saat ini'],
    'newPassword': ['新密碼', 'New password', 'Kata sandi baru'],
    'confirmPassword': [
      '確認新密碼',
      'Confirm new password',
      'Konfirmasi kata sandi baru',
    ],
    'passwordMismatch': [
      '兩次輸入的密碼不一致。',
      'The passwords do not match.',
      'Kata sandi tidak cocok.',
    ],
    'changePassword': ['變更密碼', 'Change password', 'Ubah kata sandi'],
    'invalid_credentials': [
      '信箱或密碼不對。',
      'Incorrect email or password.',
      'Email atau kata sandi salah.',
    ],
    'too_many_attempts': [
      '試了太多次，請等 15 分鐘再試。',
      'Too many attempts. Try again in 15 minutes.',
      'Terlalu banyak percobaan. Coba lagi dalam 15 menit.',
    ],
    'email_already_registered': [
      '這個信箱已經註冊過了。',
      'This email is already registered.',
      'Email ini sudah terdaftar.',
    ],
    'invalid_current_password': [
      '目前密碼不正確。',
      'The current password is incorrect.',
      'Kata sandi saat ini salah.',
    ],
    'choose_a_different_password': [
      '新密碼不能和現在的一樣。',
      'Choose a different password.',
      'Pilih kata sandi yang berbeda.',
    ],
    'server_unavailable': [
      '暫時無法連線，請確認網路後再試。',
      'Unable to connect. Check your connection and try again.',
      'Tidak dapat terhubung. Periksa koneksi dan coba lagi.',
    ],
    'session_expired': [
      '登入已失效，請重新登入。',
      'Your session has expired. Sign in again.',
      'Sesi telah berakhir. Silakan masuk kembali.',
    ],
    'invalid_session': [
      '登入資料無效，請重新登入。',
      'Invalid session. Sign in again.',
      'Sesi tidak valid. Silakan masuk kembali.',
    ],
    'showPassword': [
      '顯示或隱藏密碼',
      'Show or hide password',
      'Tampilkan atau sembunyikan kata sandi',
    ],
  };
  final normalized =
      key == 'password_requires_12_characters_max_72_bytes' ||
              key == 'password_must_not_be_blank_max_72_bytes'
          ? 'passwordPolicy'
          : key;
  final text = texts[normalized] ?? texts['server_unavailable']!;
  return text[language.startsWith('id')
      ? 2
      : language.startsWith('en')
      ? 1
      : 0];
}
